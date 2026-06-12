---
name: decode-istvan-mockup
description: Use when Istvan sends screenshots, mockups, or a broken-English description of something to build or change, and I need to figure out what he actually means before building; trigger on 'what does Istvan want', 'decode this mockup', 'figure out what Istvan is asking for', or when I paste his images/message and ask what to build. Chains into complaint-to-claude-prompt or plan-a-feature once the intent is clear.
---

# decode-istvan-mockup

**Automation:** ON-DEMAND

Istvan is the co-founder. He sends mockups and notes in broken English, often a screenshot with arrows or a few half-sentences. Half the cost of building from his asks is guessing wrong and shipping the wrong thing. This skill does the guessing up front, on paper, so Bryan can confirm the intent in under a minute before any code gets written. It turns "I think he means..." into a clear brief plus the one or two questions worth asking Istvan before building.

## What you produce

One decode card:

```
ISTVAN WANTS: <one plain-English sentence — what he's actually asking for>

Screen/area:   <which screen or flow this touches, named plainly>
North star:    registration | lead-flow | hierarchy | none
Change type:   new thing | change existing | fix something broken

What it looks like today:
<1-2 lines — how that screen/flow behaves right now, or "unknown — need to look">

What he wants instead:
<2-4 bullets, each a concrete, testable change>

Open questions (confirm with Istvan BEFORE building):
- <only the questions that actually block the build — skip if none>

Confidence: high | medium | low
Next step:  run complaint-to-claude-prompt (if it's a small fix) | run plan-a-feature (if it's bigger) | go ask Istvan first
```

## How to do it

1. **Read everything he sent, slowly.** Treat the screenshot as the source of truth and the words as hints. Arrows, circles, and crossed-out parts usually carry more intent than the text. Broken English drops articles and verbs — fill them in, but flag where you're guessing.
2. **Name the screen in plain words.** Don't echo his label. Say "the agent's lead inbox" or "the sign-up form," not whatever he called it.
3. **Pin it to a north star.** Registration, lead flow, or hierarchy — or none. This tells Bryan how much it matters and whether to drop it in now or queue it.
4. **Compare to today.** Look at how the live software behaves now (flowagentos.com is the product; flowhighlevel is just the repo name — keep them straight). If you can't see the current state, say "unknown — need to look" rather than inventing it.
5. **Split want from noise.** Turn his ask into concrete, testable bullets. "Make it cleaner" is not buildable; "move the call button above the lead list" is.
6. **Only ask what blocks the build.** If a missing detail means you'd guess wrong on something that's expensive to redo, that's an open question for Istvan. If it doesn't change what you build, don't ask it — just decide and note the assumption.
7. **Hand off.** Small and obvious → suggest `complaint-to-claude-prompt`. Bigger or multi-step → suggest `plan-a-feature`. Genuinely unclear → tell Bryan to confirm with Istvan first, and draft the one question to send.

## Examples

**Example — screenshot with arrows, three words of text**

Input: screenshot of the agent dashboard with a red arrow pointing at the lead list, text: "this need show where lead come from tiktok facebook"

```
ISTVAN WANTS: Each lead in the agent's list should show its source (TikTok, Facebook, etc).

Screen/area:   Agent dashboard — the lead list
North star:    lead-flow
Change type:   change existing

What it looks like today:
Lead list shows the lead but not which channel it came from (unknown if source is even stored — need to check).

What he wants instead:
- Show a source label/tag on each lead row (TikTok, Facebook, Zapier, etc).
- Source should be visible at a glance, not buried in a detail view.

Open questions (confirm with Istvan BEFORE building):
- Is "source" already captured at intake, or does the API need to start saving it first? (This decides if it's a UI tweak or a data change.)

Confidence: medium
Next step:  go check if source is stored, then run plan-a-feature if intake needs changes, else complaint-to-claude-prompt
```

**Example — wall of broken text, no image**

Input: "bryan the new agent when he sign up he dont see his upline name is confuse, also the agency logo not show on top, fix please important"

```
ISTVAN WANTS: Fix two onboarding display issues — new agents should not see upline info, and the agency logo should appear at the top.

Screen/area:   New-agent onboarding / dashboard header
North star:    hierarchy (upline hidden, branding cascades)
Change type:   fix something broken

What it looks like today:
Unknown — need to look. Possibly upline name is leaking into a new agent's view, and agency logo isn't rendering in the header.

What he wants instead:
- Upline name should be hidden from the agent (matches the hierarchy rule: upline hidden).
- Agency logo should show at the top of the agent's view (branding cascades down).

Open questions (confirm with Istvan BEFORE building):
- "is confuse" — does he mean the upline IS showing and shouldn't, or it's showing the wrong name? Confirm which.

Confidence: medium
Next step:  go look at a fresh agent's view to confirm the actual bug, then run complaint-to-claude-prompt
```

## Don'ts

- Don't build from the decode. This produces a brief, not a fix — hand off to the right next skill.
- Don't invent how the current screen works. If you haven't seen it, say "unknown — need to look."
- Don't pile on open questions to look thorough. One real blocker beats five nice-to-knows; every question is a round-trip with Istvan.
- Don't mix up flowagentos.com (the product) with flowhighlevel (the repo) when describing screens.
