#!/usr/bin/env bash
# TaskCompleted hook for agent-teams workflows.
#
# Fires when a teammate marks a task complete. Runs lint + typecheck + tests
# against the project. Exit codes per the Claude Code hook spec:
#
#   0  — all checks pass; task completion is accepted
#   1  — setup / usage error (bad environment, missing PROJECT_DIR)
#   2  — a check failed; Claude Code reads stderr and re-engages the teammate
#         with that output as feedback, blocking completion until it's fixed
#
# To reproduce any failure locally, run the printed command from the repo root.
set -euo pipefail

# Only fire for the agent-teams team.
#  - Another team active (e.g. practice-library) → exit so we don't cross-fire.
#  - No team active (solo session) → exit so per-task TaskUpdate doesn't run
#    a full-repo lint/typecheck on every status change. Solo runs are
#    expected to verify scope-locally; the repo-wide gate is overkill there
#    and discourages live progress tracking via TaskUpdate.
# Set AGENT_TEAM_FORCE_GATES=1 to opt back into full gates outside agent-teams.
if [ "${AGENT_TEAM_FORCE_GATES:-}" != "1" ]; then
  if [ -z "${CLAUDE_TEAM_NAME:-}" ] || [ "$CLAUDE_TEAM_NAME" != "agent-teams" ]; then
    exit 0
  fi
fi

# ---------------------------------------------------------------------------
# Resolve project root
# CLAUDE_PROJECT_DIR is injected by the Claude Code hook runtime. Fall back to
# walking up from the script's own location (.claude/skills/agent-teams/hooks/).
# ---------------------------------------------------------------------------
if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
  ROOT="$CLAUDE_PROJECT_DIR"
else
  # hooks/ -> agent-teams/ -> skills/ -> .claude/ -> repo root
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
  ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
fi

if [ ! -f "$ROOT/package.json" ]; then
  echo "task-completed.sh: cannot locate package.json under ROOT=$ROOT" >&2
  exit 1
fi

cd "$ROOT"

# ---------------------------------------------------------------------------
# Opt-in skip for repo-wide gates.
#
# When `AGENT_TEAM_SKIP_REPO_GATES=1` is exported in the lead's environment,
# we skip lint+typecheck+test. This is intended for runs where:
#   - the full-repo lint OOMs at default heap (large React+TS monorepo), or
#   - there is pre-existing debt in unrelated files that would block teammates
#     on issues they didn't introduce.
#
# When skip is on, every teammate is responsible for running their own scoped
# verification (per-role command from the plan file) BEFORE marking complete.
# The lead reviews each teammate's commit and the digest enforcement below
# still fires, so the safety net at the lead level is preserved.
#
# Default (env var unset) = full gates run, original behavior.
# ---------------------------------------------------------------------------
if [ "${AGENT_TEAM_SKIP_REPO_GATES:-}" = "1" ]; then
  echo "task-completed: AGENT_TEAM_SKIP_REPO_GATES=1 — skipping full-repo lint/typecheck/test." >&2
  echo "task-completed: per-role scoped verification is the teammate's responsibility." >&2
else
  # ---------------------------------------------------------------------------
  # Step 1: lint
  # ---------------------------------------------------------------------------
  echo "task-completed: running lint..." >&2
  if ! npm run lint 2>&1; then
    cat >&2 <<'ERRMSG'

Lint failed. Fix the reported issues before marking this task complete.
Reproduce locally: npm run lint
ERRMSG
    exit 2
  fi

  # ---------------------------------------------------------------------------
  # Step 2: typecheck
  # ---------------------------------------------------------------------------
  echo "task-completed: running typecheck..." >&2
  if ! npm run typecheck 2>&1; then
    cat >&2 <<'ERRMSG'

Type-check failed. Fix all TypeScript errors before marking this task complete.
Reproduce locally: npm run typecheck
ERRMSG
    exit 2
  fi

  # ---------------------------------------------------------------------------
  # Step 3: tests
  # ---------------------------------------------------------------------------
  # Pass --run explicitly so vitest does not enter watch mode even when the npm
  # script already includes it — harmless duplication, safe to re-run.
  echo "task-completed: running tests..." >&2
  if ! npm test -- --run 2>&1; then
    cat >&2 <<'ERRMSG'

Tests failed. Fix all failing tests before marking this task complete.
Reproduce locally: npm test -- --run
ERRMSG
    exit 2
  fi

  echo "task-completed: all checks passed." >&2
fi

# ---------------------------------------------------------------------------
# Step 4 (lead only): enforce progress digest before close-out
# Lead-only: enforce that the plan file has a written progress digest before
# the lead can mark its final task complete. Other teammates skip this check.
# ---------------------------------------------------------------------------
if [ "${CLAUDE_TEAM_ROLE:-}" = "lead" ] && [ -n "${AGENT_TEAM_PLAN_FILE:-}" ] && [ -f "$AGENT_TEAM_PLAN_FILE" ]; then
  # Check that a `## Progress digest` heading exists AND has non-placeholder
  # content under it. We look for the heading, then scan up to 30 subsequent
  # lines for a non-blank line that is NOT the placeholder "_(filled in at end)_".
  DIGEST_OK=0
  if grep -q '^## Progress digest' "$AGENT_TEAM_PLAN_FILE"; then
    # Use awk: after we hit the heading, look for a non-blank, non-placeholder line.
    if awk '
      /^## Progress digest/ { found=1; next }
      found && /^## / { exit 1 }
      found && NF > 0 && !/^\s*_\(filled in at end\)_\s*$/ { print; exit 0 }
    ' "$AGENT_TEAM_PLAN_FILE" | grep -q .; then
      DIGEST_OK=1
    fi
  fi

  if [ "$DIGEST_OK" -eq 0 ]; then
    cat >&2 <<EOF

Lead role: progress digest is missing or empty in $AGENT_TEAM_PLAN_FILE.
Write the digest before marking the final task complete. The digest must
include: status flag (✅ done / ⚠️ partial / ❌ blocked / ⚠️ rate-limited),
what shipped (with paths), what was deferred, open questions for the user.
EOF
    exit 2
  fi
fi

exit 0
