---
name: session-handoff
description: Use when the user says "session handoff", "wrap up session", "hand off", "handoff summary", or wants a structured end-of-session summary before clearing context. Produces a chat-only handoff covering decisions, shipped changes, key files, running state, verification steps, deferrals, and open questions so a fresh agent can continue seamlessly.
---

# Session Handoff

Produce a repeatable end-of-session summary so the user can `/clear` and start a fresh agent without losing continuity. The next agent should be able to pick up by reading this summary alone.

This is a context-handoff artifact, not a status report. The audience is a future instance of you, not a stakeholder.

## When to invoke

User says: "session handoff", "wrap up session", "hand off", "handoff summary", "let's wrap up", "summarize before I clear", or any near-equivalent. Also invoke proactively if the user says they're about to `/clear` without having run it yet.

## How to produce the summary

Review the full conversation, not just the last few turns. Handoffs miss things when they only summarize recent context.

Pull state from these sources (in order):

1. **Plan files** referenced this session (check `~/.claude/plans/` if a plan was mentioned).
2. **TodoWrite state** — any in-progress or pending tasks.
3. **Background processes** you started with `run_in_background` — shell IDs are load-bearing for the next agent.
4. **Files created or modified** this session — you know what you touched; don't grep to re-discover.
5. **Memory files** written or updated (`~/.claude/projects/<project>/memory/`).
6. **Unresolved questions** — things you asked the user that never got a clear answer, or things the user asked that got deflected.

Do NOT audit the filesystem. This is synthesis of what happened in THIS session. No `git log`, no broad Glob sweeps. If you didn't touch it this session, it doesn't belong here.

Produce the output in chat. Do not write a file. Do not update memory. Chat-only.

## Output template — use exactly this structure, every time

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
## Session handoff — dialer liquid-glass panel parity

## What we decided
- Glass chrome only on frames/panels, never on data text or numerics (Inter, not mono).
- Power popover must be portaled to document.body — z-index does not fix the Safari backdrop bug.

## Shipped changes
- src/pages/dialer/Dialer.jsx — swapped 5 panels + 3 modal cards to .dialer-glass.
- src/styles/glass.css — added --glass-blur token.

## Key files
- /Users/jeun/Desktop/flowhighlevel/src/pages/dialer/Dialer.jsx (panel swaps)
- /Users/jeun/Desktop/flowhighlevel/src/styles/glass.css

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

- **Chat output only.** Never write the handoff to a file. Never update memory from this skill.
- **Never invent state.** If a section has nothing to report, write "none" — do not omit the section. Structure stability is the whole point.
- **Absolute paths always.** The next agent may have a different working directory.
- If a **plan file** drove the session, name it first in "Key files" so the next agent reads it before anything else.
- **No emojis, no hype, no "great job" summaries.** Terse and concrete — paths, commands, shell IDs, decisions. Match the tone of a seasoned engineer handing off at end-of-shift.
- **Background process IDs are critical.** If you started any `run_in_background` shells, their IDs must appear in "Running state" with the kill command — the next agent cannot find them otherwise.

## Anti-patterns — do not do these

- Summarizing the last 3 turns and calling it a handoff.
- Listing files by relative path.
- Skipping the "Running state" section because "nothing is running" — write "none" instead.
- Writing the summary to `~/.claude/handoffs/` or any file. This is chat-only by design.
- Adding a "what went well / what went poorly" retrospective. This isn't a retro.
- Recommending next steps beyond the single "Pick up here" line. The next agent decides; you just hand off.
