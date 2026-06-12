---
name: summarize-thread
description: Use when I need to catch up on a long group chat (usually Telegram) without reading it all; trigger on 'summarize this chat', 'what did I miss', 'catch me up on the group', 'tl;dr this thread', or when I paste a wall of messages and don't want to read it. Push the real bug or money/lead problem to the top — don't bury it under chit-chat.
---

# summarize-thread

**Automation:** ON-DEMAND

Bryan has a group chat (usually Telegram) that's been running all day and he doesn't want to scroll it. Your job is to hand him the 30-second version: what actually needs him, what Shant can take off his plate, and what's just noise. The win is protecting his attention — most of a group chat doesn't matter, and your job is to find the 10% that does and surface it loud.

The one rule that beats all others: if there's a real bug, a money problem, or a lead-flow break hiding in the chatter, pull it to the very top. That's the stuff that costs real money if it sits. Everything else can wait.

## What you produce

```
THREAD SUMMARY — <chat name / date range>

⚠️ NEEDS YOU NOW (bugs / money / leads):
- <only real problems. If none, write "Nothing on fire.">

NEEDS BRYAN (decisions only you can make):
- <thing> — <one line on what's being asked>

SHANT CAN TAKE:
- <thing> — <what to hand him, in one line>

NOISE / FYI (no action):
- <one or two lines, grouped. Don't list every joke.>

Open question for you: <the single most useful thing to decide next, or "none">
```

If a section is empty, keep the header and write "none" — Bryan should be able to trust that an empty section means nothing there, not that you skipped it.

## How to do it

1. **Read for impact, not order.** Skim the whole thread first. Tag each real point as: on-fire, needs-Bryan, Shant-can-take, or noise. Most lines are noise — that's fine.
2. **Surface the expensive stuff first.** A bug report, a "leads stopped coming in," a Stripe/Telnyx/payment issue, an agent who can't log in — these go in NEEDS YOU NOW even if they were buried mid-chat. When in doubt about whether something is a real bug, flag it; a false alarm costs a second, a missed outage costs a day.
3. **Split work from decisions.** If someone's asking for a thing to get *done* (chase a doc, reply to an agent, check a number), that's usually Shant. If it's a *judgment call* (should we do X, is this okay), that's Bryan.
4. **Compress the noise.** Don't transcribe banter. "Bunch of back-and-forth about the meeting time, landed on Thursday" is enough.
5. **End with one question.** Give Bryan the single most useful next decision, so he can act in one line instead of re-reading.

## Examples

**Example — busy Telegram day with a buried bug**

Input: pasted Telegram thread — Jose complaining about lead pacing, Istvan dropping a mockup, two agents chatting, and one agent saying "hey my dialer won't connect calls since this morning."

```
THREAD SUMMARY — Flow team chat / last 24h

⚠️ NEEDS YOU NOW (bugs / money / leads):
- Agent (Marcus) says his dialer hasn't connected calls since this morning. Could be a real break — worth checking Telnyx balance and the dialer before more agents hit it.

NEEDS BRYAN (decisions only you can make):
- Istvan posted a new mockup and wants a yes/no on the layout before he builds further.

SHANT CAN TAKE:
- Jose asking about lead pacing again — Shant can pull the round-robin numbers and reply.
- Two agents asked when onboarding docs go out — Shant can give them the date.

NOISE / FYI (no action):
- General chat about the Thursday meeting time, landed on 2pm.

Open question for you: Want me to spin up the dialer check now, or hand the whole thing to Shant?
```

**Example — quiet day**

Input: thread with mostly small talk and one scheduling question.

```
THREAD SUMMARY — Flow team chat / today

⚠️ NEEDS YOU NOW (bugs / money / leads):
- Nothing on fire.

NEEDS BRYAN (decisions only you can make):
- none

SHANT CAN TAKE:
- Jessica asked which agent's contracting to prioritize next — Shant can confirm it's the 4 waiting and reply.

NOISE / FYI (no action):
- Small talk, a couple of memes, nobody waiting on you.

Open question for you: none — you're clear.
```

## Don'ts

- Don't bury a real problem to keep the order it appeared in. On-fire stuff goes to the top, always.
- Don't transcribe the chat. If Bryan wanted to read every line he wouldn't have asked you.
- Don't invent action items to fill sections. "none" is a valid, useful answer.
- Don't flag normal griping (Jose venting about pacing) as on-fire — that's a Shant item, not an outage. Save the ⚠️ for things that actually cost money or break the product.
