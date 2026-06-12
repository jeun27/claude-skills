---
name: guard-lead-flow
description: Use to protect the lead-flow moat from its two nightmares — leads going out FREE or to the wrong place (a billing/routing leak), and intake going DOWN (no leads coming in at all); trigger on 'guard the lead flow', 'are leads still flowing', 'check lead intake', 'are we giving leads away', or any sign the TikTok/Facebook/Zapier → API → round-robin chain is misbehaving. On detection it auto-brakes (pauses the flow) and alerts, then reports what it did and why. Also runs as a continuous scheduled cloud routine because the moat leaking quietly is worse than it stopping loudly.
---

# guard-lead-flow

**Automation:** CLOUD ROUTINE

Lead flow is the moat — nobody else has sellable lead flow, so a quiet failure here is the most expensive thing that can go wrong. Two nightmares: leads going out FREE or to the wrong agent (a money/routing leak nobody notices for days), and intake going DOWN (no leads arriving, so agents sit idle and churn). On either, the safe move is to brake first — pause the flow so the leak or the silent gap stops growing — then alert Bryan with what happened. Stopping a healthy flow for a few minutes is cheaper than bleeding the moat.

## What you produce

One guard card, action taken first:

```
GUARD LEAD FLOW — <date / run #>

Verdict:  FLOWING OK | BRAKED — LEAK | BRAKED — INTAKE DOWN

Action taken: <"paused round-robin at HH:MM" | "no action — flowing">

Intake (leads in):   <count last hour/day>   (<+/- vs normal>)
  Sources: TikTok <ok/quiet> · Facebook <ok/quiet> · Zapier <ok/quiet>
Delivery (leads out): <count>   billing attached: YES | NO | MIXED
Round-robin:         healthy | stalled | misrouting

What I saw:
- <the signal that triggered the brake, or "everything normal">

Bryan's move: <"confirm the fix, then un-brake", or "nothing — flowing">
```

Fifth-grade plain. No exclamation points. If a brake fired, that's the headline and the verdict says BRAKED.

## How to do it

Verified against the live DB 2026-06-06. Lead-flow data is in Postgres (150 tables). **Round-robin assignment is recorded on the `Lead` row itself (`agentId`)** — the old `LeadPlacement` table and `Lead.soldAt`/`placedWithAgentId` are dead, don't use them.

**Connect (secrets fetched at runtime, never stored here).** The real password is on the `flowhighlevel` service's `DATABASE_URL`; the public host is on the `Postgres` service's `DATABASE_PUBLIC_URL` (the Postgres service's own password is stale — see [[project_flowhighlevel_railway_postgres_pw]]). Assemble creds+db from the first, host:port from the second:

```bash
DBURL=$(railway variables -s flowhighlevel -e production --kv | sed -n 's/^DATABASE_URL=//p')
PUBURL=$(railway variables -s Postgres -e production --kv | sed -n 's/^DATABASE_PUBLIC_URL=//p')
creds=$(printf '%s' "$DBURL"  | sed -E 's|^[a-z]+://([^@]+)@.*|\1|')      # user:pass
db=$(printf '%s'    "$DBURL"  | sed -E 's|.*@[^/]+/([^/?]+).*|\1|')
hostport=$(printf '%s' "$PUBURL" | sed -E 's|^[a-z]+://[^@]+@([^/]+)/.*|\1|')
CONN="postgresql://${creds}@${hostport}/${db}?sslmode=require"           # never echo $CONN
```
(Needs the Railway CLI logged in, or fetch the two vars via the Railway MCP `list_variables`. Tables are CamelCase — quote them in SQL.)

1. **Intake (leads in).** Live ad sources are `TIKTOK` and `FACEBOOK` (plus `GIVEAWAY`/`REFERRAL`/`ONBOARDING_SELF`). Exclude `IMPORT_LEGACY`/`BUCKET_IMPORT`/`MANUAL` — those are bulk/back-office, not live intake.

   ```sql
   select source, count(*), max("receivedAt") newest from "Lead"
   where "demoSessionId" is null
     and source in ('TIKTOK','FACEBOOK','GIVEAWAY','REFERRAL','ONBOARDING_SELF')
     and "receivedAt" > now() - interval '48 hours'
   group by source order by 2 desc;
   ```
   Intake DOWN = no live-source lead for an unusually long stretch. Volume is low (single digits/day), so judge against recent days, not a fixed floor. One source silent while another flows = that integration broke → point at `check-integrations`.

2. **Billing leak (money out, no money in).** The per-lead charge is a `LeadPurchase` row (`leadId`, `chargeStatus`, `totalAmount`, `stripePaymentIntentId`). The reliable leak signals live inside that table:

   ```sql
   select "chargeStatus", count(*), round(sum("totalAmount")::numeric,2) dollars
   from "LeadPurchase" where "createdAt" > now() - interval '14 days'
   group by 1 order by 3 desc nulls last;
   ```
   `FAILED` in the window = leads delivered, nothing collected. `PENDING` piling up and aging past a few days = charges that never clear. **Do NOT** trigger on "assigned lead with no `LeadPurchase` row" — live round-robin leads currently don't get a matching purchase row at all, so that test fires on 100% of leads and is meaningless until the live-lead→charge link is confirmed.

3. **Routing.** Confirm round-robin spreads across agents (via `Lead.agentId`), not stuck on one:

   ```sql
   select "agentId", count(*) from "Lead"
   where "demoSessionId" is null and source in ('TIKTOK','FACEBOOK')
     and "receivedAt" > now() - interval '30 days'
   group by 1 order by 2 desc;
   ```
   Healthy = several agents getting leads (recently ~47/31/13/7 across 4). Everything on one `agentId` = stuck/misrouting.

4. **On detection → brake, then alert.** Pause first, report second — but the actual stop mechanism (pause round-robin / disable ingest / feature flag) is still unconfirmed, so do NOT guess a destructive command. If a brake is warranted and you can't verify the mechanism, alert loudly that a manual brake is needed rather than improvise.
5. **Verdict.** FLOWING OK = live intake present, no spike in FAILED/stuck charges, routing spread across agents. BRAKED — LEAK = a real charge-failure spike (flow paused if the mechanism is confirmed, else loud alert). BRAKED — INTAKE DOWN = live intake silent too long.

## Thresholds / red flags

- **`FAILED` `LeadPurchase` rows climbing in the window** → leak; money you delivered leads for and didn't collect. (First look: 41 historical FAILED totaling ~$6,200 — worth a one-time review.)
- **`PENDING` purchases aging past ~3 days / never reaching `CHARGED`** → the charge pipeline may be stalling; surface it. (First look: 762 PENDING, all older than 3 days, vs only 3 ever CHARGED.)
- **Live intake (TikTok+Facebook) silent for an unusually long window** → intake down; a north-star revenue source went quiet.
- **One live source silent while the other flows** → that integration broke; flag it, point at `check-integrations`.
- **Leads all landing on one `agentId`** → round-robin stuck/misrouting.

## Don'ts

- Don't guess or hallucinate the actual stop/pause command — confirm it on first run; an unverified brake alert beats a wrong destructive action.
- Don't wait for certainty on a suspected leak. Free leads compounding silently is the worst case — brake first, investigate second.
- Don't un-brake on your own. Report what you braked and why; Bryan confirms the fix before the flow turns back on.

## What this needs to run

- Railway MCP authed (or a `RAILWAY_TOKEN`) for service logs/metrics on `flowhighlevel` and `telnyx-auto-assign`.
- Postgres access via the `flowhighlevel` service's `DATABASE_URL` (public proxy host) — fetch at runtime, never store it here.
- The brake/stop mechanism confirmed on first run before any auto-pause is wired.
