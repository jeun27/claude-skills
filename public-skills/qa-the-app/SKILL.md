---
name: qa-the-app
description: Use when I want to know if the live app actually works right now — log into flowagentos.com and click through the core actions (dialer, registration, lead-flow screens, key buttons) and tell me what's broken before an agent does; trigger on 'QA the app', 'is the app working', 'click through the app', 'smoke test the app', or after a deploy when I want to confirm nothing broke. Also runs as a scheduled cloud routine twice a day so breakage gets caught before a paying agent texts me.
---

# qa-the-app

**Automation:** CLOUD ROUTINE

This is a smoke test of the things real agents do every day. The point is to catch a broken dialer or a dead registration screen before a paying agent finds it and complains. Walk the live app like a user would, push the main buttons, and report what's broken in plain words. Registration and lead flow are north stars 1 and 2 — if either is broken, that's the headline.

## What you produce

One QA card, broken stuff first:

```
QA THE APP — <date / run #>

Verdict:  ALL GREEN | SOMETHING BROKE | CORE DOWN
<if not ALL GREEN: one-line what's broken and who it hurts>

Checked:
- Login / registration ...... PASS | FAIL — <what happened>
- Lead-flow screens ......... PASS | FAIL — <what happened>
- Dialer (place a call) ..... PASS | FAIL — <what happened>
- Key buttons / nav ......... PASS | FAIL — <what happened>

Broken (loudest first):
- <screen/button> — <what you saw vs expected> — north star: registration | lead-flow | hierarchy | none
- <or "nothing broke">

Bryan's move: <triage it, ignore, or "nothing — all green">
```

Fifth-grade plain. No exclamation points. Screenshot anything broken so Bryan can see it.

## How to do it

0. **Gate on backend health first (cheap, no clicking).** If the backend is down, the app can't work and you can skip the slow click-through — that's an immediate CORE DOWN.
   - Railway MCP `environment_status` on project `flowhighlevel` (`300def77-19d9-4b84-a174-4ab3695111c7`), env `production` (`56b6181c-5335-47b2-a565-086e4086583a`) — all three services should read SUCCESS.
   - API responding: `curl -s -o /dev/null -w "%{http_code}" https://api.flowhighlevel.com/` (confirm a real health path on first run; a 2xx/3xx/404 means it's serving, a hang or 5xx/000 means it's not).
   If either says down, report CORE DOWN and stop — no need to drive the UI.
1. **Drive the live app** at flowagentos.com (the frontend) using the browser tool (Playwright). Confirm the test login credentials / a safe QA account on first run — don't test with a real paying agent's account, and don't place real outbound calls that cost Telnyx money (real balance ~$769 — every test call eats it) unless there's a confirmed safe test number.
2. **Walk the core actions in north-star order:**
   - **Registration / onboarding** — load the sign-up/onboarding flow, confirm each step renders and the buttons advance. This is north star 1; a dead registration screen blocks every new real agent.
   - **Lead-flow screens** — open the lead views (incoming leads, round-robin/assignment). Confirm they load and show data. This is the moat.
   - **Dialer** — open the dialer and confirm it loads and is ready to dial. Placing a real call costs Telnyx money, so only complete a call against a confirmed safe test number; otherwise verify the dialer loads and the call button is live and stop there.
   - **Key buttons / nav** — click the main nav and primary buttons; watch for dead links, error pages, infinite spinners, blank screens.
3. **Watch for breakage:** error pages, blank/white screens, spinners that never resolve, buttons that do nothing, console errors on load, a screen that 500s.
4. **Verdict.** ALL GREEN = every core action works. SOMETHING BROKE = a non-core thing failed. CORE DOWN = registration, lead flow, or the dialer is broken.

## Thresholds / red flags

- **Registration or lead-flow screen broken** → CORE DOWN, loudest line. These are north stars 1 and 2; broken means new agents can't join or the moat is leaking.
- **Dialer won't load** → CORE DOWN. The dialer is the daily tool; dead dialer = product feels dead.
- **A blank/white screen or 500 on any core page** → SOMETHING BROKE minimum; treat as CORE DOWN if it's on a north-star flow.

## Don'ts

- Don't test with a real paying agent's account, and don't burn Telnyx money placing real calls — use a confirmed safe test account/number.
- Don't report "looks fine" without actually clicking — render each screen and push the buttons.
- Don't fix code here. Confirm what's broken, screenshot it, and hand it to a triage / fix skill.
