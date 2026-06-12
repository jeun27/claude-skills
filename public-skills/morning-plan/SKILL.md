---
name: morning-plan
description: Run each morning to set the day; also trigger on 'plan my day', 'what should I do today', 'give me my top 3', or 'give me 3 others' / 're-deal'. Reads the backlog and any Watch red flags, then hands me three things — ranked to my north stars, paced so the day feels winnable, with a reason each one earned its spot. Not a 15-item wall.
---

# morning-plan

**Automation:** LOCAL ROUTINE

Bryan starts the day once. This is the skill that decides where his attention goes — so it has to be ruthless about the north-star order and honest about what's actually urgent. Three things, not fifteen. The OS exists to protect his deep-work hours and offload the draining stuff, so a good morning plan defends one real block of building time and routes people-drama to Shant where it can. Top 3 beats top 15 because three feels winnable and fifteen feels like drowning.

Shared backlog this skill reads (and lightly updates):
`/Users/jeun/Desktop/agentic-os/projects/backlog.md`

## What you produce

```
MORNING PLAN — <YYYY-MM-DD>

Watch check: <"all clear" OR the red flags — Telnyx/Stripe/lead-flow first>
Brain: <one line — yesterday's sessions distilled into notes, or "caught up, nothing new">

Today's 3:
1. <task> — <domain/star> (<size>)
   Why it's #1: <one sentence tying it to a north star or a fire>
2. <task> — <domain/star> (<size>)
   Why: <one sentence>
3. <task> — <domain/star> (<size>)
   Why: <one sentence>

Protect: <the one block of deep-build time to guard today>
Hand off: <anything Shant should take, or "nothing today">
On deck (not today): <2-3 backlog items that just missed, so they're not forgotten>
```

## How to do it

1. **Check Watch first.** Look for any red flags from the Watch skills (Telnyx balance low, Stripe anomaly, lead flow stalled). A Watch fire jumps the queue — Telnyx hitting zero stops the product, so it outranks everything. If all clear, say so in one line and move on.
2. **Read the backlog.** Pull open `- [ ]` lines from `projects/backlog.md`. Rank by north star in locked order: registration (1) > lead-flow (2) > hierarchy (3) > none. Within a tier, prefer smaller wins early to build momentum, but don't bury a genuinely important L behind busywork.
3. **Pick three.** One should ideally be real building toward a north star — that's the hour that makes Bryan a better operator. Don't fill all three with small fixes; don't stack three L's either. Aim for a winnable mix: one meaty, one-two quick wins.
4. **Say why for each.** One plain sentence. The "why" is what makes him trust the ranking instead of second-guessing it.
5. **Protect a block and offload.** Name the deep-work block to guard. Route draining people-tasks (Jose, Jessica) to Shant when they don't need Bryan personally.
6. **Re-deal on request.** If he says "give me 3 others," pull the next three down the ranking and keep the same format. Don't re-explain the whole system.
7. **Catch up the brain (daily distill).** This is now the brain's ONLY distill path — the old 6:30am `launchd` cron was retired 2026-06-07 (macOS 26 TCC blocks launchd from `~/Desktop`; see [[feedback_launchd_tcc_desktop_block]]). Run the `save-to-vault` skill in **distill mode** — it mines the archived sessions in `/Users/jeun/Desktop/agentic-os/raw/sessions/` into notes and files them, then moves processed transcripts aside.
   - **DELEGATE — never read transcripts in the main context.** They are multi-MB JSONL; one file can blow the context window. Spawn the work as a subagent (or a small paced workflow for a big backlog), e.g. `claude -p "distill my sessions"` headless, or an Agent/Workflow that skims via grep + bounded reads and writes notes. The main morning-plan loop only kicks it off and reports the result.
   - **Skip today's still-open sessions** (anything timestamped within the last hour, especially the current one) — mining an incomplete transcript double-processes it.
   - **Commit + push the vault when done.** The retired launchd cron used to `git -C /Users/jeun/Desktop/agentic-os add -A && commit && push origin main` after every distill; nothing does that automatically now, so the distill step must — else the brain backs up to `bryan-flowhighlevel/flowhighlevel-brain` but silently falls behind. (`.gitignore` already excludes `.env*`, keys, and `raw/*` transcripts; never force-add those.)
   This is the daily cadence that keeps the second brain learning. Do it quietly and report on the `Brain:` line in one line (e.g. "distilled 4 sessions → 1 note" or "caught up, nothing new"). The plan is the main event — keep this to a single line, and if nothing cleared the picky bar, "nothing new" is the right answer.

Keep the tone calm and motivating — momentum, not pressure. No exclamation points, no guilt.

## Examples

**Example — normal morning, all clear**

```
MORNING PLAN — 2026-06-05

Watch check: all clear — Telnyx and Stripe healthy, leads delivered overnight.

Today's 3:
1. Fix signup phone validation bug — fix-and-ship/registration (S)
   Why it's #1: It's blocking real agents from registering, and registration is north star #1. Small fix, big unblock.
2. Draft lead-flow round-robin v2 plan — build/lead-flow (M)
   Why: Lead flow is the moat. This is your deep-build block — the hour that compounds.
3. Reconcile agent roster vs Stripe — build/registration (S)
   Why: Quick truth-check; Stripe is the real count, and you'll want it clean before the roster work.

Protect: 10am-noon for the round-robin plan. No Telegram during it.
Hand off: Jessica's contracting backlog → Shant. He can run it without you.
On deck (not today): Hierarchy downline-view clarity; Telnyx auto-topup note.
```

**Example — a Watch fire reorders everything**

```
MORNING PLAN — 2026-06-05

Watch check: RED — Telnyx balance under 2 days at current call volume. If it hits zero the dialer stops.

Today's 3:
1. Top up Telnyx now — watch/lead-flow (S)
   Why it's #1: Zero balance = product stops. Nothing else matters until this is safe.
2. Fix signup phone validation bug — fix-and-ship/registration (S)
   Why: Back to north star #1 once the fire's out — real agents blocked from registering.
3. Round-robin v2 plan — build/lead-flow (M)
   Why: Your build block, if the morning holds.

Protect: afternoon for the round-robin plan, assuming Telnyx is settled by then.
Hand off: nothing today — keep your hands on the Telnyx fix.
On deck (not today): Roster reconcile; hierarchy view.
```

## Don'ts

- Don't hand back more than three for the main plan. The "on deck" list catches the rest without overwhelming.
- Don't bury a Watch fire below backlog tasks. Telnyx/Stripe/lead-flow red flags lead, always.
- Don't ignore the north-star order to chase whatever's freshest in the backlog. Recency isn't priority.
- Don't pile draining people-work on Bryan when Shant can carry it. Offloading is the point.
- Don't hype. Calm and paced beats loud. No exclamation points.
