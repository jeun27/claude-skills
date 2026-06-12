#!/usr/bin/env bash
# verify-setup.sh — pre-flight check before starting an agent-teams run.
#
# Usage: bash .claude/skills/agent-teams/hooks/verify-setup.sh
#
# Exit codes:
#   0  — all required checks pass
#   1  — one or more required checks failed (optional checks only warn)
set -euo pipefail

# ---------------------------------------------------------------------------
# Resolve project root
# ---------------------------------------------------------------------------
if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
  ROOT="$CLAUDE_PROJECT_DIR"
else
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
  ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
fi

HOOKS_DIR="$ROOT/.claude/skills/agent-teams/hooks"
SETTINGS="$ROOT/.claude/settings.json"
SETTINGS_LOCAL="$ROOT/.claude/settings.local.json"
PLANS_DIR="$ROOT/docs/superpowers/plans"

PASS=0
FAIL=0

pass() { echo "  [✅] $1"; PASS=$((PASS + 1)); }
fail() { echo "  [❌] $1"; [ -n "${2:-}" ] && echo "       Fix: $2"; FAIL=$((FAIL + 1)); }
warn() { echo "  [⚠️ ] $1 (warning — will not fail the check)"; }

echo "Agent Teams setup check:"

# ---------------------------------------------------------------------------
# Check 1: CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1 in settings.json env block
# ---------------------------------------------------------------------------
if [ -f "$SETTINGS" ] && grep -q 'CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS' "$SETTINGS"; then
  pass "Experimental flag set (CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS in $SETTINGS)"
else
  fail "Experimental flag not found in $SETTINGS" \
    "Add \"CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS\": \"1\" to the env block in .claude/settings.json"
fi

# ---------------------------------------------------------------------------
# Check 2: All four hook scripts exist and are executable
# ---------------------------------------------------------------------------
HOOKS_OK=1
for HOOK in task-completed.sh teammate-idle.sh verify-setup.sh cleanup.sh; do
  HOOK_PATH="$HOOKS_DIR/$HOOK"
  if [ ! -f "$HOOK_PATH" ]; then
    fail "Hook missing: $HOOKS_DIR/$HOOK" "Run: touch '$HOOK_PATH' && chmod +x '$HOOK_PATH'"
    HOOKS_OK=0
  elif [ ! -x "$HOOK_PATH" ]; then
    fail "Hook not executable: $HOOKS_DIR/$HOOK" "Run: chmod +x '$HOOK_PATH'"
    HOOKS_OK=0
  fi
done
if [ "$HOOKS_OK" -eq 1 ]; then
  pass "All four hook scripts exist and are executable"
fi

# ---------------------------------------------------------------------------
# Check 3: settings.json has TaskCompleted + TeammateIdle hook entries
# ---------------------------------------------------------------------------
TC_WIRED=0
TI_WIRED=0

if [ -f "$SETTINGS" ]; then
  grep -q 'agent-teams/hooks/task-completed.sh' "$SETTINGS" && TC_WIRED=1 || true
  grep -q 'agent-teams/hooks/teammate-idle.sh' "$SETTINGS" && TI_WIRED=1 || true
fi

if [ "$TC_WIRED" -eq 1 ] && [ "$TI_WIRED" -eq 1 ]; then
  pass "TaskCompleted and TeammateIdle hooks wired in $SETTINGS"
elif [ "$TC_WIRED" -eq 0 ] && [ "$TI_WIRED" -eq 0 ]; then
  fail "Neither TaskCompleted nor TeammateIdle hook is wired in $SETTINGS" \
    "Paste the hooks snippet from .claude/skills/agent-teams/reference.md §Hooks"
elif [ "$TC_WIRED" -eq 0 ]; then
  fail "TaskCompleted hook not wired in $SETTINGS" \
    "Paste the hooks snippet from .claude/skills/agent-teams/reference.md §Hooks"
else
  fail "TeammateIdle hook not wired in $SETTINGS" \
    "Paste the hooks snippet from .claude/skills/agent-teams/reference.md §Hooks"
fi

# ---------------------------------------------------------------------------
# Check 4 (optional): settings.local.json allowlist — report present/missing
# ---------------------------------------------------------------------------
IMPORTANT_PERMS=("gh pr create" "npx playwright" "git push")
FOUND_PERMS=()
MISSING_PERMS=()

if [ -f "$SETTINGS_LOCAL" ]; then
  for PERM in "${IMPORTANT_PERMS[@]}"; do
    if grep -q "$PERM" "$SETTINGS_LOCAL" 2>/dev/null; then
      FOUND_PERMS+=("$PERM")
    else
      MISSING_PERMS+=("$PERM")
    fi
  done
  PERM_MSG="Allowed: [${FOUND_PERMS[*]:-none}]"
  [ "${#MISSING_PERMS[@]}" -gt 0 ] && PERM_MSG="$PERM_MSG  |  Not found: [${MISSING_PERMS[*]}]"
  warn "$PERM_MSG"
else
  warn "No $SETTINGS_LOCAL found — cannot check command allowlist"
fi

# ---------------------------------------------------------------------------
# Check 5: docs/superpowers/plans/ exists and is writable
# ---------------------------------------------------------------------------
if [ -d "$PLANS_DIR" ] && [ -w "$PLANS_DIR" ]; then
  pass "Plan directory exists and is writable ($PLANS_DIR)"
else
  fail "Plan directory missing or not writable: $PLANS_DIR" \
    "Run: mkdir -p '$PLANS_DIR' && chmod u+w '$PLANS_DIR'"
fi

# ---------------------------------------------------------------------------
# Check 6 (informational): report active display mode (single vs multi-pane)
# Default: in-process (single-pane). Override via `claude --teammate-mode tmux`
# at launch, or `"teammateMode": "tmux"` in ~/.claude/settings.json.
# ---------------------------------------------------------------------------
USER_SETTINGS="$HOME/.claude/settings.json"
PROJECT_MODE=""
USER_MODE=""
[ -f "$SETTINGS" ] && PROJECT_MODE=$(grep -o '"teammateMode"[[:space:]]*:[[:space:]]*"[^"]*"' "$SETTINGS" 2>/dev/null | sed 's/.*"\([^"]*\)"$/\1/' || true)
[ -f "$USER_SETTINGS" ] && USER_MODE=$(grep -o '"teammateMode"[[:space:]]*:[[:space:]]*"[^"]*"' "$USER_SETTINGS" 2>/dev/null | sed 's/.*"\([^"]*\)"$/\1/' || true)

EFFECTIVE_MODE="${PROJECT_MODE:-${USER_MODE:-in-process}}"
case "$EFFECTIVE_MODE" in
  in-process)
    echo "  [ℹ️ ] Display mode: single-pane (in-process) — default. Cycle teammates with Shift+Down."
    ;;
  tmux|iterm)
    echo "  [ℹ️ ] Display mode: multi-pane ($EFFECTIVE_MODE) — teammates render in separate panes."
    if [ "$EFFECTIVE_MODE" = "tmux" ] && ! command -v tmux >/dev/null 2>&1; then
      fail "tmux mode set but tmux is not installed" "Run: brew install tmux"
    fi
    ;;
  *)
    warn "Unknown teammateMode value: '$EFFECTIVE_MODE' (expected: in-process, tmux, iterm)"
    ;;
esac

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
TOTAL=$((PASS + FAIL))
echo "$PASS/$TOTAL checks passed."

# ---------------------------------------------------------------------------
# Action block: if hook wiring is missing, print the paste-ready JSON inline
# so the user doesn't have to open reference.md to copy it. Claude Code cannot
# write .claude/settings.json (denied), so this is the lowest-friction path.
# ---------------------------------------------------------------------------
if [ "$TC_WIRED" -eq 0 ] || [ "$TI_WIRED" -eq 0 ]; then
  cat <<'WIRE'

────────────────────────────────────────────────────────────────────────────
ACTION REQUIRED — paste this into the `hooks` block of .claude/settings.json
────────────────────────────────────────────────────────────────────────────

{
  "hooks": {
    "TaskCompleted": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$CLAUDE_PROJECT_DIR/.claude/skills/agent-teams/hooks/task-completed.sh",
            "timeout": 300,
            "statusMessage": "Running lint + typecheck + tests on task completion"
          }
        ]
      }
    ],
    "TeammateIdle": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$CLAUDE_PROJECT_DIR/.claude/skills/agent-teams/hooks/teammate-idle.sh",
            "timeout": 10,
            "statusMessage": "Checking agent-team idle state"
          }
        ]
      }
    ]
  }
}

If `.claude/settings.json` already has a `hooks` block, merge — do not
overwrite. After saving, restart any active Claude Code session.

If a `TeammateIdle` entry already points at practice-library:
  - Both can coexist — both scripts now have a $CLAUDE_TEAM_NAME guard
    (the agent-teams script does; add the same guard to practice-library
    if you haven't yet).
  - Or replace the practice-library entry if that team is dormant.
────────────────────────────────────────────────────────────────────────────
WIRE
fi

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
