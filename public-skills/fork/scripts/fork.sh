#!/usr/bin/env bash
# fork.sh — provision an isolated git worktree for the CURRENT Claude session.
#
# Usage:
#   fork.sh <task-name> [branch-name] [parent-branch]
#
# - task-name     becomes the worktree dir name under .claude/worktrees/
# - branch-name   defaults to "fork/<task-name>"
# - parent-branch defaults to the currently checked-out branch
#
# Designed to run from a fresh Claude session the user has already started in a
# new terminal tab. Creates a worktree + branch, copies env files, kicks off
# a package-manager install in the background, and emits KEY=VALUE on stdout.
#
# Deliberately does NOT spawn or drive a new terminal tab — the user opens the
# tab and starts `claude`; this script just sets the current session up to work
# on the new branch without disturbing any other running sessions.
#
# Exits non-zero on any preflight failure so callers can bail cleanly.

set -euo pipefail

TASK_NAME="${1:-}"
if [ -z "$TASK_NAME" ]; then
  echo "ERROR: task-name is required" >&2
  exit 2
fi

# Normalize: lowercase, spaces -> dashes, strip unsafe chars
TASK_NAME=$(printf '%s' "$TASK_NAME" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9-_')
if [ -z "$TASK_NAME" ]; then
  echo "ERROR: task-name is empty after normalization" >&2
  exit 2
fi

BRANCH_NAME="${2:-fork/$TASK_NAME}"

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: not inside a git repo" >&2
  exit 2
}

# --- Refuse to fork from inside a linked worktree ----------------------------
# In a main checkout, .git is a directory. In a linked worktree, .git is a
# file containing "gitdir: <main>/.git/worktrees/<name>". Nesting forks would
# bury one worktree under another; force the user back to the main checkout.
if [ -f "$REPO_ROOT/.git" ]; then
  GITDIR_LINE=$(cat "$REPO_ROOT/.git")
  WORKTREE_GITDIR="${GITDIR_LINE#gitdir: }"
  MAIN_REPO=$(cd "$WORKTREE_GITDIR/../../.." 2>/dev/null && pwd) || MAIN_REPO=""
  echo "ERROR: already inside a worktree at $REPO_ROOT" >&2
  if [ -n "$MAIN_REPO" ]; then
    echo "       Re-run /fork from the main checkout: $MAIN_REPO" >&2
  else
    echo "       Re-run /fork from the main repo checkout instead." >&2
  fi
  exit 3
fi

PARENT_BRANCH="${3:-$(git -C "$REPO_ROOT" branch --show-current)}"
PARENT_SHA=$(git -C "$REPO_ROOT" rev-parse --short HEAD)

WORKTREE_DIR="$REPO_ROOT/.claude/worktrees/$TASK_NAME"

# --- Preflight checks ---------------------------------------------------------

if [ -e "$WORKTREE_DIR" ]; then
  echo "ERROR: worktree path already exists: $WORKTREE_DIR" >&2
  exit 3
fi

if git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$BRANCH_NAME"; then
  echo "ERROR: branch already exists locally: $BRANCH_NAME" >&2
  exit 3
fi

if git -C "$REPO_ROOT" worktree list --porcelain | grep -Fq "branch refs/heads/$BRANCH_NAME"; then
  echo "ERROR: branch already checked out in another worktree: $BRANCH_NAME" >&2
  exit 3
fi

DIRTY_FILES=$(git -C "$REPO_ROOT" status --porcelain | wc -l | tr -d ' ')

# --- Detect package manager from lockfile ------------------------------------
PKG_MANAGER=""
if [ -f "$REPO_ROOT/package.json" ]; then
  if [ -f "$REPO_ROOT/pnpm-lock.yaml" ]; then
    PKG_MANAGER="pnpm"
  elif [ -f "$REPO_ROOT/yarn.lock" ]; then
    PKG_MANAGER="yarn"
  elif [ -f "$REPO_ROOT/bun.lock" ] || [ -f "$REPO_ROOT/bun.lockb" ]; then
    PKG_MANAGER="bun"
  elif [ -f "$REPO_ROOT/package-lock.json" ]; then
    PKG_MANAGER="npm"
  else
    PKG_MANAGER="npm"
  fi
fi

# --- Free-port scan -----------------------------------------------------------
# vite defaults to 5173; start one above so we don't collide with a running dev.
find_free_port() {
  local p=5174
  while [ "$p" -le 5220 ]; do
    if ! lsof -i ":$p" -sTCP:LISTEN -P -n >/dev/null 2>&1; then
      printf '%s' "$p"
      return 0
    fi
    p=$((p + 1))
  done
  return 1
}
PORT=$(find_free_port) || { echo "ERROR: no free port in 5174-5220" >&2; exit 4; }

# --- Create worktree ----------------------------------------------------------
git -C "$REPO_ROOT" worktree add "$WORKTREE_DIR" -b "$BRANCH_NAME" "$PARENT_BRANCH" >/dev/null

WORKTREE_CREATED=1
cleanup_on_error() {
  local rc=$?
  if [ "$rc" -ne 0 ] && [ "${WORKTREE_CREATED:-0}" = "1" ]; then
    echo "ERROR: fork failed (exit $rc); rolling back worktree" >&2
    git -C "$REPO_ROOT" worktree remove "$WORKTREE_DIR" --force >/dev/null 2>&1 || true
    git -C "$REPO_ROOT" branch -D "$BRANCH_NAME" >/dev/null 2>&1 || true
  fi
}
trap cleanup_on_error EXIT

# --- Copy env files (each optional) ------------------------------------------
COPIED_ENV=()
for f in .env .env.local .env.development .env.development.local; do
  if [ -f "$REPO_ROOT/$f" ]; then
    cp "$REPO_ROOT/$f" "$WORKTREE_DIR/$f"
    COPIED_ENV+=("$f")
  fi
done

# --- PORT override goes in .env.development.local ----------------------------
# Vite and Next.js both load .env.development.local LAST in dev mode, so keys
# here override values copied from .env / .env.local. Writing to .env.worktree
# (a file no build tool reads) was a real bug — the fork would inherit the
# parent's port and try to bind on top of it.
ENV_OVERRIDE="$WORKTREE_DIR/.env.development.local"
if [ -s "$ENV_OVERRIDE" ]; then
  printf '\n' >> "$ENV_OVERRIDE"
fi
{
  echo "# Added by /fork for $TASK_NAME ($(date -u +%Y-%m-%dT%H:%M:%SZ))"
  echo "PORT=$PORT"
  echo "VITE_PORT=$PORT"
} >> "$ENV_OVERRIDE"

# Track that .env.development.local exists in the fork (for downstream output).
case " ${COPIED_ENV[*]+${COPIED_ENV[*]}} " in
  *" .env.development.local "*) ;;
  *) COPIED_ENV+=(".env.development.local") ;;
esac

# --- Worktree marker (informational only; not loaded by build tools) ---------
cat > "$WORKTREE_DIR/.fork.meta" <<EOF
TASK_NAME=$TASK_NAME
BRANCH=$BRANCH_NAME
PARENT_BRANCH=$PARENT_BRANCH
PARENT_SHA=$PARENT_SHA
PORT=$PORT
PKG_MANAGER=${PKG_MANAGER:-none}
CREATED=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF

# --- Detect shared-backend hazards -------------------------------------------
SHARED_BACKENDS=""
if [ ${#COPIED_ENV[@]} -gt 0 ]; then
  for f in "${COPIED_ENV[@]}"; do
    if [ -f "$WORKTREE_DIR/$f" ] && grep -Eq '^(DATABASE_URL|POSTGRES_URL|SUPABASE_URL|REDIS_URL|KV_URL|STRIPE_SECRET_KEY|ELEVENLABS_API_KEY)' "$WORKTREE_DIR/$f" 2>/dev/null; then
      SHARED_BACKENDS="yes"
      break
    fi
  done
fi

# --- Kick off install in background (skip if no package.json) ----------------
INSTALL_LOG="$WORKTREE_DIR/.fork-install.log"
INSTALL_PID=""
if [ -n "$PKG_MANAGER" ]; then
  (cd "$WORKTREE_DIR" && nohup "$PKG_MANAGER" install > "$INSTALL_LOG" 2>&1) &
  INSTALL_PID=$!
  disown "$INSTALL_PID" 2>/dev/null || true
fi

# --- Emit machine-readable summary --------------------------------------------
cat <<EOF
TASK_NAME=$TASK_NAME
BRANCH=$BRANCH_NAME
PARENT_BRANCH=$PARENT_BRANCH
PARENT_SHA=$PARENT_SHA
WORKTREE_DIR=$WORKTREE_DIR
PORT=$PORT
COPIED_ENV=${COPIED_ENV[*]+${COPIED_ENV[*]}}
SHARED_BACKENDS=$SHARED_BACKENDS
DIRTY_FILES=$DIRTY_FILES
PKG_MANAGER=$PKG_MANAGER
INSTALL_PID=${INSTALL_PID:-}
INSTALL_LOG=$INSTALL_LOG
EOF
