---
name: map-this-feature
description: Use to investigate how a part of the software works ONE time, trace the real code and data flow, and save a durable 'how it works' note so I never re-investigate from scratch. Trigger on 'map the dialer', 'how does registration work', 'how does lead flow work', 'map round-robin', 'map hierarchy', 'investigate this part', or before editing a part of the app I haven't mapped yet.
---

# map-this-feature

**Automation:** ON-DEMAND

Bryan's a vibe coder. Every time he (or Claude) re-traces how lead flow, registration, round-robin, or hierarchy actually works, that's an expensive re-investigation of something already figured out once. This skill does the trace ONE time and writes a plain-English map to the vault. Next time, you read the note instead of crawling the code. The bar: a future session should be able to safely change this feature using only the note — knowing where the code lives and how the data moves.

## What you produce

A note at `wiki/<feature>-how-it-works.md` (e.g. `lead-flow-how-it-works.md`, `round-robin-how-it-works.md`). Consistent frontmatter and shape so the maps stack up and link together:

```markdown
---
type: feature-map
created: 2026-06-05
feature: lead-flow
tags: [lead-flow, integrations]
status: active
last-verified: 2026-06-05
---

# How <feature> works

## In one breath
<2-3 sentences. The whole thing in plain words, no jargon.>

## The flow (start to finish)
1. <step — what happens> -> `path/to/file` (function/route)
2. <next step> -> `path/to/file`
3. <...all the way to the end result>

## Where the code lives
- `path/to/entrypoint` — <what it does>
- `path/to/next-file` — <what it does>

## The data
- Comes in as: <shape / source — e.g. webhook JSON from Zapier>
- Stored in: <table / where>
- Goes out as: <what the agent or system finally sees>

## Gotchas
- <the non-obvious traps — what would break this if touched wrong>

## How to check it's working
<The fastest real-world test. Use a Stripe-real agent, not the 492 shells.>

Related: [[other-feature-how-it-works]] [[a-relevant-gotcha-note]]
```

Add one line to today's log at `logs/YYYY-MM-DD.md`:

```
- Mapped feature: [[<feature>-how-it-works]]
```

## How to do it

1. **Find the entry point.** Where does this feature start? For lead flow, an inbound webhook/API route. For registration, the signup endpoint. Search the repo broadly first (`grep` for route names, "register", "round", "downline") — don't assume where it lives.
2. **Follow the thread, don't read everything.** Trace the one path the data actually takes, file to file, until you hit the end result. Note each hop.
3. **Track the data.** What comes in, where it's stored (which table), what finally comes out the other end. This is the part Bryan can't see and most needs written down.
4. **Write "In one breath" first** — if you can't explain it in 3 plain sentences, you haven't understood it yet; keep tracing.
5. **Capture the gotchas** — the things that would silently break it. (Telnyx balance for the dialer, the active flag for round-robin, real-vs-shell accounts for any "user" logic.)
6. **Give the fastest real test** — how to confirm it works using a Stripe-real agent.
7. **Link it** to related maps and any relevant gotcha/decision notes with `[[wikilinks]]`, and log it.

If the feature is too big to map in one pass, map the slice Bryan needs now, mark `status: active` with a note that it's partial, and say in the note what's not yet covered.

## Examples

**Example — mapping lead flow**

Bryan: "map how lead flow works, I keep forgetting."

You trace inbound lead -> API route -> validation -> round-robin assignment -> agent's CRM, noting each file. The note's "In one breath": *"A lead comes in from TikTok/Facebook/Zapier, hits our API, gets validated, then round-robin assigns it to the next active agent and it lands in their pipeline."* "The data" records it arrives as webhook JSON, lands in the leads table, and surfaces in the agent's lead list. "Gotchas" flags that round-robin must skip inactive agents and that a broken intake = real agents losing money (the moat). "How to check": send a test lead and confirm it lands on a known real agent. Links to `[[round-robin-how-it-works]]` and `[[check-integrations]]`-related notes.

**Example — mapping registration before editing it**

Bryan's about to change onboarding and hasn't mapped it. You trace signup -> account creation -> Stripe customer -> onboarding steps, and the note becomes the safe reference for the edit. "Gotchas" notes that Stripe is the truth for real users, so account creation that doesn't reach Stripe is a phantom.

## Evidence gate — the map has to be traced, not guessed

A feature map is only trustworthy if you actually followed the code (see
[[evidence-gate]]). Before saving and confirming:
- Every `path/to/file` in "Where the code lives" and "The flow" must be a file you
  really opened (grep/Read), not a plausible guess. If you didn't open it, don't cite it.
- Set `last-verified` to today only if you actually traced it today.
- If you mapped only part of it, say so in the note (`status: active`, partial) and
  state what's not yet covered — don't imply a full trace you didn't do.

A wrong map is worse than none: the next session changes code based on it and breaks
things. Proof = the real files you touched.

## Don'ts

- Don't read the whole codebase. Follow the one real path the data takes and stop at the result.
- Don't write it engineer-dense. Fifth-grade-clear — Bryan should get it on one read.
- Don't skip the data section. Where it's stored and what comes out is the part that's invisible and most worth saving.
- Don't leave it orphaned — link to related maps so the second brain connects.
- Don't trust the app's fake "active" counts in any test — verify with a Stripe-real agent.
