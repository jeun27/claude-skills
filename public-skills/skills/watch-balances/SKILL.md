---
name: watch-balances
description: Use when I need to know if any account is about to run dry — Telnyx balance above all (zero balance means calls die and the product stops), plus Stripe balance and what all the recurring subscriptions/infra are costing me; trigger on 'check balances', "what's our Telnyx balance", 'are we about to run out', 'subscription costs', 'what am I paying for'. Also runs as a scheduled cloud routine daily so I get a loud early warning before Telnyx runs out, not after.
---

# watch-balances

**Automation:** CLOUD ROUTINE

Telnyx running dry is existential: zero balance means calls stop, the dialer dies, and the product stops working. This skill's number-one job is to warn loud and early before that happens — with a rough "days of runway left" so Bryan can top up before it's a fire, not after. Secondary job: keep an eye on the Stripe balance and total up the recurring costs so he knows what he's paying for.

## What you produce

One balances card, runway warning first:

```
BALANCES — <date>

Verdict:  HEALTHY | TOP UP SOON | URGENT — TOP UP NOW

Telnyx:   $<balance>   — burn ~$<per day>/day — ~<N> days left   <flag>
Stripe:   $<available balance>   (<payouts pending if any>)
Recurring/infra: ~$<total>/mo
  - <service> ... $<amt>/<period>  (next due <date>)
  - <service> ... $<amt>/<period>  (next due <date>)

Bryan's move: <"top up Telnyx today", "nothing — healthy", etc.>
```

Fifth-grade plain. No exclamation points. If Telnyx runway is short, that line is the headline and the verdict says URGENT.

## How to do it

Verified working 2026-06-05. The Telnyx key is NOT in this file — fetch it from Railway at runtime, never commit it.

1. **Telnyx balance — the priority.** The key lives on the Railway service `telnyx-auto-assign` as `TELNYX_API_KEY`. Fetch it via the Railway MCP `list_variables` (project `flowhighlevel` `300def77-19d9-4b84-a174-4ab3695111c7`, env `production` `56b6181c-5335-47b2-a565-086e4086583a`, service `telnyx-auto-assign` `68b95bb0-c339-4803-806a-f3da9d027c10`), put it in `$TELNYX_API_KEY`, then:

   ```bash
   curl -s https://api.telnyx.com/v2/balance \
     -H "Authorization: Bearer $TELNYX_API_KEY" \
     | jq '.data | {balance, available_credit, currency}'
   ```
   As of 2026-06-05 this returns ~$769.50 available. (Locally, `railway variables -s telnyx-auto-assign -e production --kv | grep '^TELNYX_API_KEY='` works too once the project is linked.)

   **Runway/burn (verified working 2026-06-05).** The balance endpoint doesn't report spend, but the Telnyx Usage Reports API does. Sum recent daily cost across the spend products, average it, divide the balance by it. Quirks the hard way: dates must be full ISO 8601 (`...T00:00:00Z`), dimensions/metrics are comma-separated (not `[]`), and voice cost currently lands under `sip-trunking`, not `call-control`.

   ```bash
   # 7-day total Telnyx spend (set S/E to 7-days-ago / today):
   S=2026-05-29T00:00:00Z; E=2026-06-05T23:59:59Z
   for p in call-control messaging sip-trunking recording text-to-speech wireless; do
     curl -s -G https://api.telnyx.com/v2/usage_reports -H "Authorization: Bearer $TELNYX_API_KEY" \
       --data-urlencode "product=$p" --data-urlencode "start_date=$S" --data-urlencode "end_date=$E" \
       --data-urlencode "dimensions=date" --data-urlencode "metrics=cost" \
       | jq -r '.data[]?.cost'
   done | paste -sd+ - | bc       # = 7-day total ; ÷7 = avg daily burn ; balance ÷ burn = runway days
   ```
   As of 2026-06-05: ~$2.07/week (~$0.30/day) at 5 agents → years of runway. **Burn scales with agent count**, so this gets meaningful as agents grow — the headline matters at 50-100 agents, not 5.

2. **Stripe balance (LIVE).** The Stripe CLI defaults to TEST — use `--live`:

   ```bash
   stripe balance retrieve --live | jq '{available: .available, pending: .pending}'
   ```
   Amounts are in cents (÷100 for dollars). This is money in the Stripe account, separate from the paying-agent count in `daily-briefing`.

3. **Stripe key expiry — a silent killer.** The CLI's live keys expire **2026-07-29**. If they lapse, every `--live` command here and in `daily-briefing` quietly returns nothing and the business looks dead when it isn't. Treat <14 days to expiry as a TOP UP SOON-class warning: the move is "rotate the Stripe CLI key," not a money top-up.

4. **Recurring / infra costs.** Total the monthly burn: Railway plan (confirm from the Railway dashboard — dollar cost isn't exposed cleanly via MCP), any Telnyx auto-recharge, Stripe processing fees, NLG, domains, AI tooling. List next-due dates where known and mark anything unverified as an estimate.

5. **Verdict** is driven mostly by Telnyx runway, with Stripe-key-expiry as a second trigger (see thresholds).

## Thresholds / red flags

- **Telnyx ≤ ~7 days runway** → TOP UP SOON. Start warning here so a top-up is calm, not a scramble.
- **Telnyx ≤ ~3 days runway, or balance near zero** → URGENT — TOP UP NOW. This is the existential one: calls die when it hits zero. Headline it.
- **Telnyx burn jumped** vs its recent average → call it out; something is driving call volume (could be good, could be a loop).
- **Stripe balance unexpectedly low or a payout failed** → flag it; that's real money stuck.
- **Stripe CLI live keys within ~14 days of expiry (2026-07-29)** → warn to rotate; expired keys silently break every `--live` reading in this skill and `daily-briefing`.
- **A new recurring charge appeared** → list it so Bryan knows what he's now paying for.

## Don'ts

- Don't soften the Telnyx warning. Early and loud beats polite and late — zero Telnyx = product down.
- Don't invent exact balances, burn rates, or costs. Pull them from the real portals/APIs; label anything you couldn't verify as an estimate and say "confirm on first run".
- Don't fold the Stripe *paying-user count* in here — that's `daily-briefing`. This skill is about balances and burn.

## What this needs to run

- Railway MCP authed (or a `RAILWAY_TOKEN`) to fetch `TELNYX_API_KEY` from the `telnyx-auto-assign` service — the key is never stored in this repo.
- Stripe CLI authed (live keys expire 2026-07-29).
- `curl` + `jq`.
