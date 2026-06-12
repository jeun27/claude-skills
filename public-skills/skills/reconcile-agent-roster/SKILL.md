---
name: reconcile-agent-roster
description: Use when I need the honest count of real agents, or to clean up the roster; trigger on 'reconcile the roster', 'how many real agents do we have', 'who's fake', 'is the 492 number real', 'who's actually paying', or before I quote an agent count to Istvan, a meeting, or anyone external.
---

# reconcile-agent-roster

**Automation:** ON-DEMAND

The app says "492 active." That number is a lie — most are fake shell accounts (personal test logins, NPN-only stubs, leftover seed data). The only truth about who's a real user is Stripe: real agents pay. This skill cross-checks the master roster doc, the app, and Stripe to produce one honest active count Bryan can stand behind, plus a clean list of ghosts, duplicates, and real agents the system is missing.

## What you produce

```
ROSTER RECONCILE — <date>

App says active:     <e.g. 492>   (not trustworthy — includes shells)
Master doc lists:    <count>
Stripe paying:       <count>       ← the real number

HONEST ACTIVE COUNT: <count>  (real agents = in system AND paying)

GHOSTS (in app, not real)
- <name/email>: <why — fake shell, NPN-only stub, no Stripe, test acct>

DUPLICATES
- <name>: <which records, which to keep>

MISSING (real/paying, not in system or doc)
- <name>: <where they showed up — Stripe but not app, etc.>

Bottom line: <one plain sentence — what the real number is and why it differs from 492>
Next move: <what to clean, what to add, what to double-check>
```

## How to do it

1. Treat Stripe as truth for who's real. Pull the list of active paying subscriptions — that's the floor of "real agent." Confirm the exact Stripe view/filter; a canceled or past-due sub is not an active agent.
2. Pull the app's agent list and the master roster doc (Jessica owns this). Expect the app to be inflated.
3. Join the three on a stable key — email or NPN, whichever is clean. Confirm which field actually matches across sources before joining; mismatched keys create fake ghosts and fake duplicates.
4. Sort everyone into buckets: real (in system AND paying), ghost (in app but no Stripe and clearly a shell), duplicate (same person twice), missing (paying or on the doc but not live in the system).
5. The honest active count is people who are both in the system and paying. State it plainly and say out loud how far it is from the 492 so the gap is never a surprise.
6. Hand over the clean-up list. Don't delete accounts yourself — flag them for Bryan, since some "shells" might be mid-onboarding real agents.

## Examples

**Example — the headline number**

Input: "how many real agents do we actually have? Istvan keeps quoting 492"

```
ROSTER RECONCILE — 2026-06-05

App says active:     492   (not trustworthy)
Master doc lists:    140
Stripe paying:       83    ← the real number

HONEST ACTIVE COUNT: 81  (paying AND live in the system)

GHOSTS (sample)
- 380+ accounts: seed/shell logins, no Stripe sub ever — these are the bulk of the 492.

MISSING
- 2 paying agents in Stripe have no matching app login — likely email typo on signup.

Bottom line: Real number is ~81, not 492 — the 492 is almost all fake shell accounts.
Next move: Stop quoting 492 anywhere. Chase the 2 paying-but-missing agents first (they're owed access).
```

**Example — duplicate hunt before a meeting**

Input: "reconcile the roster, I've got a numbers meeting tomorrow"

```
ROSTER RECONCILE — 2026-06-05

Stripe paying:       83
HONEST ACTIVE COUNT: 80

DUPLICATES
- Dan K.: two app logins (work + personal email), one Stripe sub → keep the work email.
- Maria S.: listed twice on the master doc, same NPN → one person.

Bottom line: 80 real agents after collapsing 3 duplicate records.
Next move: Walk into the meeting with 80, not 83 — and definitely not 492.
```

## Don'ts

- Don't ever present the app's "492 active" as real. That's the whole reason this skill exists.
- Don't delete accounts — some shells are real agents mid-onboarding. Flag, don't kill.
- Don't trust a join on a messy key. If email/NPN don't line up cleanly, say so rather than report phantom ghosts.
- Don't round up to look better. The honest number, even if it's small, is the point.
