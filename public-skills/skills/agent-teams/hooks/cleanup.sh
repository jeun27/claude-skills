#!/usr/bin/env bash
# cleanup.sh — kill orphaned tmux sessions and local agent-team branches
# left behind by a finished or crashed agent-teams run.
#
# Usage: bash .claude/skills/agent-teams/hooks/cleanup.sh
#
# IMPORTANT: this script CONFIRMS before every destructive operation.
# It will never delete uncommitted work or branches without an explicit "y".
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

cd "$ROOT"

# ---------------------------------------------------------------------------
# 1. Orphaned tmux sessions (agent-team* or fhl)
# ---------------------------------------------------------------------------
if command -v tmux >/dev/null 2>&1; then
  SESSIONS=$(tmux ls 2>/dev/null | grep -E '^(agent-team|fhl)' | cut -d: -f1 || true)
  if [ -n "$SESSIONS" ]; then
    echo "Found orphaned tmux sessions:"
    echo "$SESSIONS"
    read -rp "Kill all? [y/N] " ans
    if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
      echo "$SESSIONS" | xargs -I {} tmux kill-session -t {}
      echo "Killed."
    else
      echo "Skipped tmux cleanup."
    fi
  else
    echo "No orphaned tmux sessions."
  fi
else
  echo "tmux not found — skipping session cleanup."
fi

# ---------------------------------------------------------------------------
# 2. Local agent-team/* branches
# ---------------------------------------------------------------------------
BRANCHES=$(git branch --list 'agent-team/*' | sed 's/^[ *]*//' || true)
if [ -n "$BRANCHES" ]; then
  echo ""
  echo "Local agent-team branches:"
  echo "$BRANCHES"
  read -rp "Delete all? [y/N] (uses git branch -D — destructive) " ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    echo "$BRANCHES" | xargs -I {} git branch -D {}
    echo "Deleted."
  else
    echo "Skipped branch cleanup."
  fi
else
  echo "No agent-team branches."
fi
