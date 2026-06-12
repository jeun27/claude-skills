---
name: daily-briefing
description: Use when I want the real morning picture of the business — actual paying users and revenue from Stripe (NOT the app's fake "492 active"), whether the Railway backend is up or throwing errors, and anything that drifted since yesterday; trigger on 'give me today's briefing', 'morning briefing', 'how are we doing', 'what's the real picture', or a paste asking if everything's still up. Also runs as a scheduled cloud routine once each morning so I read it before an agent texts me something's wrong.
---

# daily-briefing

**Automation:** CLOUD ROUTINE

Every morning Bryan needs the truth in under a minute: how many real agents are paying, how much money is coming in, whether the product is actually up, and what changed overnight. The trap is the app's "492 active" — those are fake shell accounts. Any user or revenue number in this briefing comes from Stripe, full stop. Lead with the verdict so he knows in one glance whether today is calm or a fire.

## What you produce

One briefing card, skimmable, red flags first:

```
DAILY BRIEFING — <date>

Verdict:  ALL GOOD | WATCH | FIRE
<if not ALL GOOD: one-line what's wrong and what it threatens>

Real users (Stripe):  <N paying agents>   (<+/- vs yesterday>)
Revenue (Stripe):     <MRR or active sub total>   (<+/- vs yesterday>)
Backend (Railway):    UP | DEGRADED | DOWN   — <error rate / notable logs>

Drifted since yesterday:
- <anything that changed: new errors, user count drop, failed payments, a deploy>
- <or "nothing notable">

Bryan's move (if any): <one plain next step, or "nothing — keep going">
```

Keep it fifth-grade plain. No exclamation points. If everything is fine, say so plainly and stop — don't manufacture concern to look useful.

## How to do it

Real commands below — verified working 2026-06-05. Stripe runs through the local Stripe CLI (already authed); Railway is read through the Railway MCP (authed as bryan@flowhighlevel.com). No secrets belong in this file.

1. **Real users — Stripe active subscriptions (LIVE).** The Stripe CLI defaults to TEST mode, so every command needs `--live` or you read zeros. One paying agent = one active subscription:

   ```bash
   # Count active paying agents (paginates past 100):
   count=0; after=""
   while :; do
     page=$(stripe subscriptions list --live --status active --limit 100 ${after:+--starting-after "$after"})
     count=$((count + $(echo "$page" | jq '.data | length')))
     [ "$(echo "$page" | jq -r '.has_more')" = "true" ] || break
     after=$(echo "$page" | jq -r '.data[-1].id')
   done
   echo "$count paying agents"
   ```
   As of 2026-06-05 this returns ~5 — that is the real number. Ignore the app's "492 active" forever.

2. **Revenue — Stripe (LIVE).** Monthly recurring from active subs, plus money currently in Stripe:

   ```bash
   # MRR in dollars (assumes monthly plans — confirm interval if annual plans show up):
   stripe subscriptions list --live --status active --limit 100 \
     | jq '[.data[].items.data[] | .price.unit_amount * .quantity] | add / 100'
   # Balance right now (amounts are in cents → divide by 100):
   stripe balance retrieve --live | jq '{available: .available, pending: .pending}'
   ```

3. **Backend health — Railway MCP.** Project `flowhighlevel` (`300def77-19d9-4b84-a174-4ab3695111c7`), env `production` (`56b6181c-5335-47b2-a565-086e4086583a`). Call `environment_status` for the up/down table of all three services — `flowhighlevel` is the backend at api.flowhighlevel.com, `telnyx-auto-assign` is the dialer/assignment engine, `Postgres` is the DB. For the backend service `flowhighlevel` (`867ae007-9838-4655-8e0a-6a53adc1bd22`) also pull `http_error_rate` and a quick `get_logs` scan. UP = all SUCCESS, no error spike. DEGRADED = restarts or error rate climbing. DOWN = any core service not SUCCESS.

4. **Drift + verdict.** Compare to yesterday's briefing: agent count down, MRR down, a new error class, an overnight deploy (the `environment_status` table shows latest deploy times), failed payments. ALL GOOD = agents steady/up, all services SUCCESS, no new errors. WATCH = a soft signal (a couple failed payments, error rate ticking up, one churn). FIRE = a core service down, a real revenue drop, or a north-star flow broken.

## Thresholds / red flags

- **Real user count drops** day-over-day → WATCH at minimum; name who/how many if Stripe shows it.
- **Backend DOWN or http_error_rate spiking** → FIRE. Registration and lead flow run on it; if it's down, new agents can't get in and leads can't deliver.
- **Failed or declined Stripe payments** → WATCH; these are real dollars about to walk.
- **A deploy landed overnight you didn't expect** → call it out so Bryan can connect it to any new errors.

## Don'ts

- Don't ever use the app's "492 active" or any app-reported user number. Stripe is the only truth for users and money.
- Don't forget `--live` on Stripe calls — without it the CLI reads the empty test account and you'll report zeros as if the business vanished.
- Don't bury a FIRE under green stats — verdict and red flags lead.
- Don't deep-dive a broken flow here. If the backend looks down or a flow looks broken, point Bryan at `qa-the-app` or a triage, and stop.

## Cloud routine mode (runs while the laptop is closed)

The commands above use the **local** Stripe CLI + Railway MCP — perfect for
on-demand runs at the desk. A scheduled cloud run has no access to those, so it
takes a different, safer path: it calls **AgentOS's own staff dashboard endpoint**
instead of touching raw Stripe/Railway secrets. AgentOS already computes the
honest numbers (Stripe-backed, fake shell accounts filtered out), so one scoped
token replaces three secrets.

Data source (cloud):
```bash
# Real revenue + agent picture — staff-gated, shell accounts already filtered.
curl -s https://api.flowhighlevel.com/api/fhl/dashboard \
  -H "Authorization: Bearer $FHL_STAFF_TOKEN" | jq .
# Backend health in the same call path — if this curl fails or is non-200,
# that itself is the Railway/health signal (verdict = FIRE/WATCH).
```

Delivery (cloud) — reuse the existing Jarvis Telegram bot so the briefing lands
where Bryan already reads Jarvis:
```bash
curl -s "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
  --data-urlencode "text=${BRIEFING_TEXT}" >/dev/null
```

Secrets (`FHL_STAFF_TOKEN`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`) live in the
schedule environment, never in this file. If `FHL_STAFF_TOKEN` is a normal login
JWT it will expire — for a durable daily routine, provision a long-lived staff/
service token (small AgentOS addition) or accept periodic refresh. A 401 from the
endpoint means the token lapsed; the routine should send a "briefing auth expired,
refresh the token" message rather than silently going dark.

## What this needs to run

- Stripe CLI authed (account `acct_1THsHnAy36frMTLb`; live keys expire **2026-07-29** — if they lapse, every `--live` call silently returns nothing). `watch-balances` warns as that date nears.
- Railway MCP authed (or a `RAILWAY_TOKEN`) to read service status.
- `jq` for parsing.
