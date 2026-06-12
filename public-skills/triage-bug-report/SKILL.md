---
name: triage-bug-report
description: Use when a bug report or complaint comes in (often a pasted Telegram message, a forwarded agent gripe, or a screenshot) and I need to decide if it is a real bug, a low-priority add-on request, or noise; trigger on 'triage this', 'is this a real bug', 'what's the priority on this', 'an agent says X is broken', or when I paste a screenshot of a broken screen and ask what to do with it.
---

# triage-bug-report

**Automation:** ON-DEMAND

A bug report lands. Before you touch code or fire off a reply, decide what it actually is, how much it matters, and what the holding reply should be. The goal is to protect Bryan's attention: most reports are not P0, and treating them all as fires burns the day. This skill sorts signal from noise fast and gives Bryan something he can act on in under a minute.

## What you produce

A single triage card, nothing more:

```
TRIAGE: <one-line restatement of the report in plain language>

Verdict:   REAL BUG | ADD-ON REQUEST | NOISE
Severity:  P0 | P1 | P2 | —   (only if REAL BUG)
North star: registration | lead-flow | hierarchy | none
Why:       <one sentence — what makes it this verdict and severity>

Backlog line: <one copy-paste line for the backlog, or "skip — noise">

Holding reply:
<2-4 sentences Bryan can send as-is, in his voice>
```

## How to decide the verdict

**REAL BUG** — something that used to work, or is clearly supposed to work, is broken for a real (Stripe-paying) agent. Lean on the truth rules: the app's "492 active" are fake shell accounts, so "a user can't X" only counts as urgent if it's a real paying agent or it blocks new real agents from getting in.

**ADD-ON REQUEST** — it works, but they want it to work differently or want something new. This is a feature ask wearing a complaint's clothes. Most "this is confusing" / "can it also…" reports are this.

**NOISE** — user error, a known issue already in the backlog, a one-off that won't reproduce, or a vague gripe with no reproducible action. Say so plainly; don't manufacture a bug to look responsive.

When you genuinely can't tell from the report, say what single piece of information would settle it (a screenshot, the agent's email, the exact step they took) and put that in the holding reply as a question.

## How to assign severity (REAL BUG only)

Severity is about money and core function, in the order Bryan's north stars are locked:

- **P0 — stop everything.** Money or the product is going down right now. Lead flow not delivering, the dialer dead, registration/onboarding fully blocked for new real agents, or anything touching Telnyx balance or Stripe charges. Telnyx running dry = product stops, so any sign of that is P0 regardless of how it was reported.
- **P1 — degrades a north star, workaround exists.** Registration, lead flow, or hierarchy is partly broken but agents can still limp through. Fix soon, not this second.
- **P2 — annoyance or cosmetic.** Real but small. Wrong label, ugly layout, edge case one agent hit once.

If a "bug" doesn't touch registration, lead flow, hierarchy, or the money/comms infrastructure, it's almost never above P2. Hierarchy (north star 3) outranks polish but sits below registration and lead flow when two things compete.

## The holding reply

This is what Bryan sends back to the agent/Istvan/staff while the real fix waits. Match his voice: direct, plain, no fluff, no exclamation points. Acknowledge, set a real expectation, don't over-promise a timeline he can't keep. For a P0 it's "on it now." For an add-on it's honest: "noted, it's on the list but not next." For noise, it's a gentle close-out, not a defensive argument.

## Examples

**Example — real P0 dressed up casually**

Input: "yo a couple agents in the telegram saying leads stopped coming in this morning??"

```
TRIAGE: Agents report leads stopped delivering this morning.

Verdict:   REAL BUG
Severity:  P0
North star: lead-flow
Why:       Lead flow is the moat and the report names multiple agents — if intake or round-robin is down, real agents are losing money every minute.

Backlog line: P0 lead-flow: intake/delivery stopped ~this AM, multiple agents affected — check Zapier→API→round-robin chain.

Holding reply:
Looking into it now. Can you grab me the time the last lead came in and which agents are affected? I'll have an update within the hour.
```

**Example — add-on wearing a complaint**

Input: screenshot of the downline view + "this is confusing, my agents cant tell who's under who"

```
TRIAGE: Hierarchy/downline view is hard to read for sub-agents.

Verdict:   ADD-ON REQUEST
Severity:  —
North star: hierarchy
Why:       Nothing is broken — it renders and the data is right; this is a clarity/UX improvement to the downline display.

Backlog line: Add-on hierarchy: make downline view clearer (who reports to who) — UX, not a bug.

Holding reply:
Got it, the data's correct but I hear you that the layout makes it hard to read. I've added it to the hierarchy list. It's not next up, but it's logged and I'll come back to it.
```

## What not to do

- Don't inflate severity to look busy. A clear P2 called P2 is more useful than a P2 called P0.
- Don't promise fixes or timelines in the holding reply that Bryan hasn't agreed to.
- Don't write a code fix here — that's `complaint-to-claude-prompt`'s job. If the verdict is a clear REAL BUG worth fixing now, end by suggesting he run that skill next.
