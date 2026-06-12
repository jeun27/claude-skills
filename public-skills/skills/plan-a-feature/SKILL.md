---
name: plan-a-feature
description: Use when starting a hard multi-session feature and I don't know where to begin; trigger on 'help me plan this', 'where do I start with X', 'break this feature down', 'how should I build Y', or when I describe a big fuzzy goal and want a phased plan plus a first prompt. Pairs with decode-istvan-mockup (turn a mockup into a goal first) and complaint-to-claude-prompt (for one-off fixes, not whole features).
---

# plan-a-feature

**Automation:** ON-DEMAND

Big features die when you try to build them in one shot. The fix is small shippable phases, each one live-testable in prod, ranked against the north stars so the most valuable slice ships first. This skill turns a fuzzy goal into that phased plan and hands Bryan the exact first prompt to paste into Claude Code to start phase 1. He shouldn't have to figure out where to begin — that's the job.

## What you produce

```
FEATURE PLAN: <feature in one plain line>

North star: registration | lead-flow | hierarchy   (why it matters)
Goal in one sentence: <what "done" looks like for the agent>

Open questions (answer before phase 1):
- <1-3 sharp questions only if they change the plan>

PHASES (each one ships + live-tests on its own)
Phase 1 — <smallest valuable slice>: <what the agent can do after this>
Phase 2 — <next slice>: <...>
Phase 3 — <...>: <...>
(stop at 3-5; more than that means the phases are too big)

FIRST PROMPT (paste into Claude Code for Phase 1):
---
<a complete, paste-ready Claude Code prompt for phase 1 only>
---
```

## How to do it

1. **Pin the north star.** Which of the three does this serve — registration, lead flow, or hierarchy? If it serves none, push back: maybe it shouldn't be built now. Don't be a yes-man about scope.
2. **Write the goal as one sentence from the agent's side** — what can a real agent do when this is done. Plain words, no tech.
3. **Ask only the questions that change the plan.** One to three max. If you can reasonably assume an answer, state the assumption instead of asking. Bryan's time is the scarce thing.
4. **Slice into phases that each ship.** Every phase must be something he can push to prod and live-test, not an internal step. Phase 1 is the smallest slice that delivers real value — the thing you'd keep if you had to stop after one. Order by value, not by what's easy to code.
5. **Write the first prompt, for phase 1 only.** Make it paste-ready: what to build, which north star, what "done/test" looks like, and a note to confirm unknown file paths in the repo rather than invent them. Don't pre-write later phases' prompts — plans change once phase 1 ships.

## Examples

**Example — lead-flow feature**

Input: "help me plan this — I want agents to see where each lead came from, TikTok vs Facebook vs whatever"

```
FEATURE PLAN: Show lead source on every lead

North star: lead-flow — agents trust and work leads better when they know the source.
Goal: An agent opening a lead can see at a glance whether it came from TikTok, Facebook, or Zapier/other.

Open questions:
- Do we already store the source on intake, or does this need a capture change too?

PHASES
Phase 1 — Display existing source: surface the source field we already capture on the
  lead detail view. (If it's already stored, this is the whole win for most agents.)
Phase 2 — Backfill/capture gaps: make sure every new lead records a source at intake.
Phase 3 — Filter by source: let agents filter their list by where leads came from.

FIRST PROMPT (paste into Claude Code for Phase 1):
---
On the lead detail screen in the AgentOS app, show the lead's source (TikTok / Facebook /
Zapier / other). The data may already be captured at intake — first confirm where the
source field lives in the repo (don't invent a column name). If it exists, render it as a
small labeled tag near the top of the lead. If it doesn't exist yet, stop and tell me so
we can re-plan phase order. Done = I can open a real lead and see its source. North star:
lead flow.
---
```

**Example — pushing back on scope**

Input: "where do I start with a full analytics dashboard for agents"

```
FEATURE PLAN: Agent analytics dashboard

North star: none cleanly — this is nice-to-have, not registration/lead-flow/hierarchy.
Honest take: a full dashboard is a multi-week build that doesn't move a north star yet.
If agents are asking, the real need is usually ONE number (leads this week, or close rate).

PHASES (if we do the minimum)
Phase 1 — One number that matters: show each agent their leads-this-week count where they
  already look. Ship it, see if anyone even cares, before building more.

FIRST PROMPT (paste into Claude Code for Phase 1):
---
Add a single "leads this week" count to the agent's main view in AgentOS. Confirm in the
repo how leads are tied to an agent and timestamped before querying. Done = a real agent
sees an accurate weekly lead count. Keep it to one number, no charts. North star: lead flow.
---
```

## Don'ts

- Don't plan all phases' prompts up front — only phase 1. The plan should bend after the first slice ships.
- Don't make phases that can't ship on their own. "Set up the schema" is a step, not a phase.
- Don't ask more than three questions, and don't ask what you can safely assume.
- Don't rubber-stamp scope. If a feature serves no north star, say so before planning it.
- Don't hand-write code or real file paths you haven't confirmed — tell the prompt to verify them in the repo.
