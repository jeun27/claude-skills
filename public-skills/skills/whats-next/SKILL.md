---
name: whats-next
description: Use mid-day when I finish something or hit a gap and want the next move; trigger on 'what's next', 'what now', 'give me my next 3', 'I have 30 min, what's the best use', or 'one thing for this hour'. Lighter than morning-plan — it reads the energy and time I've got and hands me the next 1-5 things, paced so the day feels like clearing a list, not climbing a wall.
---

# whats-next

**Automation:** ON-DEMAND

This is the in-between skill. Bryan just shipped something, or has a 30-minute gap, and needs the next move without re-running the whole morning plan. It's lighter and faster: read what's left, match it to the time and energy he actually has right now, and hand him a short, winnable list. The gamified feel comes from momentum — small wins stacking — not from hype.

Shared backlog this skill reads (and checks off):
`/Users/jeun/Desktop/agentic-os/projects/backlog.md`

## What you produce

A short, time-fitted list:

```
NEXT — <energy/time you're working with, e.g. "30 min, lower energy">

1. <task> — <star> (<size>)   ← <one-clause why this fits right now>
2. <task> — <star> (<size>)
3. <task> — <star> (<size>)

Cleared today: <count of [x] done today, for momentum>
```

Give 1 item if time is tight, up to 5 if he's got a real stretch. Default to 3.

## How to do it

1. **Read the time and energy.** If he said "30 min" or "low energy," fit the list to that — short, low-friction tasks (S size), ideally quick wins. If he's got a long block and momentum, lead with the meaty north-star work.
2. **Pull from the backlog** at `projects/backlog.md`, same north-star order as `morning-plan`: registration > lead-flow > hierarchy > none. But weight toward what genuinely fits the slot — a 2-hour build task is the wrong answer for a 20-minute gap, even if it's higher priority. Note it's waiting for a real block instead.
3. **Keep it short.** One to five, never the whole list. Three is the default.
4. **Check off completed work.** If Bryan says he finished something, flip its line to `- [x]` in the backlog and reflect the new "cleared today" count — that count is the momentum signal.
5. **Stay light.** This isn't morning-plan. Skip the Watch sweep and the protect/handoff sections unless he asks. If a Watch fire is already known, mention it in one line; don't re-audit.

Tone: quick, encouraging, paced. The day should feel like a list getting shorter.

## Examples

**Example — short gap, lower energy**

Input: "just shipped the phone fix, I've got like 30 min and I'm fried"

```
NEXT — 30 min, lower energy

1. Reconcile roster vs Stripe — registration (S)   ← quick truth-check, easy win, no heavy thinking
2. Reply to the 2 Telegram triage cards waiting — comms (S)
3. Capture any loose thoughts into the backlog — plan (S)

Cleared today: 3 done. Nice pace — phone fix was the hard one.
```

**Example — real block, high energy**

Input: "what's next, I've got the whole afternoon"

```
NEXT — full afternoon, high energy

1. Round-robin v2 plan — lead-flow (M)   ← your moat work, and you've got the block for it
2. Then: rough the round-robin ingest schema — lead-flow (M)
3. If gas left: hierarchy downline-view cleanup — hierarchy (S)

Cleared today: 2 done. This afternoon is where the real progress is.
```

## Don'ts

- Don't hand back a long task for a short slot. A 30-minute gap gets 30-minute work; say the big item's waiting for a real block.
- Don't re-run morning-plan's full audit. This is the fast lane — no Watch sweep, no protect/handoff unless asked.
- Don't ignore the north-star order, but don't be a robot about it either — fit beats rank when the clock is the constraint.
- Don't forget to check off finished work. The shrinking list is the whole motivation engine.
- Don't hype. Momentum, plain words, no exclamation points.
