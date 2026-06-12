---
name: prototype
description: >-
  Rapidly explore a feature idea by generating N different implementations (default 5)
  as standalone, previewable HTML files, picking the strongest one (Claude chooses first
  and explains why), then building the real thing — verify, match the codebase styles, and
  open a PR with a screenshot. Use this WHENEVER the user wants to see options before
  committing to one design/approach, or says things like "/prototype", "prototype X",
  "show me a few versions of X", "give me options for this feature", "mock up some ideas
  for X", "I want to see what X could look like", "spin up some variants", or describes a
  feature loosely ("add autocomplete", "a new settings panel") and wants to explore the
  shape before locking it in. Default to using it whenever the goal is EXPLORE-then-DECIDE
  rather than build-one-known-thing.
---

# /prototype — explore N options, pick one, build it for real

The point: when you don't yet know what a feature should look like, don't guess once.
Generate several concrete, lookable options fast, decide from real artifacts (not
imagination), then build the winner properly. Bryan is the taste — Claude does the
volume and the legwork.

> This is a personal exploration tool, not a design system. For the heavyweight
> gstack flow (comparison boards, structured feedback, production HTML), use
> `/design-shotgun` → `/design-html` instead. Reach for `/prototype` when you just
> want to see a handful of options *now* and move.

## Inputs

The user gives two things (ask only if missing — don't block on a questionnaire):

1. **The feature** — what to prototype. Loose is fine ("add autocomplete to the search box").
2. **N** — how many options to generate. **Default 5** if unspecified.

If the feature is genuinely ambiguous about *where* it lives or *what problem* it solves,
ask ONE short clarifying question (A/B style, plain English). Otherwise infer and go.

## Workflow

### 1. Understand the surface (fast)
- Skim the relevant part of the codebase so the prototypes are grounded in the real
  thing — existing components, design tokens, the styling approach (CSS vars, Tailwind,
  shadcn, etc.). Prototypes should *look like they could belong*, not like generic demos.
- **Feel free to research online.** Look up how good products solve this exact
  interaction (e.g. how Linear/Stripe/Superhuman do autocomplete). In a production
  codebase, also check internal sources if available — Slack threads, Google Docs,
  prior PRs, design discussions — to find the best-informed approach. For open-source
  or greenfield work, web research is plenty.

### 2. Generate N standalone HTML options
- Produce **N** self-contained `.html` files — one per option — that each render the
  feature in isolation. No build step, no deps; openable directly in a browser.
- Make the options **genuinely different** — different layouts, interaction models,
  or visual treatments — not five recolors of the same thing. The whole value is contrast.
- Use the codebase's real palette/typography/spacing so the comparison is honest.
- Put them somewhere disposable and grouped, e.g.:
  - `prototypes/<feature-slug>/option-1.html` … `option-N.html`
  - plus an `index.html` that links all N side by side for easy flipping.

### 3. Preview + Claude picks first
- Open the options so Bryan can see them (local file, a quick static server, or
  Playwright screenshots of each — whatever renders fastest).
- **Claude chooses an option before Bryan does, and explains why** in 1–2 plain
  sentences ("Option 2 — it keeps the keyboard flow intact and matches the dialer's
  density"). This is faster and often surfaces a good call Bryan wouldn't have picked.
- Then let Bryan confirm or override. He owns the final taste call. A quick A/B-style
  question ("Go with 2, or want to see a 3+4 hybrid?") is the right shape — not an essay.

### 4. Iterate a couple rounds
- Once an option is chosen, polish it a few passes — tighten interaction, fix the
  styling, handle the obvious states (empty, loading, error, keyboard) — still in the
  HTML sandbox if that's faster than wiring it in.

### 5. Implement for real
- Build the chosen option into the actual codebase: real components, real data,
  real wiring. Match the surrounding code's conventions and design tokens exactly.
- **Verify it works** — render it (live app or Playwright) and eyeball it; run the
  relevant lint/type/test gates. Don't claim it works off a green parse alone.

### 6. Open a PR with a screenshot
- Put up a PR whose description includes a **screenshot (or short GIF) of the feature
  working** — that's the thing Bryan reviews, not the raw diff.
- Follow the repo's commit/PR conventions (conventional-commit subject, test plan).
- Clean up: the `prototypes/<feature-slug>/` scratch files should NOT land in the PR
  unless asked — they're exploration scaffolding. Gitignore or delete them.

## Defaults & principles

- **N defaults to 5.** Lower it for tiny tweaks, raise it when the design space is wide.
- **Claude decides, then asks.** Always offer a pick with a reason before deferring.
- **Real artifacts over descriptions.** A lookable HTML file beats a paragraph
  describing a layout every time.
- **Grounded, not generic.** Prototypes inherit the real codebase's look so the
  comparison reflects what would actually ship.
- **Act-and-report.** Generate, pick, and tell Bryan what you did and why — don't
  stall waiting for permission at every step.

## Notes
- Keep prototype scratch files out of the final PR.
- If the user only wants the exploration (not the build), stop after step 3/4 and
  hand them the options — don't auto-PR something they were just kicking the tires on.
