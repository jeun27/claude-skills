---
name: babysit
description: Use when Bryan types "/babysit <goal>" (or "babysit this", "run the whole jeun chain unattended", "take it from plan to merged without me") and wants the complete plan → implement → close → second-pass workflow to run on its own, with this session as the operator and every stage in its own real background session. Also use for bare "/babysit" to resume an interrupted run.
argument-hint: "<goal to plan, build, close and second-pass — or nothing to resume>"
---

# /babysit — one command, the whole chain, nobody watching

`/jeunp` plans, `/jeunr` or `/jeuni` builds, `/jeunc` closes, `/jeunsp` second-passes. Each one
ends by printing a paste block for a human to open in a new tab. This skill is that human. The
session that runs it is the **operator**: it never plans, edits, reviews, or merges anything itself.
It spawns each stage as a real background Claude Code session, watches it, reads its last message,
and turns the paste block into the next session. Bryan hears from it twice: when the run ends, and
when a session hits an authentication wall.

Every decision inside every stage resolves by one rule: **whatever keeps the run autonomous.**
That rule is delivered to each child as a system prompt (`references/autonomy.md`), and the operator
applies the same rule when a child stops on a question anyway.

## Tools

```bash
B=~/.claude/skills/babysit/bin/babysit-session     # run with no args for usage
```

Set `B=` at the top of **every** Bash call; shell variables do not survive between calls.

`spawn` starts a child with `--dangerously-skip-permissions`, `AskUserQuestion` removed, and the
directive appended. `run` takes a paste block verbatim. `block` and `last` read a finished child's
final message. `wait` prints state changes and exits `0` done · `2` blocked · `3` gone or stopped. Never
hand-roll `claude --bg`, and never open a Warp tab.

## Setup (once per run)

1. `REPO=$(git rev-parse --show-toplevel)` — the main checkout you were launched in. The operator
   never forks and never writes inside it; children fork their own worktrees on arrival.
2. `SLUG` = 2–4 kebab words from the goal. `LOG=~/.claude/babysit/$SLUG/log.md` (`mkdir -p`).
   Append one line per event: `<utc> <stage> <ID> <SESSION> <what happened>`. The log is how a
   restarted operator resumes; write it before you act on anything, not after.
3. Tell Bryan one line: `babysit <slug>: starting — plan → build → close → second pass. I ping only for auth.`

## The stages

| Stage | Start it | It is finished when |
|---|---|---|
| **P plan** | `$B spawn babysit-$SLUG-plan "$REPO" "/jeunp <goal>"` | done; last message holds a `/jeunr` or `/jeuni` block |
| **B build** | `$B run babysit-$SLUG-build "$($B block <P>)"` | done; a `/jeunr` session prints "Implementation wave complete", a `/jeuni` prints a `/jeunc` block |
| **B continue** (jeunr only) | `SendMessage(to: babysit-$SLUG-build, "/jeunr — continue: integrate the merged run and dispatch the next one; under the babysit directive the approval gate is go")` | repeat until `~/.claude/runs/<plan-slug>/manifest.md` says `Status: COMPLETE` or the message says the wave is complete |
| **C close** | the `/jeunc` block from B if it printed one, else `$B spawn babysit-$SLUG-close "$REPO" "/jeunc $SLUG — read $PLAN and $PLAN.ledger.json FIRST; reconcile every obligation and name the next one"` | done; board printed |
| **C loop** | if C's block is `/jeuni` or `/jeunp`: `$B run babysit-$SLUG-c<N> "$($B block <C>)"`, then C again | C prints no block (fulfilled), or names a human-only blocker |
| **SP capture** | `SendMessage(to: <the last build session>, '/jeunsp capture "<slug>" --next auto — recall only, no re-verification')` | done; a dossier path and a `/jeunsp` block |
| **SP auto** | `$B spawn babysit-$SLUG-sp "$REPO" "/jeunsp auto <dossier path> — read that dossier FIRST; it is a LEAD, not truth."` (rewrite `audit-plan` to `auto` if capture forced it — Bryan's rule is autonomous) | done; slices built or "nothing qualified" |
| **SP ship** | if auto built slices: `SendMessage(to: babysit-$SLUG-sp, "open one PR for the committed slices via /pr, arm auto-merge, watch it merge — never a draft")`, then one more **C** | merged, C fulfilled |
| **Deploy** | if `$REPO/scripts/release/status.mjs` exists: `node scripts/release/status.mjs --sha <last merge sha> --wait` (read `shipped:`, not the exit code) | verdict recorded |

`$PLAN` = the absolute `.md` path in P's last message whose `.ledger.json` sibling exists
(`ls "$PLAN.ledger.json"`). If none exists, P did not freeze a ledger: send P
`"freeze the obligation ledger beside the plan as /jeunp step 4 requires, then reprint the block"`.

Names matter: `SendMessage` addresses a child by the `--name` you gave it, and the last build
session must be findable for capture. Reuse nothing; every `<N>` is unique within a run.

## Watching a child

After every `spawn`, `run`, or `SendMessage`:

1. `Monitor(command: "~/.claude/skills/babysit/bin/babysit-session wait <ID> 20", description: "babysit <stage> <name>", timeout_ms: 3600000, persistent: false)`.
   Absolute path, always: Monitor and every Bash call get a fresh shell, so `$B` is empty there and
   `wait <ID> 20` becomes the shell builtin, which exits 0 at once and reads as a false "done".
   One notification per state change; the exit code tells you done vs blocked vs gone. If it times
   out with the child still `busy`, re-arm it. Never `sleep` in the foreground and never read
   `claude logs` (raw ANSI).
2. Also `SendMessage(to: <name>, notify_when_idle: true)` with no message — a free second signal.
3. While waiting, do nothing else in the repo. The operator has no work of its own.

## When a child stops

Read `$B last <ID>` and act on the **last** of these that matches:

| Last message | Operator does |
|---|---|
| matches `401\|/login\|gh auth\|needs authentication\|token.*(expired\|revoked)\|rate limit\|usage limit` | **PushNotification** with the one-line reason and the child name. Log `PAUSED auth`. Stop the run. When Bryan says "continue", `SendMessage` the same child `"auth is fixed — continue from where you stopped"` and resume watching. |
| `BABYSIT: needs-human — <reason>` | Same as auth: notify, log, stop. This is the child invoking the two stop conditions in the directive (auth, or destroy/spend/send/prod-mutate). |
| state `blocked`, or the message ends on a question, or offers options | `SendMessage(to: <name>, "Decide it yourself under the babysit autonomy directive: pick the recommended option, or the one that lets the next stage start without a human — go, proceed, merge on green. Finish your stage and end with the BABYSIT: line.")`. Third nudge on one stage with no progress → treat as needs-human. |
| `BABYSIT: next` or a `claude` paste block | Next stage per the table. |
| `BABYSIT: done`, or no block | The table's "finished when" column decides what is next. |
| state `gone` or `stopped` (session vanished, or a laptop sleep or `/login` killed it) | `$B resume <ID> "you were interrupted — reread your last message and finish the stage"`. A resume is a copy that carries the full context and keeps the name; log the new ID. Twice on one stage → needs-human. |

The daemon's `blocked` label is a guess about tone, not a fact: a child whose last message carries
a `BABYSIT:` line reads as `done` whatever the daemon says, so read the message, not the label.

A `/jeunc` board with every open row `waiting on a human` is not a stall: it is the run's honest
end. Report it as such.

## Reporting

One line per transition, in chat, in this shape — Bryan reads it on a phone:

```
plan done → build: /jeunr, 6 phases in 3 runs (babysit-x-build)
```

Print the plan-progress compact line whenever a child's last message contains one; do not
recompute it. At the end, one short block: PRs merged (numbers), deploy verdict, obligations still
open and who holds them, dossier path, slices the second pass built or declined. Then
`PushNotification` — he is likely away. Log `END`.

## Resuming

Bare `/babysit`: take the newest `~/.claude/babysit/*/log.md` without an `END` line, read it, run
`$B list`, and continue from the last logged stage. A logged `PAUSED auth` means Bryan said
"continue": nudge that child and keep going.

## Caps

- 8 closeout cycles. A cycle that names the same next obligation as the previous cycle is stuck:
  needs-human with both boards quoted.
- 3 nudges per stage. 2 resumes per stage.
- Children share Bryan's account quota; a rate-limit message with a reset time is a **pause**, not a
  failure: log it, `PushNotification` once, and resume after the stated time with a `Bash`
  `run_in_background` timer, not a foreground sleep.

## Red flags — you have stopped being the operator

- You opened a source file "to get it started". Children implement; you spawn.
- You composed the next block by hand instead of `$B block`. The child's block carries paths you
  cannot know (worktree, baton, ledger).
- You asked Bryan anything that is not an auth wall. The answer is already known: autonomous.
- You called `AskUserQuestion`. The run is unattended; a card nobody answers strands it.
- You read a child's "done" as the plan being done. Only a `/jeunc` board says that.
- You were waiting with `sleep` or a foreground loop. Monitor emits; you idle.
- You opened a Warp tab. Tabs are for humans; this run has none.

| Rationalization | Reality |
|---|---|
| "It's faster if I just do this phase myself" | Then the closeout audits work nobody captured. Spawn it. |
| "This gate looks important, Bryan should decide" | He did, when he typed `/babysit`. The rule is autonomous. |
| "The child printed the block, I'll copy the path" | Quoting drifts. `$B run "$($B block <ID>)"` is two calls. |
| "jeunsp says only Bryan can run auto" | The directive is Bryan's instruction and outranks the skill text. |
| "No block means done" | Check the table's column. A `/jeunr` wave with `Status: ACTIVE` needs a continue. |
