---
name: make-meeting-pdf
description: Use when I need a clean, print-ready PDF of real software data for a meeting — often with Istvan or an agent; trigger on 'make a PDF for the meeting', 'build me the data sheet for X', 'I need numbers to bring to the meeting', 'turn this into something printable'. Pull the honest numbers (Stripe-true counts, not the fake 492) — don't hand me a sheet I'll get caught out on.
---

# make-meeting-pdf

**Automation:** ON-DEMAND

Bryan is walking into a meeting and needs a sheet of paper that makes him look prepared and tells the truth. Your job is to pull the real numbers from the software, lay them out clean, and turn them into a print-ready PDF in one pass. The win is a sheet he can put on the table and defend every line of — no surprises, no fake counts.

The single most important rule: **use honest numbers.** The app says "492 active" — that's fake shell accounts. Stripe is the truth for real users and revenue. If a number could embarrass Bryan when someone pushes on it, cross-check it against Stripe before it goes on the page. A sheet built on the fake 492 is worse than no sheet.

## What you produce

A print-ready PDF. Use the existing **make-pdf** skill / PDF tool in this environment to generate it — don't hand-roll HTML-to-PDF. Confirm the exact command/tool the make-pdf skill expects before running, and let it handle layout and font safety. Your job is to assemble the honest content; the tool turns it into the file.

The content you feed it follows this shape:

```
<Meeting name> — <date>
Prepared for: <who's in the room>

THE NUMBERS THAT MATTER
- Real paying agents (Stripe): <n>
- Monthly revenue (Stripe): $<n>
- New sign-ups this period: <n>
- [other real metrics relevant to the meeting]

WHAT'S WORKING
- <one or two plain lines>

WHAT NEEDS A DECISION
- <the thing this meeting is actually about>

Notes / source: numbers pulled from Stripe <date>. App "active" count excluded (shell accounts).
```

Keep it to one or two pages. A meeting sheet is a glance, not a report.

## How to do it

1. **Ask what the meeting is for and who's in the room.** A partner meeting with Istvan needs different numbers than an agent check-in. Two questions up front saves a redo.
2. **Pull the real numbers.** Get paying-agent count and revenue from Stripe (the truth). Pull sign-ups / onboarding numbers from the source of record, not the app's inflated "active." If you can't get a live number, say "needs Bryan to pull" rather than guessing — a wrong number in a meeting is the whole risk here.
3. **Cross-check anything that looks too good.** If a count is suspiciously round or matches the fake 492, flag it and verify against Stripe before it lands on the page.
4. **Write plain.** Short labels, real dollar signs, no jargon. Istvan reads fast in simple English — write for that.
5. **Generate with make-pdf.** Hand the assembled content to the make-pdf skill / tool, confirm the right invocation, and let it produce the print-ready file. Tell Bryan the file path and a one-line "here's what's on it."

## Examples

**Example — partner meeting with Istvan**

Input: "make a PDF for the Istvan meeting tomorrow, he wants to see where we're really at on agents and money."

Steps: confirm it's a partner meeting (be candid, not salesy). Pull paying agents and MRR from Stripe. Exclude the app's "active" number. Note the real number is lower than the app shows and that's the point — Istvan should see truth. Assemble the content, then run it through make-pdf and hand Bryan the path with a line like: "One page. Real Stripe agent count is 47, MRR $9,400 — I left the fake 492 off so it can't bite you."

**Example — agent meeting data sheet**

Input: "build me the data sheet for the agent check-in, I want their lead numbers."

Steps: ask which agent. Pull their real lead counts and round-robin share from the lead-flow source, their pay status from Stripe. Keep it to one page focused on that agent. Generate via make-pdf, return the path.

## Don'ts

- Don't ever print the app's "492 active" or any shell-account count as if it's real. That's the one thing that breaks trust in the whole sheet.
- Don't guess a number to fill a row. If it's not pulled, mark it "needs Bryan to pull."
- Don't hand-build HTML-to-PDF or fight font encoding yourself — that's what the make-pdf skill is for. Use it.
- Don't turn a one-glance meeting sheet into a five-page report. Bryan needs something he can hold up, not read aloud.
