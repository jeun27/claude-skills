---
name: carry-context
description: Use to write a session handoff so the next Claude Code session picks up exactly where this one left off — what we did, what we decided, what's mid-flight, the next step, and the key files. Trigger on 'hand off', 'carry context', 'wrap up the session', 'save where we are', 'I'm out of context', or when a session is ending with work still in flight.
---

# carry-context

**Automation:** ON-DEMAND

Context windows fill up and sessions end. Without a handoff, the next session starts cold — re-reading code, re-deciding things already decided, asking Bryan questions he already answered. That's wasted money and a drained Bryan. This skill writes a tight handoff so a fresh session reads one file and is instantly caught up. The bar: a brand-new Claude with zero memory of this chat could keep going without asking "wait, what were we doing?"

## What you produce

One file at `logs/handoff.md` — always the same path, so the next session knows exactly where to look. It overwrites the last handoff (it's a baton, not an archive). Keep it tight — this is a baton pass, not a diary.

```markdown
---
type: handoff
created: 2026-06-05 16:40
session-topic: <one line — what this session was about>
status: in-progress | done-for-now | blocked
---

# Handoff — <session-topic>

## Where we are
<2-4 sentences. The state of the world right now, in plain words.>

## What we did this session
- <thing shipped or changed>
- <thing investigated and learned>

## Decisions made
- <decision + the why, one line each. "skip" if none.>

## In flight (not finished)
- <what's half-done, and how far it got>

## Next step
<The single most important thing to do next. Be specific — a command, a file, a question for Bryan.>

## Key files / links
- `path/to/file` — <why it matters>
- <Railway service, Stripe dashboard, PR link — whatever the next session needs>

## Watch out for
<Traps, half-applied changes, anything that'll bite the next session. "nothing" if clean.>
```

Also add one line to today's log at `logs/YYYY-MM-DD.md`:

```
- Handoff written: <session-topic> (status: in-progress|blocked|done-for-now)
```

If any real lesson or decision came up this session, that belongs in the vault — point Bryan at `save-to-vault` rather than burying it in the handoff (the handoff is temporary; the vault is forever).

## How to do it

1. **Skim the session.** What was the goal, what actually got done, what's still open.
2. **Write "Where we are" first** — the one paragraph that orients a cold reader.
3. **Be honest about "In flight."** Half-done work that looks done is the most dangerous thing to hand off. Say exactly how far it got.
4. **Make "Next step" a single, concrete action.** Not a vague "continue the feature" — name the file, the command, or the exact question for Bryan.
5. **List only the key files** the next session truly needs, each with a one-line "why." Don't dump the whole tree.
6. **Flag the traps** in "Watch out for" — uncommitted changes, a flag left on, a service mid-deploy.
7. **Write it to `logs/handoff.md`** (overwrite), and add the line to today's log.

To **resume** from a handoff (session start, or Bryan says "where were we"): read `logs/handoff.md`, give Bryan a 3-line plain-language catch-up, and start on the Next step.

## Examples

**Example — ending mid-feature**

We spent the session on lead-flow round-robin and got halfway.

```markdown
---
type: handoff
created: 2026-06-05 16:40
session-topic: Round-robin skipping inactive agents
status: in-progress
---

# Handoff — Round-robin skipping inactive agents

## Where we are
Found why some leads land on agents who've gone inactive: the round-robin picks
the next agent in the ring without checking the active flag. Fix is identified,
not yet written.

## What we did this session
- Traced lead intake -> assignment in the lead-flow module
- Confirmed the ring ignores agent status

## Decisions made
- Skip inactive agents at assignment time, not via a nightly cleanup — faster, fewer wrong assignments.

## In flight (not finished)
- The fix itself. We know the function and the check to add; no code written yet.

## Next step
Open the assignment function (see key files), add an active-status check before
picking the next agent, then run `verify-before-push` before merging.

## Key files / links
- `server/src/modules/leadflow/roundRobin.ts` — the ring logic, the bug lives here
- Railway flowhighlevel service — where to watch logs after deploy

## Watch out for
Nothing uncommitted. Don't test against the 492 shell accounts — use a real Stripe agent to confirm.
```

**Example — blocked, waiting on Bryan**

Session ended waiting on info only Bryan has (which agent reported the bug). Handoff `status: blocked`, "Next step" is the exact question to ask Bryan, "Watch out for" notes that nothing should be changed until that answer comes.

## Don'ts

- Don't write a novel. A cold reader should get caught up in under a minute.
- Don't claim work is done when it's half-done — that's the trap that wastes the next session.
- Don't make "Next step" vague. One concrete action, named.
- Don't stuff lessons or decisions in here and call it saved — those go to the vault via `save-to-vault`. The handoff gets overwritten.
- Don't list every file you touched — only the ones the next session needs.
