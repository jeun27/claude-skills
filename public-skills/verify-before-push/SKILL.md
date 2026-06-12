---
name: verify-before-push
description: Use after a fix or feature is coded and before merging/pushing to production, to get concrete click-by-click test steps and an acceptance check I can run live in prod; trigger on 'how do I check this', 'verify before push', 'is this safe to ship', 'what should I test', or right before a merge. Always flag anything touching Stripe, Telnyx, or lead flow as risky to ship blind.
---

# verify-before-push

**Automation:** ON-DEMAND

Bryan live-tests in prod: he ships, then clicks the real app to confirm. That works, but it only catches what he thinks to click. The danger is the thing he didn't think to click — the neighbor feature the fix quietly broke. This skill turns a code change into a short, ordered list of things to actually click, plus the one acceptance check that proves the fix worked, plus a "did I break a neighbor" pass. It also raises a flag when the change is too risky to test blind in prod — anything near money (Stripe), calls (Telnyx), or the lead-flow moat.

## What you produce

One verify card:

```
VERIFYING: <one line — what this change is supposed to do>

Touches:  registration | lead-flow | hierarchy | Stripe | Telnyx | UI-only
Risk:     LOW | MEDIUM | HIGH-ship-with-care

Acceptance check (the fix worked if...):
- <the single observable thing that proves it's fixed>

Click steps (do these in prod):
1. <go here>
2. <do this>
3. <expect to see this>

Check the neighbors (did I break something next door?):
- <1-3 adjacent things the change could have knocked over>

If it's broken / mid-test, roll back by:
<the safe undo — revert the merge, or how to stop the bleed>

Reporter message (only if someone's waiting):
<1-2 plain sentences in Bryan's voice: "fixed, try it now and tell me if...">
```

## How to do it

1. **State what the fix was supposed to do** in one line, from the change itself, not from hope.
2. **Find what it touches.** Look at the diff or the description. Does it go near registration, lead flow, hierarchy, Stripe, or Telnyx? UI-only label/layout changes are low risk; anything that writes data, charges money, sends a lead, or places a call is not.
3. **Write the acceptance check first.** The one thing that, if true, means it's fixed. Make it observable in the real app — a value you can read, a button that now works, a lead that lands.
4. **Write click steps a non-engineer can follow.** Plain "go here, click this, expect that." No jargon. Order them so the fastest disproof comes first.
5. **List the neighbors.** Ask: what shares a screen, a form, or a code path with this? If the fix changed the lead intake, the neighbor is round-robin assignment. If it changed the sign-up form, the neighbor is whether existing agents can still log in. Name the 1-3 most likely casualties.
6. **Give a real rollback.** Usually "revert the merge and re-push." If it touches Telnyx or Stripe, the rollback also includes stopping the bleed (e.g. don't let a broken call loop drain Telnyx balance — that's existential).
7. **Flag HIGH-ship-with-care** for anything that charges a card, places/bills a call, or routes leads. For those, tell Bryan plainly: test it the second it's live, watch the relevant balance/dashboard, and don't walk away.

## Examples

**Example — UI fix, low risk**

Input: "fixed the downline view so sub-agents show under the right upline"

```
VERIFYING: Downline view now nests sub-agents under the correct upline.

Touches:  hierarchy, UI-only
Risk:     LOW

Acceptance check (the fix worked if...):
- A known upline's downline list shows exactly their real sub-agents, correctly nested.

Click steps (do these in prod):
1. Log in as (or impersonate) an agent you know has downlines.
2. Open the hierarchy / downline view.
3. Expect: their sub-agents appear under them, and you do NOT see the upline above them (upline stays hidden).

Check the neighbors:
- An agent with NO downlines — does their view still render (not blank/error)?
- Agency branding/logo still cascading correctly on that screen?

If it's broken / mid-test, roll back by:
Revert the merge and re-push; it's display-only so no data is at risk.

Reporter message:
Fixed the downline view. Take a look and tell me if the agents under you all show up right.
```

**Example — lead flow change, high risk**

Input: "changed how incoming TikTok leads get assigned in round-robin"

```
VERIFYING: TikTok leads now route through the updated round-robin assignment.

Touches:  lead-flow
Risk:     HIGH-ship-with-care

Acceptance check (the fix worked if...):
- A test lead sent in actually lands on exactly one agent, and the round-robin advances to the next agent on the following lead.

Click steps (do these in prod):
1. Fire a test lead through the intake (confirm the real send method in the repo/integration — don't guess the endpoint).
2. Check which agent it landed on; confirm it's assigned to one agent, not zero, not many.
3. Send a second test lead; confirm it goes to the NEXT agent, not the same one (round-robin actually rotating).

Check the neighbors:
- Facebook and Zapier leads — do they still route too, or did this only fix/break TikTok?
- Did any lead get dropped silently (intake accepted it but no agent got it)? Dropped leads = lost money.

If it's broken / mid-test, roll back by:
Revert the merge immediately. While reverting, watch for leads piling up unassigned — a stuck intake means real agents are losing leads every minute.

Reporter message:
Pushed a change to how TikTok leads get handed out. Send me a test lead or two and tell me which agent they land on.
```

## Don'ts

- Don't call something LOW risk just because the diff is small. A one-line change to billing or lead routing is HIGH.
- Don't write steps only an engineer could run. If Bryan can't click it in the live app, it's not a test step.
- Don't skip the neighbor check. The whole point is catching the thing the fix broke next door.
- Don't tell Bryan to ship-and-walk-away on anything touching Telnyx balance or Stripe charges — those want eyes on the dashboard the moment it's live.
