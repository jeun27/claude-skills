---
name: check-integrations
description: Use when I need to confirm the lead-flow plumbing is wired and live; trigger on 'are we connected', 'is lead flow wired', 'check integrations', 'why aren't leads coming in', 'is TikTok/Facebook/Zapier still working', or any time leads feel slow, stopped, or suspicious. This is the moat — run it whenever lead flow is in doubt.
---

# check-integrations

**Automation:** ON-DEMAND

Lead flow is the moat (north star 2) — nobody else has sellable lead flow, and it's the thing agents pay for. The chain is TikTok/Facebook → Zapier → our API → round-robin → the agent. Any one link breaking quietly means agents stop getting leads and don't know why, which loses money and trust fast. This skill walks the whole chain and tells Bryan, link by link, what's up, what's down, and when the last real lead landed.

## What you produce

```
INTEGRATION CHECK — <date/time>

LINK              STATUS   LAST LEAD / DATA      NOTE
TikTok ads        ● up     <when last lead>      <one line>
Facebook ads      ● up     <when last lead>      <one line>
Zapier → API      ● up     <last successful run> <one line>
Our API (intake)  ● up     <last lead received>  <one line>
Round-robin       ● up     <last assignment>     <one line>
NLG SFTP          ● up     <last feed pull>      <one line>

(● up  ◐ degraded  ● DOWN)

Overall: <one plain sentence — is lead flow healthy right now>
Red links: <what's broken, in order of money impact>
Next move: <the single first thing to do>
```

## How to do it

Walk the chain in the direction leads travel, and at each link answer three things: is it up, is data flowing, and when did the last lead/run land. A link can be "up" but stale — no leads in 6 hours during business hours is a red flag even if nothing errored.

1. **TikTok & Facebook (sources).** Are the ad lead forms still connected and pushing? Confirm the last lead each source produced. A long gap during active campaigns usually means a disconnected form or a paused/disapproved ad, not a code bug.
2. **Zapier (the bridge).** Is the Zap on, and is its task history showing recent successful runs vs errors? Zapier silently turning off or hitting a task limit is a classic quiet failure. Confirm where to read Zap run history.
3. **Our API intake.** Did the API actually receive the recent leads Zapier claims it sent? Check Railway (backend host) — is the service up, any error spikes in logs around intake. Confirm the intake endpoint/log location in the repo.
4. **Round-robin.** Are received leads getting assigned out to agents, evenly? A lead that lands but never assigns is invisible to the agent and the worst kind of failure. Confirm the last assignment timestamp.
5. **NLG SFTP.** Is the carrier feed pulling on schedule? Less time-critical than live leads, but stale carrier data corrupts downstream numbers.

For each red or stale link, name the most likely cause in plain words and the first concrete action. Order red links by money impact: a dead intake or round-robin beats a stale NLG pull every time.

## Examples

**Example — leads stopped, find the break**

Input: "why aren't leads coming in this morning?? check integrations"

```
INTEGRATION CHECK — 2026-06-05 09:40

LINK              STATUS   LAST LEAD / DATA      NOTE
TikTok ads        ● up     8 min ago             forms pushing fine
Facebook ads      ● up     22 min ago            fine
Zapier → API      ◐ degraded  3h ago             last 12 tasks ERRORED
Our API (intake)  ● up     3h ago                healthy, just nothing arriving
Round-robin       ● up     3h ago (last assign)  nothing new to assign
NLG SFTP          ● up     overnight             fine

Overall: Sources are producing leads but they're stuck — Zapier stopped delivering ~3h ago.
Red links: Zapier → API (this is the break; sources are fine, API is fine).
Next move: Open the Zap task history, read the error on the failed runs (likely auth/token
or task-limit). Once Zapier flows again the backed-up leads should push through.
```

**Example — all-clear spot check**

Input: "are we connected? want to make sure before I tell agents to expect leads"

```
INTEGRATION CHECK — 2026-06-05 14:10

All six links ● up. Most recent lead 4 min ago via TikTok, assigned by round-robin to
an agent. Zapier last run clean. API healthy on Railway.

Overall: Lead flow is healthy end to end right now.
Red links: none.
Next move: Safe to tell agents leads are flowing.
```

## Don'ts

- Don't call a link "up" just because it didn't error — stale (no leads in hours during business time) is a real failure.
- Don't stop at the first green link. Walk the whole chain; the break is often deeper than where the symptom shows.
- Don't guess endpoints, Zap names, or log paths — confirm them in the repo/Zapier and say "confirm location" where unknown.
- Don't bury the lede. Lead the red-links line with whatever costs money soonest.
