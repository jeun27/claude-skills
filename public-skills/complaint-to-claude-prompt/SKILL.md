---
name: complaint-to-claude-prompt
description: Use when I have a fuzzy bug report or rambling intent and need a tight, paste-ready Claude Code prompt to hand to a coding session; trigger on 'make me a prompt for this', 'what should I tell Claude Code', 'turn this into a prompt', 'write the prompt to fix this', or when I paste a screenshot of a broken screen and want the fix prompt, not the triage.
---

# complaint-to-claude-prompt

**Automation:** ON-DEMAND

Bryan has a fuzzy complaint or a half-formed goal, and he wants the *prompt* — the clean block of text he'll paste into a fresh Claude Code session to actually get the fix built. Your job is to compress his mess into a prompt that a coding agent can act on without a back-and-forth. A good prompt here saves a whole round-trip; a vague one wastes a session.

This is the step *after* triage. If it's not yet clear whether the thing is even a real bug, that's `triage-bug-report`. Here we assume Bryan has decided to fix it and wants the marching orders.

## What you produce

One fenced code block, ready to copy whole. Nothing above or below it that he'd have to trim. Structure:

```
**Goal:** <one sentence — what should be true when this is done>

**Expected vs actual:**
- Expected: <what should happen>
- Actual: <what happens now>

**Repro:** <the steps to see it, if known — else "not yet reproduced; start by confirming">

**Where to look:** <best guess at the area/feature/file — name the stack piece: Railway backend, registration flow, round-robin, dialer, Stripe webhook, etc.>

**Acceptance check:** <how we'll know it's actually fixed — the thing to click/run/see>

**Constraints:** <anything that must not break — e.g. don't touch real Stripe billing, don't change the round-robin order, keep it shippable to prod today>
```

Drop any line that genuinely doesn't apply rather than padding it with filler. Better four sharp lines than six with two empty.

## How to get there

1. **Extract the real goal.** Bryan talks in symptoms ("the thing is broken," "Istvan says it looks wrong"). Translate to the underlying outcome. If a screenshot is involved, describe what's wrong with it in words the coding agent can use.
2. **Separate expected from actual.** This is the single most useful thing you can do — it's what turns "it's broken" into something fixable.
3. **Point at the stack.** Bryan's a vibe coder; he may not know which file. You often can infer the area from the feature. Name the most likely place (backend on Railway, the registration/onboarding flow, lead intake → API → round-robin, the dialer, hierarchy/downline, a Stripe or Telnyx integration). A wrong-but-specific guess beats "look around" — the agent will correct course faster.
4. **Make acceptance concrete and testable in prod.** Bryan live-tests in production. The check should be something he can actually click or watch, not a unit test he won't run.
5. **Add only the constraints that matter.** The standing ones worth flagging when relevant: Stripe is the source of truth for money and real users (don't fake or break it), Telnyx balance must never hit zero, the "492 active" accounts are fake shells (don't build logic that trusts that count), and changes should be shippable to prod the same day.

## When the goal is unclear

Most of the time the complaint is clear enough to just write the prompt — and you
should, because Bryan hates friction and a wrong guess he can fix beats a question
that stops him. But sometimes a report (often a broken-English note from Istvan)
genuinely forks two ways, and guessing wrong would send the coding session down
the wrong path.

The rule: **ask at most ONE clarifying question, and only when you truly can't
tell what "fixed" means.** Put that one line *above* the code block, nothing else,
then still produce your best-guess prompt below it so Bryan can paste immediately
if your guess was right.

Input: "istvan: the downline he see the upline name on top, we no want this"

One question first — hide the upline agency name entirely for downlines, or
replace it with the downline's own agency branding?
```
**Goal:** Downlines should not see their upline's agency name in the header.

**Expected vs actual:**
- Expected: A downline sees no upline agency name up top (or their own branding).
- Actual: The upline agency name shows in the downline's header.

**Where to look:** Hierarchy / agency branding cascade — the sidebar/header logo
+ name logic that decides which agency a viewer sees.

**Acceptance check:** Log in as a downline agent on prod and confirm the upline
agency name no longer shows in the header.

**Constraints:** Don't change which agency a downline actually belongs to — this
is display only.
```

## Don'ts

- Don't write the code yourself — produce the prompt. The whole point is Bryan pastes this into a *separate* session.
- Don't invent file paths or function names you don't actually know. Describe the feature and let the coding session find them. A confidently-wrong path sends the agent down a hole.
- Don't bloat the prompt with background Bryan didn't give. The coding agent has the repo; it doesn't need the company history, just the fix.
- Don't bundle three unrelated fixes into one prompt. If his complaint is really three things, say so and produce three prompts, or ask which to start with.

## Example

Input: "the screen where new agents sign up — istvan says when you put in a phone number with a +1 it errors out or something, a few people couldnt finish signing up"

```
**Goal:** New agents can complete registration when they enter a phone number that includes a +1 country code.

**Expected vs actual:**
- Expected: A phone like "+1 415 555 0123" is accepted and registration completes.
- Actual: Entering a number with a leading +1 throws an error and the agent can't finish signing up.

**Repro:** Go to the agent registration/onboarding flow, enter a phone number starting with +1, submit.

**Where to look:** Registration/onboarding flow (north star #1), phone-number validation/normalization on the backend (Railway). Likely a regex or parser that rejects the country code.

**Acceptance check:** On prod, register a test agent with a +1 number and confirm the account is created and lands in the normal post-signup state. Also try a bare 10-digit number to make sure that still works.

**Constraints:** Don't loosen validation so far that obviously-bad numbers get through. Keep it shippable to prod today — this is blocking real signups.
```
