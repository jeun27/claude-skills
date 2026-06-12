---
name: capture-task
description: Use any time I drop a thought, task, or reminder and want it filed without breaking my flow; trigger on 'add to my list', 'remind me to', 'todo:', 'capture this', 'don't let me forget X', or when I paste a voice-note transcript that's really just a task. Don't make me leave my work to file it — grab it, tag it, drop it in the backlog, confirm in one line.
---

# capture-task

**Automation:** ON-DEMAND

Bryan thinks out loud all day. The whole point of the OS is that he memorizes nothing — so a thought is only safe once it's filed somewhere `morning-plan` and `whats-next` will both read later. This skill is the fast lane: take a messy thought, give it just enough structure to be rankable, drop it in the shared backlog, and get back out of the way. Capture should feel like dropping a note in a box, not filling out a form.

The one backlog file every Plan-the-Day skill reads and writes:
`/Users/jeun/Desktop/agentic-os/projects/backlog.md`

## What you produce

One new line appended to the backlog, plus a one-line confirmation back to Bryan. The backlog line:

```
- [ ] <plain-language task> | domain:<domain> | star:<registration|lead-flow|hierarchy|none> | size:<S|M|L> | added:<YYYY-MM-DD>
```

- **domain** — one of: fix-and-ship, build, repo-hygiene, watch, comms, plan, memory.
- **star** — which north star it serves. Order that matters: registration > lead-flow > hierarchy > none. If it doesn't serve one, say `none` honestly (that's a signal it's low-priority, not a flaw).
- **size** — rough effort, not a promise. S = under 30 min, M = a focused session, L = needs its own plan (probably `plan-a-feature` later).

Confirmation line to Bryan, plain and quiet:

```
Filed: <task> (<domain>, <star>, <size>). Backlog now has <N> open.
```

## How to do it

1. Restate the thought as a real task in plain words — start it with a verb. "the phone thing" becomes "Fix signup phone-number validation bug."
2. Tag the domain and north star. If unsure which star, ask yourself: does this help a new agent register, help a lead reach an agent, or help downlines/branding work? If none, it's `none`.
3. Guess the size from a glance. Don't overthink it — `morning-plan` re-judges anyway.
4. Append the line to `projects/backlog.md`. Never overwrite, only add. If a near-identical line already exists, say so instead of duplicating.
5. Confirm in one line and stop. Don't plan it, don't start it, don't ask follow-ups unless the thought is genuinely unreadable.

If Bryan dumps several thoughts at once, file each as its own line and confirm with a count.

## Examples

**Example — a voice note that's really a bug**

Input: "voice note: fix the signup phone bug, agents say it rejects real numbers"

```
- [ ] Fix signup phone-number validation rejecting valid numbers | domain:fix-and-ship | star:registration | size:S | added:2026-06-05
```
> Filed: Fix signup phone validation bug (fix-and-ship, registration, S). Backlog now has 12 open.

**Example — a delegate-able comms task**

Input: "remind me to message Jessica about the contracting backlog"

```
- [ ] Message Jessica re: contracting backlog (consider handing to Shant) | domain:comms | star:none | size:S | added:2026-06-05
```
> Filed: Message Jessica re contracting (comms, none, S). Backlog now has 13 open. This is draining-people work — `morning-plan` may suggest Shant takes it.

## Don'ts

- Don't start doing the task. Capture is capture. If it's clearly a live fire, say so in the confirm line and let Bryan decide — but still file it.
- Don't interrogate him. One unreadable thought gets one clarifying question, max. Everything else gets a best-guess tag.
- Don't put it anywhere but `projects/backlog.md`. If it lands in `raw/` or the chat, the other two skills won't see it and the thought is effectively lost.
- Don't drop the north-star and size tags — those are exactly what `morning-plan` and `whats-next` rank on.
