# Agent Teams — reference (load on demand)

Heavy reference content extracted from `SKILL.md` so it doesn't load on every invocation. Read sections as needed.

## Display mode — the truth about Warp

**Warp cannot host Claude Code's split-pane mode.** Claude Code only ships `tmux` and `iTerm2` adapters; adding a Warp adapter would require source changes to the Claude Code CLI itself (Warp doesn't expose the programmable pane-control API that iTerm2's Python API does). A skill cannot add it.

You have four workable paths inside Warp:

### Path 1 — In-process inside Warp (the realistic default)
All teammates run in your current Warp tab; you cycle through them. Zero setup; no tmux required.

```bash
claude --teammate-mode in-process
```

Or set it as the default in `~/.claude/settings.json`:
```json
{ "teammateMode": "in-process" }
```

Inside the session:
- `Shift+Down` — cycle through teammates; type to message the focused one
- `Enter` — open the focused teammate's session view
- `Esc` — interrupt that teammate's current turn
- `Ctrl+T` — toggle the shared task list

### Path 2 — Real split panes via tmux *inside* Warp
If you genuinely need each teammate visible at once, run tmux inside a Warp tab. Each teammate gets its own tmux pane.

```bash
tmux new -s fhl
claude --teammate-mode tmux
```

Navigate panes with tmux bindings (`Ctrl+b` then arrow keys). Warp's native pane controls don't apply here — you're inside a tmux session. Install tmux first if missing: `brew install tmux`.

### Path 3 — Warp launch configuration (Warp-native workspace)
A Warp launch configuration drops a multi-pane window pre-arranged for team work — lead pane on the left, dev servers and logs in side panes. Static layout (it doesn't dynamically follow teammate spawns), but it gives the rest of the workspace a Warp-native shape while the team itself runs in-process in the lead pane.

Save this to `~/.warp/launch_configurations/fhl-agent-team.yaml` and launch it from Warp's command palette ("Open Launch Configuration"). **Verify the YAML schema against Warp's current docs (https://docs.warp.dev/features/sessions/launch-configurations) before relying on it — Warp has changed the schema in the past.**

```yaml
---
name: FHL Agent Team
windows:
  - tabs:
      - title: agent-team
        layout:
          split_direction: horizontal
          panes:
            - command: "cd ~/Desktop/flowhighlevel && claude --teammate-mode in-process"
            - split_direction: vertical
              panes:
                - command: "cd ~/Desktop/flowhighlevel && npm run dev"
                - split_direction: horizontal
                  panes:
                    - command: "cd ~/Desktop/flowhighlevel/server && npm run dev"
                    - command: "cd ~/Desktop/flowhighlevel && npm test -- --watch"
```

### Path 4 — iTerm2 (true native split panes)
If true native split panes matter more than staying in Warp: switch to iTerm2 for team sessions. Install the [`it2` CLI](https://github.com/mkusaka/it2) and enable **iTerm2 → Settings → General → Magic → Enable Python API**. Then `claude` will use split panes automatically.

## Hooks — installation guide

Two hook scripts ship with this skill:
- `.claude/skills/agent-teams/hooks/task-completed.sh` — runs lint + typecheck + tests on task completion; exit 2 keeps the teammate working until green
- `.claude/skills/agent-teams/hooks/teammate-idle.sh` — skeleton; defaults to letting teammates idle. Project-specific re-engage logic goes in the marked TODO block.

**Wiring is manual.** This project's `.claude/settings.json` is denied for Claude write/edit (intentionally — to prevent skills from silently changing your harness config). To wire the hooks, paste the JSON below into the `hooks` block of `.claude/settings.json` yourself:

```json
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
```

If you already have a `TeammateIdle` entry pointing at the practice-library hook, you have two choices:
1. **Per-team isolation**: keep the practice-library hook for that team's lead/teammates only; add the agent-teams hook conditionally based on team name (the hook script can self-check `$CLAUDE_TEAM_NAME` and exit 0 early if it doesn't match — currently the `practice-library` script does not do this; you'd add the same guard to ours).
2. **Replace**: remove the practice-library entry if you no longer use that team. Don't blindly do this — confirm first.

After editing, restart any active Claude Code session for the new hooks to take effect.

## Merge-conflict protocol

When a teammate hits a merge conflict mid-run, follow this exact sequence — copy-pasteable at 2am.

### Teammate side (the one that hit the conflict)

1. Stop the current task immediately. Do NOT attempt to resolve.
2. Run: `git status` — capture the conflicted file list.
3. Set your task in the shared task list to `BLOCKED-merge-conflict: <file>`.
4. Send this exact message to the lead:
   ```
   Hit merge conflict. Files: <list>. Task paused. Awaiting lead resolution.
   ```
5. Wait. Do not edit the conflicted files.

### Lead side

1. Receive the conflict message. Pull up the file list.
2. Resolve in the lead's working tree:
   - **Trivial conflicts** (different lines): `git mergetool` or open the file and resolve manually.
   - **Same-line conflicts** where one side is clearly correct: `git checkout --theirs <file>` or `--ours <file>`.
   - **Genuine semantic conflict**: the two changes are incompatible — pick the one that aligns with the plan, document the override in the plan file's "Open questions" section, and reassign the discarded work as a follow-up task.
3. Stage + commit: `git add <file> && git commit -m "[lead] resolve conflict on <file>"`.
4. Message the teammate:
   ```
   Conflict resolved on <file>. Pull and re-run your task.
   ```
5. Teammate runs `git pull --rebase`, re-runs the verification command, marks task in-progress again.

If conflicts span more than 2 files, **stop the run** — that's a sign of bad file-ownership boundaries in the plan. Write a partial digest, exit, redesign the plan with cleaner ownership.

## Cleanup

Always have the **lead** run cleanup — never a teammate (their team context can resolve wrong and leave orphaned state):
```
Clean up the team
```

If cleanup fails because a teammate is still running:
```
Ask the <name> teammate to shut down
```

Then re-run cleanup.

If a tmux session persists after the team ends:
```bash
tmux ls
tmux kill-session -t <session-name>
```

## Token cost reality check

Each teammate is a full Claude session. 5 teammates ≈ 5× the tokens of a single session. Use teams when parallel exploration genuinely shortens *your* wall-clock — research, multi-lens review, debugging, multi-surface features. For routine bug fixes and small PRs a single session is cheaper and faster.

See cost band table in `SKILL.md` Phase 1 for unattended-run estimates.

## Troubleshooting

| Symptom                                         | Fix                                                                            |
| ----------------------------------------------- | ------------------------------------------------------------------------------ |
| Don't see teammates after spawn (Warp/in-proc)  | They're running but hidden — `Shift+Down` to cycle through them                |
| `tmux: command not found`                       | `brew install tmux`, then re-launch with `--teammate-mode tmux`                |
| Lead starts coding instead of delegating        | Check the lead has read its `<plan>.LEAD.md`; tell it to wait for teammates    |
| Lead shuts the team down too early              | Tell it the work isn't done; list remaining tasks; ask it to nudge the teammate |
| Permission prompts firing constantly            | Ran the Phase 1 pre-flight check? Add the missing commands to `.claude/settings.local.json` |
| Orphaned tmux session after exit                | `tmux ls` then `tmux kill-session -t <name>`                                   |
| `/resume` lost the in-process teammates         | Known limitation — ask the lead to spawn replacements with the same roles      |
| Teammate stalled on an error                    | Open its session (`Shift+Down` → `Enter`); give direct guidance or spawn a replacement |
| Teammate skipped a required skill               | Bounce the work back: name the skill they should have invoked and re-spawn or re-task them |
| Warp launch config doesn't open                 | Verify YAML against current Warp schema (docs.warp.dev) — Warp has changed it before |
| TaskCompleted hook says "package.json not found" | Hook is running outside repo — check `$CLAUDE_PROJECT_DIR` is set or run from repo root |
| 429 rate-limit on Opus 4.7 mid-run              | Lead pauses team, writes partial digest with `⚠️ rate-limited`, exits          |
| Teammate committed a file outside its ownership boundary | `git show --stat <sha>` to identify the off-scope file; `git revert <sha>` to undo cleanly; reassign the work to the rightful owner with tighter spawn-prompt language. Pattern signal: the spawn prompt was vague about ownership — tighten it before next run. |

## Limitations to know

- Claude Code agent teams cannot natively drive Warp panes — only tmux or iTerm2. (Source-level limitation, not a configuration gap.)
- One team per lead session; teams cannot nest
- All teammates inherit the lead's permission mode at spawn time
- Leadership cannot be transferred
- `/resume` and `/rewind` do not restore in-process teammates
- `.claude/settings.json` is denied for Claude write — hook installation is manual
