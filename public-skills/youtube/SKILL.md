---
name: youtube
description: >-
  Break down a pasted YouTube (or any video/podcast) transcript into a plain
  5th-grade-level explanation, then decide whether its ideas belong in Bryan's
  personal agentic-os "second brain" or in the FlowHighLevel insurance-CRM
  software — citing evidence (timestamps or short quotes) for each call — and
  auto-save the result as a note in the agentic-os wiki. Use this WHENEVER the
  user pastes a transcript or video captions, or says things like "break down
  this video", "explain this YouTube video", "ELI5 this transcript", "summarize
  this podcast", "what's the takeaway from this video", "is this useful for my
  brain or for FlowHighLevel", or drops a wall of timestamped caption text —
  even if they don't name the skill. Default to using it for any pasted
  transcript-shaped text.
---

# YouTube Transcript Digest

Bryan watches a lot of videos — mostly about agentic AI, second-brain systems,
and how to operate better with Claude. He wants two things from each one:

1. **Understand it fast, in plain English** (fifth-grade reading level — he's a
   sharp vibe coder, not a software engineer, and summaries should read that way).
2. **Know what to DO with it** — does this idea improve how *he works with AI*
   (his personal **agentic-os / second brain**), or does it improve the
   **FlowHighLevel** product he sells to insurance agents? With evidence, so he
   trusts the call and isn't just told "trust me."

Most videos he sends will be about the agentic-os / second brain. But don't
assume — let the transcript decide and back it with quotes.

## The two buckets (this is the heart of the skill)

Route every idea by asking one question: **whose behavior does this change?**

**BRAIN (agentic-os)** — changes how *Bryan personally* works with AI.
His agentic-os is his personal Claude-as-operating-system: skills, routines,
the second-brain wiki, capture/distill loops, prompting, agent orchestration,
context management, personal productivity and knowledge workflows. Route here
when the idea is about: AI agents/workflows, prompting techniques, note-taking
or knowledge management, memory systems, automation of his own work, how to use
Claude / Claude Code better, context engineering, MCP, learning faster, personal
operating systems. Test: *"Would Bryan apply this to his own setup, not ship it
to a customer?"* → BRAIN.

**FLOWHIGHLEVEL (the software)** — changes the insurance-agent SaaS product he
sells. FlowHighLevel (codename AgentOS/HNOs) is the platform frontline insurance
agents use: the dialer, sellable lead flow, CRM, telephony (Telnyx), Stripe
billing, agent registration/onboarding, hierarchy/downlines. Route here when the
idea is about: a product feature, the dialer or lead flow, customer-facing UX,
B2B SaaS growth/pricing/retention, sales, onboarding *insurance agents*, CRM
mechanics. Test: *"Would this change the product Bryan ships to paying agents?"*
→ FLOWHIGHLEVEL.

**Overlap is real — flag it, don't dodge it.** Some ideas (e.g. "use AI agents
to triage support tickets") could improve both his personal ops AND the product.
When that happens, make a clear **primary** call for the video overall, but tag
the specific idea as **Both** and say briefly how it lands in each place.

If a video is pure entertainment / off-topic with nothing actionable for either,
say so plainly — don't manufacture a routing decision.

## Workflow

### 1. Get oriented
- Read the whole transcript before writing anything. Find the real thesis, not
  just the intro hook.
- Capture the **source**: if the user included a title, URL, or channel, use it.
  If not, infer a short descriptive title from the content and note
  "source: pasted transcript (title inferred)". Don't block on this — Bryan
  prefers act-and-report over a round of questions.
- Note whether the transcript has **timestamps** (e.g. `0:00`, `12:34`,
  `[00:04:11]`). If it does, you'll cite them. If it doesn't, cite short
  verbatim quotes (≤15 words) instead. Either way, every routing claim needs
  evidence tied to the transcript — no evidence-free assertions.

### 2. Write the digest (output to chat first)
Use this exact structure:

```
# 📺 [Video title]
*Source: [URL / channel / "pasted transcript"] · ~[N] min*

## The 30-second version (plain English)
[2–4 sentences. Fifth-grade reading level. What is this video actually about and
why would Bryan care? No jargon — if a technical term is unavoidable, explain it
in the same breath.]

## What it says (the key ideas)
- **[Idea 1 in plain words]** — [one line explaining it simply]
- **[Idea 2]** — [...]
- [3–6 ideas total. Keep each tight. This is the "I get it now" layer.]

## 🧠 Brain vs 🏢 FlowHighLevel — where this goes
**Primary call: [🧠 Brain | 🏢 FlowHighLevel | 🤷 Neither]** — [one-sentence why]

| Idea | Goes to | Why | Evidence |
|------|---------|-----|----------|
| [idea] | 🧠 Brain | [short reason] | [`12:34`] or "short quote" |
| [idea] | 🏢 FlowHighLevel | [reason] | [`04:11`] or "short quote" |
| [idea] | 🔁 Both | [how it lands in each] | "short quote" |

## ✅ What to actually do
- [1–4 concrete next steps, ranked. Be specific: "add a `distill-video` step to
  the capture loop" beats "consider improving workflows". If FlowHighLevel,
  phrase as something Bryan could hand to Claude Code or put on the roadmap.]
- [If nothing is worth doing, say "Nothing to act on — this was background
  learning" and stop pretending otherwise.]
```

Rules that keep it useful:
- **Evidence is mandatory in the routing table.** A timestamp like `` `08:20` ``
  if present, otherwise a short quoted phrase. This is what makes Bryan trust the
  call instead of re-watching the video.
- **Stay fifth-grade in the explanation sections.** Short sentences. Everyday
  words. The routing/action sections can use his domain terms (dialer, lead
  flow, capture loop) because those are his native vocabulary.
- **Don't pad.** If the video has two ideas, write two rows, not six.

### 3. Auto-save to the agentic-os wiki
After printing the digest, save it as a note so the brain grows automatically
(this matches Bryan's capture loop — he doesn't write notes by hand).

- Get today's date: run `date +%Y-%m-%d`.
- Slugify the title: lowercase, spaces→hyphens, strip punctuation.
- Write to: `~/Desktop/agentic-os/wiki/video-<slug>.md`
  (the `video-` prefix groups all digests together in Obsidian).
- Use this note format (matches existing wiki notes):

```markdown
---
type: video-digest
created: <YYYY-MM-DD>
source: <URL or "pasted transcript">
routed_to: <brain | flowhighlevel | both | neither>
tags: [video-digest, <2-4 topic tags>]
---

# [Video title]

[The full digest body from step 2 — the 30-second version, key ideas, routing
table, and what-to-do. Same content you printed to chat.]

## Related
[[agentos-map]]
[[<any other relevant existing wiki note, e.g. how-the-second-brain-works>]]
```

- Link liberally with `[[note-name]]` to related existing wiki notes. A link to a
  note that doesn't exist yet is fine — it marks something worth writing later.
  Always include `[[agentos-map]]` as an anchor.
- After saving, tell Bryan in one line where it landed and the primary routing
  call, e.g.: *"Saved to `wiki/video-context-engineering-for-agents.md` — routed
  to 🧠 Brain (5 of 6 ideas are about how you run Claude)."*

## A worked mini-example (so the shape is clear)

Input: a timestamped transcript of a video about giving AI agents long-term
memory with a markdown file system.

Routing table excerpt:

| Idea | Goes to | Why | Evidence |
|------|---------|-----|----------|
| One markdown file per fact, with frontmatter | 🧠 Brain | This is exactly how his wiki/ + memory already work; refine it | `03:12` |
| Agents should re-read memory before acting | 🧠 Brain | Improves his Claude setup, not the product | "always reload context first" |
| Sell memory as a premium tier | 🏢 FlowHighLevel | Product/pricing move for the SaaS | `21:40` |

Primary call: 🧠 Brain — five of six ideas are about his personal AI setup; one
pricing aside is the only FlowHighLevel-relevant point.

## Notes
- If the user pastes only a **URL** and no transcript, you can't reliably fetch
  captions — ask them to paste the transcript text (YouTube → "Show transcript"
  → copy). One short ask is fine here since there's nothing to work with.
- This is a flexible skill: the *structure* above is the contract, but adapt
  depth to the video. A dense 90-minute talk earns more rows than a 6-minute clip.
- Keep the brain clean: one note per video, overwrite if Bryan re-runs the same
  video rather than creating duplicates.
