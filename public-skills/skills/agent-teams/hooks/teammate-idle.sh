#!/usr/bin/env bash
# TeammateIdle hook for agent-teams workflows.
#
# Fires when a teammate is about to go idle. Exit codes per the Claude Code
# hook spec:
#
#   0  — let the teammate idle (they are done or there is nothing to check)
#   2  — keep the teammate working; Claude Code sends stderr as feedback to
#         the model so it can pick up the next task
set -euo pipefail

# Only fire for the agent-teams team. If another team (e.g. practice-library)
# is active, exit cleanly so we don't cross-fire.
if [ -n "${CLAUDE_TEAM_NAME:-}" ] && [ "$CLAUDE_TEAM_NAME" != "agent-teams" ]; then
  exit 0
fi

# ---------------------------------------------------------------------------
# Resolve project root (same convention as task-completed.sh)
# ---------------------------------------------------------------------------
if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
  ROOT="$CLAUDE_PROJECT_DIR"
else
  # hooks/ -> agent-teams/ -> skills/ -> .claude/ -> repo root
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
  ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
fi

# ---------------------------------------------------------------------------
# Re-engage logic: read the plan file and check for unchecked tasks.
#
# AGENT_TEAM_PLAN_FILE is set by the lead at spawn time and points to the
# plan .md file for this run (e.g. docs/superpowers/plans/2026-XX-YY-slug.md).
# If the var is unset or the file is missing, there is nothing to check —
# let the teammate idle (they may be done or running without a managed plan).
# ---------------------------------------------------------------------------
PLAN_FILE="${AGENT_TEAM_PLAN_FILE:-}"
if [ -z "$PLAN_FILE" ] || [ ! -f "$PLAN_FILE" ]; then
  # No plan file configured — let teammate idle (they're done or unmanaged)
  exit 0
fi

if grep -q '^- \[ \]' "$PLAN_FILE"; then
  NEXT=$(grep -m1 '^- \[ \]' "$PLAN_FILE")
  cat >&2 <<EOF
Plan still has unchecked tasks. Pick up the next one before idling:
  $NEXT
Re-read the plan: $PLAN_FILE
EOF
  exit 2
fi

exit 0
