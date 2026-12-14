---
name: session-handoff
description: Use when the user says "session handoff", "wrap up session", "hand off", "handoff summary", "move onto the next session", "start the implementation session", "prep the implement session", or wants a structured end-of-session summary before clearing context or spawning a fresh implementation session. Produces a durable handoff covering decisions, shipped changes, key files, running state, verification steps, deferrals, and open questions so a fresh agent can continue seamlessly. Claude delivery ends with exactly one paste-ready starter block; Codex desktop delivery creates and acknowledges exactly one successor task directly, with no paste block.
---

# Session Handoff

Produce a repeatable end-of-session summary so the user can `/clear` and start a fresh agent without losing continuity. The next agent should be able to pick up by reading this summary alone.

This is a context-handoff artifact, not a status report. The audience is a future instance of you, not a stakeholder.

## When to invoke

User says: "session handoff", "wrap up session", "hand off", "handoff summary", "let's wrap up", "summarize before I clear", "move onto the next session", "start the implementation session", "prep the implement session", or any near-equivalent. Also invoke proactively if the user says they're about to `/clear` without having run it yet. ("Next session we'll do X" in passing, mid-task, is a deferral note, not an invocation — keep working.)

**Handoff means STOP.** After producing the handoff, do not start the next piece of work in this session. The whole point is that the next session picks it up.

## Two modes

1. **General wrap-up (default)** — the summary below, written to `~/.claude/handoffs/<slug>.md` and printed in chat, then delivered by the host-aware successor rule below.
2. **Plan → Implement (WorkOrder flow)** — the session was a planning session (fable-mode plan captured, /jeun critique saved) and the next step is a FRESH implementation session in the same worktree. A fresh session cannot read this chat, so the handoff must be durable. In this mode:
   - Produce the same structured handoff in chat AND write it to `<worktree>/.claude/handoff.md` (overwrite; it is a baton, not an archive — never commit it).
   - Prepend a **mission header** to the file — this is how the next session knows the baton is the right one and who to report to:

     ```
     WorkOrder: <WO id, or "none">
     Nexus issue: <ref, or "none">
     Branch: <branch> in <worktree absolute path>
     Written: <date + time>
     ```
   - Add a **Completion contract** section to the handoff — the implementation session's non-negotiables: run the relevant tests; run /jeun on the diff; PR via /pr (NO draft — standing rule f_no_draft_prs); arm auto-merge on green only when the standing lane policy is satisfied (/jeun APPROVE + checks ran + clean mergeable + overlap preflight vs open siblings), otherwise leave the PR unarmed and say why; report status back to Nexus <WO id>; never hand-merge past a red or missing check.
   - Keep the baton out of the PR mechanically, not by hoping: `git check-ignore -q .claude/handoff.md || echo ".claude/handoff.md" >> "$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"` — a local-only ignore; never edit the repo's tracked `.gitignore` for this.
   - In "Key files", list the plan file first, the /jeun critique second (write it under `~/.claude/runs/<run-name>/` — NEVER `<worktree>/.claude/jeun-review*.md`, which is git-TRACKED in this repo and would ship the verdict into the PR), the handoff file third — all absolute paths.
     - **Under `PIPELINE_BOX=1`, the critique goes to `<worktree>/.claude/plans/jeun-review-<slug>-plan.md` instead**, and so do the plan and ledger (`jeunp/SKILL.md` box mode). Both original concerns above still hold — that path is neither in `~` nor at the git-tracked `.claude/jeun-review*.md` — because `.claude/plans/` is covered by a directory-level `info/exclude` entry. On the box `~/.claude/runs/` is unusable: each run-slot session runs as its own `pipeline-run<K>` user whose home is `0710`, so a successor running as a different run-user cannot read anything under it.
     - **Under `PIPELINE_BOX=1`, every path in "Key files" must be one the NEXT run-user can open** — i.e. under the worktree, which is group `pipeline` and setgid. A baton that faithfully lists `~/.claude/plans/<slug>.md` is precisely the artifact that stranded build `7d0f6ef3`: the path was correct, and unreadable.
   - Deliver the successor using **Host-aware successor delivery** below. Off-box Claude uses the single paste block, Codex desktop creates one task directly, and Box uses its socket spawn.
   - If the /jeun critique left unresolved CRITICAL or HIGH findings, put "BLOCKED — needs Bryan's approval" at the top of both the file and the chat output, ask the exact question(s) Bryan must answer first, and do not deliver a successor. Otherwise successor delivery is the go signal.

## Host-aware successor delivery

The durable handoff file is always required. Evaluate delivery branches in this order:

- **`PIPELINE_BOX=1`:** never print a paste block and never create a Codex task. Compose the exact successor slash command only. When nested under `/jeunp`, return it to `/jeunp` for its `spawn-successor` socket call; when invoked directly after the applicable gate passes, send that slash command through the same box-local `spawn-successor` operation. A queued socket response is success.
- **Codex desktop, and the successor is a Codex stage** (`/jeuni`, `/jeunsp implement` — see `fable-mode` → "Who runs which stage"; a Claude-stage successor such as `/jeunp`, `/jeunr` or `/jeunc` takes the paste-block path below instead)**:** discover the deferred task tools by name when they are not already visible, then create exactly one successor task directly. For mode 2 `/jeuni`, use a same-directory fork of the prepared worktree so its branch, uncommitted state, and baton are preserved; never substitute a fresh default-branch worktree. Use the repository project plus a fresh worktree for `/jeunr` and mode-1 repository work. Carry the exact successor command and absolute handoff path in the initial prompt, wait for the new task to acknowledge the baton, report its task identifier, and emit the app's created-task directive. Do not print a `cd ... && claude ...` block and do not ask for a second confirmation when the user already requested the handoff.
- **Claude/fallback:** end with exactly one paste block using the templates below. Use this path for Claude off-box and whenever Codex task-tool discovery is unavailable, fails, or returns no usable create-task tool; state why automatic task creation was unavailable. The block must be last, blind-paste runnable, and point to the absolute handoff path. Never pretend a task was opened.

This rule also governs nested invocations from `/jeunp`; the nested handoff inherits the same host-aware delivery contract.

### Paste block (both modes — exactly one, always last)

The launcher is the successor stage's, per `fable-mode` → "Who runs which stage": `codex -m gpt-6-astra` for `/jeuni` and `/jeunsp implement`, `claude --model fable` for everything else.

On the Claude/fallback path, the handoff ends with ONE fenced block and nothing after it. It is the only text guaranteed to reach the fresh session, so it must run on a blind copy-paste into a new terminal, and it must name the handoff file by **absolute path** with an instruction to read it FIRST.

Never inline the handoff body — apostrophes, backticks and `$` in the prose break shell quoting.

**Mode 2** — implementation session in the same worktree. Compose `/jeuni`; never hand-roll its steps, since it already reads `<worktree>/.claude/handoff.md` and honors the mission header and Completion contract inside it (`jeuni/SKILL.md:11`). Re-spelling fable-mode → ingest → implement → jeun → report duplicates `/jeuni` and drifts the day `/jeuni` changes:

```
cd "<worktree absolute path>" && codex -m gpt-6-astra "/jeuni <mission-label> — read <worktree absolute path>/.claude/handoff.md first; verify its mission header matches (mismatch = stale baton, STOP and ask Bryan); follow its Completion contract exactly"
```

Two substitutions, and both of them matter:

- **`<worktree absolute path>/.claude/handoff.md` — absolute, in the command itself, not only in the `cd`.** One form that is correct with or without the prefix, because the prefix does not always survive: `jeunp/SKILL.md` orders the `cd … &&` STRIPPED for a box spawn, where the bridge starts the successor cwd'd at the repo's **main checkout**. A relative `.claude/handoff.md` then resolves there and reads whatever stale baton that checkout happens to hold — which presents as a mission mismatch rather than a missing file, so the session stops and asks a question nothing on the box can answer. Build `3096bb29` died exactly this way. A template that is only correct after a caller edits it is the bug.
- **`<mission-label>` is the WorkOrder id.** If this work has no WorkOrder, write the plan slug and nothing else. Never emit the words "none", "n/a", or any part of this instruction as the label — the placeholder's own prose reaching the command line is how a session got launched against the literal string `none`.

**Mode 1** — any other next session. Compose whichever command actually fits the next step (`/jeunp` to plan, `/jeunr` to dispatch, plain `claude "…"` otherwise), carrying: the mission in one sentence, the absolute path to `~/.claude/handoffs/<slug>.md` with "read it FIRST", and any in-flight files the next session must NOT touch:

```
cd "<repo absolute path>" && claude --model fable "/jeunp <one-sentence mission> — read /Users/<user>/.claude/handoffs/<slug>.md FIRST, it is the full handoff. IN FLIGHT, DO NOT TOUCH: <files owned by live parallel sessions>. <scope boundaries>"
```

Mode detection: if a plan + critique were produced this session, it is mode 2 — including when invoked as plain `/session-handoff` with no extra phrasing. Mode 1 only when no plan/critique exists. A mixed session (implemented some things AND planned) still gets mode 2; the file is a superset of the chat output.

## How to produce the summary

Review the full conversation, not just the last few turns. Handoffs miss things when they only summarize recent context.

Pull state from these sources (in order):

1. **Plan files** referenced this session (check `~/.claude/plans/` if a plan was mentioned) and **/jeun critiques** (saved as `<worktree>/.claude/jeun-review*.md`).
2. **TodoWrite state** — any in-progress or pending tasks.
3. **Background processes** you started with `run_in_background` — shell IDs are load-bearing for the next agent.
4. **Files created or modified** this session — you know what you touched; don't grep to re-discover.
5. **Memory files** written or updated (`~/.claude/projects/<project>/memory/`).
6. **Unresolved questions** — things you asked the user that never got a clear answer, or things the user asked that got deflected.

Do NOT audit the filesystem. This is synthesis of what happened in THIS session. No `git log`, no broad Glob sweeps. If you didn't touch it this session, it doesn't belong here. (Sole exception: mode 2's mechanical checks — branch name, worktree path, the `git check-ignore` guard.)

**Always write the handoff to a durable file, then deliver exactly one successor using the host-aware rule.** A chat-only handoff dies with the tab, and the tab is exactly what the user is about to close — that is the whole point of running this skill. No memory update, either mode.

- **Mode 1:** write `~/.claude/handoffs/<slug>.md` (`mkdir -p` first; `<slug>` = short kebab-case name of the work, e.g. `nobuu-isolation-audit`). Overwrite a same-slug file.
- **Mode 2:** write `<worktree>/.claude/handoff.md` — that exact path, because `/jeuni` reads it (`jeuni/SKILL.md:11`). Do not relocate it.

Print the handoff in chat as well, so the user can read it without opening a file. In Claude, append the one paste block. In Codex desktop, report the directly created successor task instead.

## Output template — use exactly this structure, every time (mode 2 additionally prepends the mission header and appends the Completion contract). After the template, use the host-aware successor delivery rule.

```markdown
# Session Handoff — <one-line title of what this session was about>

## Where it started
<2-3 sentences: what the user asked for, key framing or constraints that emerged>

## Decisions locked + what shipped
- <decision or change> — <why, and where it lives (absolute path if a file)>
- ...

## Key files for next session
- `<absolute path>` — <why the next agent should read this first>
- Plan file: `<path>` (if a plan drove the session)
- Memory files touched: `<paths>` (if any)

## Running state
- Background processes: <shell IDs + what they are + how to kill> — or "none"
- Dev servers / ports: <url + port> — or "none"
- Open worktrees / branches: <paths> — or "none"

## Verification — how to confirm things still work
- `<command>` — <expected outcome>
- ...

## Deferred + open questions
- Deferred: <item> — <why pushed to later>
- Open: <question needing the user's input> — <context>

## Pick up here
<1-2 sentences: the single most likely next action for a fresh agent>
```

## Example (filled in)

```
# Session Handoff — dialer liquid-glass panel parity

## Where it started
Bryan asked for the dialer panels to match the liquid-glass reference screenshot. Constraint that emerged: glass chrome only on frames/panels, never on data text or numerics.

## Decisions locked + what shipped
- Glass chrome only on frames/panels, never on data text or numerics (Inter, not mono) — design rule from the reference.
- Power popover portaled to document.body — z-index does not fix the Safari backdrop bug; lives in ~/code/my-app/src/pages/dialer/Dialer.jsx.
- Dialer.jsx: swapped 5 panels + 3 modal cards to .dialer-glass; glass.css: added --glass-blur token.

## Key files for next session
- ~/code/my-app/src/pages/dialer/Dialer.jsx — the panel swaps live here
- ~/code/my-app/src/styles/glass.css — the new token

## Running state
- Vite dev server: shell a1b2c3 on :5175 — kill: `KillShell a1b2c3`
- Backend (PORT=3010): shell d4e5f6 — kill: `KillShell d4e5f6`

## Verification — how to confirm things still work
- `npx vite --port 5175` then open /dialer — panels frosted, numerics crisp — expected: no blur on the Power popover in Safari.

## Deferred + open questions
- Deferred: Safari backdrop check on real device — only verified in Chromium (Playwright MCP is Chromium-only).
- Open: none.

## Pick up here
Verify the Power popover on a real Safari build, then PR off feat/dialer-liquid-glass.
```

## Hard rules

- **Always a durable file plus exactly ONE successor delivery** — mode 1 to `~/.claude/handoffs/<slug>.md`, mode 2 to `<worktree>/.claude/handoff.md`. Off-box Claude delivers one paste block; Codex desktop creates and acknowledges one task; Box sends one slash command through its socket spawn. Never update memory from this skill either way. Under `PIPELINE_BOX=1`, "durable" additionally means *readable by the next run-user*, because `~` is `0710` per run-user and a successor cannot traverse it: mode 2's `<worktree>/.claude/handoff.md` already satisfies this, but every artifact it POINTS AT must sit under the worktree too, and a mode-1 handoff must go to `<worktree-or-checkout>/.claude/plans/<slug>.md` rather than `~/.claude/handoffs/` — on the box, `~/.claude/handoffs/<slug>.md` is a file only the session that wrote it can read.
- **Exactly one delivery.** Claude: never end with two blocks, a block plus a "you could also run…", or a block the user has to edit. Codex: never create two tasks, print a redundant paste block, or claim acknowledgment without waiting for it.
- **Never inline the handoff body into the paste block.** Handoffs contain apostrophes, backticks and `$`, which break shell quoting; a truncated or mangled prompt is worse than a pointer. The block carries the mission plus the absolute path to the file, and instructs the next session to read it FIRST.
- **Never invent state.** If a section has nothing to report, write "none" — do not omit the section. Structure stability is the whole point.
- **Absolute paths always.** The next agent may have a different working directory.
- If a **plan file** drove the session, name it first in "Key files" so the next agent reads it before anything else.
- **No emojis, no hype, no "great job" summaries.** Terse and concrete — paths, commands, shell IDs, decisions. Match the tone of a seasoned engineer handing off at end-of-shift.
- **Background process IDs are critical.** If you started any `run_in_background` shells, their IDs must appear in "Running state" with the kill command — the next agent cannot find them otherwise.

## Anti-patterns — do not do these

- Summarizing the last 3 turns and calling it a handoff.
- Listing files by relative path.
- Skipping the "Running state" section because "nothing is running" — write "none" instead.
- Ending with chat output and no durable file, or with no successor delivery — the tab is about to close.
- Emitting more than one paste block, creating more than one Codex task, or requiring hand-editing before the successor can start.
- Pasting the handoff body inside the `claude "..."` argument instead of pointing at the file.
- Starting the implementation work yourself after the handoff. Handoff means stop.
- Adding a "what went well / what went poorly" retrospective. This isn't a retro.
- Recommending next steps beyond the single "Pick up here" line. The next agent decides; you just hand off.
