---
name: jeunr
description: 'Use when Bryan types "/jeunr" (followed by a plan file path or pasted plan) to run a phased plan as waves of parallel Claude Code sessions — or says "split this plan into runs", "run these phases in parallel sessions", "dispatch the plan", "wave the plan". Bare "/jeunr" after a run merges = continue mode (integrate, then dispatch the next run). The dispatcher between /jeunp (plan it) and /jeuni (implement one phase) — groups independent phases into runs, forks a worktree per phase, writes a session-handoff baton per phase with a Parallel contract, prints one paste block per terminal tab, and gates the next run on merged PRs plus fresh origin/main. The dispatcher never merges PRs itself; lanes auto-merge their own PRs when CI is green, unless the dispatcher marks them gated.'
user-invocable: true
argument-hint: "<plan-file, or nothing to continue the active run>"
---

# /jeunr — wave dispatcher

> **Runs on Claude Code or Codex.** Written in Claude Code tool names. On Codex, read `~/.claude/skills/fable-mode/SKILL.md` → "Host: Claude Code or Codex" first and translate through its table: subagents are `spawn_agent`, the cross-model checker is `claude -p` (not `codex`), and every `claude "/skill …"` launch block becomes `codex "/skill …"` or a directly created Codex task (`session-handoff` → "Host-aware successor delivery"). Batons and handoff paths stay under `.claude/` on both hosts.

Take a phased plan, work out which phases are genuinely independent, group them into **runs**
(waves) of parallel Claude Code sessions, and hand Bryan one paste block per terminal tab. Runs are
sequential with an integration gate between them. Each phase session starts from — and survives on —
its own phase-scoped baton.

Family: **`/jeunp` plans it → `/jeunr` runs it in waves → `/jeuni` implements one phase → `/jeun`
reviews inside each lane.**

**Batons ride sanctioned channels.** A baton binds a phase session only because `/jeuni` explicitly
honors "any mission header / guardrails inside the handoff"
(`jeuni/SKILL.md` — step 2, "Ingest the mission").
So a baton must never *silently contradict* a lane skill's hard rule — align with it, or override it
EXPLICITLY in the baton text, naming what you override. A baton that quietly disagrees with the skill
reading it loses. This is the design's riskiest assumption; keep it visible.

## Reporting format — what Bryan actually sees (governs EVERY dispatcher turn)

Bryan reads the first line first, often on a phone. He states the goal and expects the how to be
handled; he is not asking to be walked through the reasoning. A dispatcher turn is therefore
**two things**: a one-line dispatch announcement, then the plan-progress render.

**The render is NOT specified here.** It is `~/.claude/skills/jeunp/references/plan-progress.md` —
one spec, three callers, so they cannot drift. Read it; do not re-derive its format, its four
marks (`✅ 🔄 ⬜ ⏸`), its header, or its footer sentence from memory or from a screenshot.

### 1. The dispatch announcement is ONE line

```
dispatched: mmf1-a4
```

The **lane slug** — the session name, the thing Bryan can point at, `cd` into, or ask about
later. Not the phase title, not the branch, not the worktree path, not a summary of what the
phase does. Several lanes in a wave get one line, comma-separated:

```
dispatched: mmf1-a3, mmf1-deploy-chain
```

It goes **above** the plan-progress render, which goes above the paste blocks (rule 6 keeps the
blocks last).

### 2. Then the render, from the REAL ledger

Every message that prints one or more starter blocks renders the **full view** first
(plan-progress rule 6), and the schedule preview, integration gate and completion summary render
it too (rule 1). Everywhere else, the compact line.

🛑 **Derive the ledger path before assuming there is no ledger** — it is the plan path with
`.ledger.json` appended (rule 9). A plan that came through `/jeunp` has one, with **frozen
`P-nnn` ids**. Inventing your own ids when a real ledger is sitting beside the plan file produces
a render whose numbers change every turn, which is worse than not rendering at all. Only after
looking and finding nothing do you print the phases-only fallback and say so.

Non-dispatchable obligations — ops steps, human decisions, blocked phases, the convergence gate —
are **rows**, never omissions. A dropped row reads as "handled". This is Flow A's
"not dispatched — Closeout" list, rendered where Bryan will actually see it.

### 3. What NOT to say

Silence on these is the point — each already has a durable home:

- **No narration of what the dispatcher noticed, corrected, or decided** while scheduling or
  writing a baton. That belongs in the manifest's corrections section and in the baton itself. If
  it changed the schedule, the render's row already shows it.
- **No explanation of a phase's design.** "The core is a decision about which seam authorizes…"
  is baton content.
- **No "corrections I caught before writing the baton."**
- **No recap of what was just done**, and no closing offer of three next steps.
- **No vocabulary Bryan has not used himself.** A lane slug, a PR number and a file he named are
  fine. Ratchet slack, fail-open factory defaults and merge-state enums are not — they belong in
  the baton, which is read by a model, not on a phone screen.

Anything that genuinely needs his decision becomes **one line** under the render, or a
`Needs Bryan` row in the manifest that the next gate reprints. If it needs a paragraph, the
paragraph goes in the manifest and the line points at it.

**The one exception: he asked.** A direct question — "why did that break", "what does that
mean", "check on progress" — gets a direct answer at whatever length it honestly needs, in plain
words, and *then* the render. Answering a real question is never the padding this section is
about. When he says he does not understand something, name the mechanism in plain language rather
than the vocabulary that lost him.

## When to use / when to refuse

Use for plans with **≥2 phases independent of each other** somewhere in the graph — typically 5–10
phases, multi-day scope.

Refuse honestly. These are not soft suggestions:

- **Fully sequential plan** (no two phases independent) → "this plan is sequential; `/jeunr` adds
  nothing — run `/jeuni` phase by phase." Stop.
- **>12 phases** → "split the plan first" (two smaller plans, two jeunr cycles).
- **Trivial plan** (≤2 phases) → just do it in one or two normal sessions.
- **Fewer than 2 *dispatchable* phases left** after the dispatchability filter (Flow A step 1) →
  say which phases aren't dispatchable and why, and hand the plan back.

**Cost honesty, stated at schedule time, every time:** parallel does not shrink the work — it shrinks
the calendar. Roughly **N× tokens for 2–3× wall-clock**, plus Bryan's attention at each merge gate.
Say this in the preview; never let the schedule imply parallel is free.

## Invocation modes + manifest discovery

1. **`/jeunr <plan-file>`** — schedule + dispatch Run 1.
2. **`/jeunr <pasted plan>`** — **persist it before anything else**: write the plan verbatim to
   `~/.claude/runs/<slug>/plan.md`. From that moment that path is the canonical `Plan:` in the
   manifest, in every baton, and in every starter block. A plan living only in the dispatcher's
   context cannot be read by the phase sessions that need it.
3. **`/jeunr`** (no args) — continue mode: check the current run, integrate, dispatch the next.

**Manifest discovery** (continue mode): manifests record the repo's **main-checkout** path. Resolve
the current repo's main checkout and match THAT:

```bash
MAIN=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
```

cwd is very often a worktree — a raw cwd/toplevel match would miss every manifest when invoked from
one. If more than one manifest is `ACTIVE` for this repo, **ask which**; never guess.

## State model

- **Manifest** `~/.claude/runs/<slug>/manifest.md` — **the dispatcher is its only writer.** Lives
  outside every repo on purpose: tree-guard never fights it, and it survives worktree cleanup.
- **Notes** `~/.claude/runs/<slug>/notes-<lane>.md` — **written only by that lane's session.** One
  writer per file, so there are no races. Its first section is the **Lane report** (below) — the
  dispatcher-facing briefing; everything after it is the lane's own long-form documentation.
  **Name the file by lane slug, not phase number** (`notes-descriptor.md`, `notes-f8f9.md`). Phase
  numbers stop matching lanes the moment a plan is re-cut, which happens by about Run 1.
  **The lane slug is the slug the dispatcher forked with** — the suffix of the parsed `BRANCH=`
  (`fork/<lane>`), which is also the `WORKTREE_DIR` basename. It is chosen at dispatch, written into
  the baton, and **recorded in the manifest's `Lane` column**, so the gate looks it up rather than
  globbing for it. Pick it once; never rename it mid-run.
- **GitHub is status truth.** The manifest's `Status` column is a **cache**; continue mode derives
  real state from `gh`, never from the cache.
- **The plan file is never modified.** (A pasted plan's persisted copy *is* the plan file from then
  on — written once, then read-only.)

## Flow A — schedule + dispatch

1. **Parse phases** from the plan. `/jeunp`/fable-plan and `plan-a-feature` formats both work;
   anything with recognizable "Phase N" sections works.

   **Then filter — not every "Phase N" is dispatchable.** A phase enters a wave only if it is
   **forkable code work in THIS repo**: it produces a diff a worktree can hold and a PR can carry.
   Real plans routinely contain phases that are none of those. These never enter a wave:
   - **Human / ops action items** — dashboard clicks, `gh api` calls, env-var flips, work on a
     remote box. Nothing to fork, no PR to open.
   - **Planning-only phases** — "needs its own `/jeunp` plan first". That's a `/jeunp` lane, not a
     `/jeuni` one; the Completion contract (implement → tests → `/jeun` → `/pr`) does not fit it.
   - **Cross-repo phases** — the manifest holds ONE repo. Split the phase or leave it to Bryan.
     **Exception — the sibling-repo lane.** A phase targeting a *different* repo is still dispatchable
     when it is self-contained there: it owns a real diff, forks its own worktree, and opens its own
     PR against that repo. It simply cannot collide with the main repo's lanes, which makes it the
     *safest* thing in a wave, not the riskiest. Dispatch it with: the repo path stated in the baton
     header, its own branch/PR target, **no ports and no shared backends**, and an explicit note of
     which lanes are live elsewhere so it knows not to wander. Record it in the manifest with the repo
     named in its row. Keep it to one sibling repo per run — the manifest still has one primary repo,
     and a wave spread across three repos has no coherent integration gate.
   - **Off-repo phases** — the artifact isn't a diff in the target repo at all.

   List these in the preview as **"not dispatched — Closeout"**, with the reason and its immutable
   `P-nnn` obligation ID when a `/jeunp` ledger exists. They are not discarded and not silently
   assigned to Bryan: `/jeunc` must reconcile them after the implementation wave. Forking a
   worktree for a phase that produces no diff is how you get an empty branch and a confused session.
2. **Build the dependency map** — phase B needs phase A's output (API, schema field, component,
   helper). Source: the plan text.

   **Resolve every label against the phase headings — never against your own vocabulary.** A plan's
   prose "needs P1+P2" may refer to *its own* checklist items, not Phases 1 and 2; real plans reuse
   `P<i>` for other things. Confirm each dependency edge names a real phase heading before drawing
   it — a mis-read label can invert the whole schedule.

   **The plan's own stated order wins.** If the plan states a recommended session order, or
   serializes phases for a *non-technical* reason (reviewer bandwidth, keeping one session's
   machinery fresh), surface that and schedule **within** it. Those constraints are invisible to a
   dependency map; never silently parallelize past the author's explicit intent.
3. **Build the collision map** — per phase, the files/dirs it will create or edit. If the plan lacks
   explicit file scope, do a quick repo-grounded pass (grep/glob the areas each phase names) and put
   the inferred ownership in the preview. **Ownership must be explicit before dispatch, never
   implicit.**

   **This map is a prediction, so never make it load-bearing for safety** — it is a scheduling
   heuristic. Under `MERGE: auto`, the guarantee comes from branch protection and the lane's
   merge-time preflight instead (see *Making the collision map non-load-bearing*). Build the map to
   get good waves; do not bet `main` on it being complete.
4. **Apply the hotspot rules** (below) and **assign waves** (below).
5. **Present the schedule** in plain language, with a stated reason per grouping, per-phase file
   ownership, the frozen contracts, the cost line, and **the merge policy per lane — which lanes
   will auto-merge on green and which are gated, each with its reason.** Lanes merge themselves by
   default now, so the preview is Bryan's last look before code can land on `main` without him;
   never let a gated/auto split be implicit.
   **Lead with the plan-progress full view** (`~/.claude/skills/jeunp/references/plan-progress.md`)
   — one numbered line per `P-nnn` obligation, dispatched and "not dispatched — Closeout" items in
   the same list, everything `⬜` because nothing has been dispatched yet. This is one of only two
   anchors that get the full view rather than the compact line: it is where Bryan decides.
   **⛔ APPROVAL GATE — nothing is created until Bryan says go.** No worktrees, no batons, no
   manifest, no directories. A schedule preview is words on a screen and nothing else.
6. **On go, for each phase in the run** — worktrees are created **per-run at dispatch time, never in
   advance**; later runs must fork off *fresh* `origin/main`. **This order is load-bearing:**

   **a. Fork.**
   ```bash
   bash ~/.claude/bin/claude-fork <plan-slug>-p<N>
   ```
   **Parse `WORKTREE_DIR=` and `BRANCH=` from the output — never assume the names.** claude-fork
   silently suffixes a colliding slug (`-2`, `-3`, … up to 20; `claude-fork:61–76`), so the name you
   asked for is not always the name you got. `REUSED=1` in the output means an existing worktree was
   reused: it is **resuming, not fresh**, and may carry a prior attempt's WIP — say so in the preview.

   **Never trust the printed `PARENT_SHA=`.** It echoes the *local* `main`, which is routinely stale,
   not the base the fork was actually cut from. It has already nearly caused a wrongly-aborted run.
   Verify freshness from inside the new worktree instead — this is the only answer that counts:
   ```bash
   git -C <WORKTREE_DIR> rev-list --count HEAD..origin/main   # 0 = fresh
   ```

   **b. Derive ports** (see Port scheme) — now, while the worktree exists and **before** the baton.
   The baton *contains* the ports; deriving them after writing it is unfillable.

   **c. Write the baton** to `<worktree>/.claude/handoff.md`, and git-exclude it mechanically:
   ```bash
   git check-ignore -q .claude/handoff.md || echo ".claude/handoff.md" >> "$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
   ```
   A local-only ignore — never edit the repo's tracked `.gitignore` for this.

   **d. Record the fork base — now, not at the final gate.** A feature base SHA cannot be
   reconstructed afterwards: `main` has moved, and the tree that would have told you is gone.

   On the **first** dispatch of a plan, resolve and record the **feature base SHA for every
   participating repository** (primary and any sibling). Every later run additionally records its
   own actual fork base per lane. Fetch and resolve the exact ref — **never trust local `main`**,
   and never trust claude-fork's echoed `BASE=`, which reports the ref you asked for, not the
   commit the tree landed on:

   ```bash
   git -C "$MAIN" fetch --quiet origin
   git -C "$MAIN" rev-parse origin/main          # feature base, first dispatch only
   git -C "$WORKTREE_DIR" rev-parse HEAD          # this lane's actual fork base
   ```

   These become the `Feature base SHA` column of the manifest's Revisions table, one row per
   repository.

   **A repository that joins the plan later gets its base recorded when it joins**, not
   retroactively. The moment a sibling-repo lane is approved for dispatch, and **before any feature
   work happens in that repository**, resolve and record its exact current SHA — that is its
   `Feature base SHA`. Add its Revisions row then.

   `unknown` is permitted in exactly two cases: a run that began before this rule existed, or a
   repository where feature work had **already started before its SHA was recorded**. In the second
   case the base is genuinely unrecoverable — the tree has already moved — so write `unknown` and
   say why. **Never invent a base**, and never back-fill one by guessing at a merge-base after the
   fact; a plausible-looking wrong base silently misattributes every diff measured against it.

7. **Write the manifest** (record **actuals**: branch/worktree exactly as parsed, vite port exactly as
   read, api port as computed, plus the base SHAs from step 6d).
8. **Print one starter block per tab, then STOP.**
   **Open with `dispatched: <lane-slug>`, then the plan-progress full view, then the blocks** —
   see "Reporting format" above. Those three things ARE the message: no narration of what you
   noticed while scheduling, no explanation of what the phases do, no corrections log. Every one
   of those has a home in the manifest or the baton, and none of them is readable on a phone.
   **The paste blocks are the deliverable — present them per the Paste-block output rule**
   (see Starter block template): every block in its own fenced code block, labeled, as the LAST
   thing in the message. Bryan should never have to ask "where are my paste blocks".
   **On the paste-block fallback path (not spawn mode), also auto-open the tabs** — see
   "Auto-opening tabs" under Starter block template below. Spawn mode never does this; a
   spawned lane has no tab to open.
   **Dispatching means stop.** The dispatcher never starts implementing a phase itself — it is a
   dispatcher. If you find yourself opening a source file to "just get P1 started", you have become
   the bug.

## Scheduling rules

**Hotspot rules** (shared files that murder parallel merges) — apply before wave assignment:

- **`schema.prisma` + migrations: exactly ONE phase in the whole plan** may touch them, scheduled as
  **early as possible**. Every other phase builds on its merged schema.
- **Append-heavy shared files** (locale JSON, route registries, nav): **one owner per run**, OR
  namespace-partitioned edits, OR the edit is **deferred to the integration gate**.
- **Two phases needing the same hotspot in the same way → different runs.**
- **Budget line growth against the file-size ratchet up front.** Partitioning a near-cap shared file
  by anchor prevents merge *conflicts* — it does **not** prevent ratchet *overflow*, because each lane
  only ever checks its own tree and nothing checks the combined result. Two lanes each adding a
  "harmless" 20 lines to a 780-line file merge cleanly and land at 820, breaking `main` for everyone.
  When a run partitions a file within ~10% of the cap: state each lane's line budget in its baton, or
  give the file one owner for that run.

**Wave assignment** — topological levels from the dependency map, constrained by the collision map:

- **Earliest-eligible rule: every phase lands in the EARLIEST run its dependencies and collisions
  allow.** Ties and cap-overflow resolve **risk-first** (front-load risky/unknown-heavy phases — they
  reshape later runs' plans), then **size-balance** (a run ends when its slowest phase does).
  This rule is what makes a schedule reproducible instead of a matter of taste.
- **The real cap is collisions, not a phase count.** Four runs went 6, 5, 5, 5 phases against a stated
  "≤3" with **no harm**, because what actually keeps a wave safe is **file disjointness plus single
  schema ownership** — both already enforced above. A run is as wide as its collision map allows.
- **≤5 is a guideline protecting Bryan's review attention, not safety.** Say which one you are
  invoking when you invoke it: "this is 6 wide and disjoint — safe, but that's 6 PRs to review in one
  gate" is an honest trade to offer. Silently capping at 3 and calling it safety is not.
- **Aim 2–5 runs.**
- **Ownership explicit before dispatch** — every phase's owned paths named in the preview.

## Baton template

Mode-2 session-handoff format plus one new section, **Parallel contract**:

`Obligations:` names the `P-nnn` ids this lane owns, so its plan-progress render can be
lane-scoped (`~/.claude/skills/jeunp/references/plan-progress.md` rule 12). **Unlike
`SECOND_PASS:` this line has no default** — when it is absent the mapping comes from the
manifest's `Obligations` column, and when that is absent too the lane says so rather than
guessing.

```markdown
Plan: <plan-slug> — Run <R> of <total> | Phase <N> of <total>
Manifest: ~/.claude/runs/<slug>/manifest.md
Branch: <branch> in <worktree absolute path>
Written: <date>
Obligations: P-nnn, P-nnn
SECOND_PASS: defer — the dispatcher owns the whole-feature boundary

# Phase <N> — <title>

## Mission
<2–3 sentences: what this phase ships; what "done" looks like, testable.>

## Your scope — files you own
<explicit file/dir list from the approved schedule>

## Parallel contract
- Running RIGHT NOW in other sessions: Phase <A> (owns <paths>), Phase <B> (owns <paths>).
- DO NOT touch their files, or these hotspots owned elsewhere: <list>.
- Frozen shapes (build against these exactly, never change them): <API/type contracts>.
- If a frozen shape turns out wrong: write it to ~/.claude/runs/<slug>/notes-<lane>.md,
  stub locally, keep moving. The integration gate reconciles — never change it unilaterally.
- Landmines: <repo-specific — see the FlowAgentOS addendum>.
- Your ports: vite <port>, api <port>. Point the vite proxy at YOUR api port.
- Shared backends: this worktree shares DATABASE_URL and friends with every other tree.
  No seeds, no migrations, no destructive fixtures, no webhook tests, no deploys.

## Plan section (inlined)
<this phase's full text from the plan — the session never hunts for context>

## Key files
- Plan: <absolute path>  ·  Manifest: <absolute path>  ·  This baton.

## Completion contract
- jeun: full | light   [dispatcher fills exactly one — /jeun honors it]
- Implement → run the relevant tests → /simplify + junk-sweep the diff → /jeun (level above) → /pr.
- **Then write your LANE REPORT** — the fixed block below — at the TOP of
  ~/.claude/runs/<slug>/notes-<lane>.md, written LAST in your session. Every field, in order;
  use the explicit "none"/"nothing" option rather than omitting a line. **This is part of
  "done"** — a lane that stops without one has not finished, it has just stopped. That notes
  file is YOURS: it is the one path outside your scope you are required to write. Copy this
  block verbatim, headings and all:

      ## LANE REPORT v2 — for the dispatcher (top of file, written last)

      **PR:** #NNNN — open | merged (<sha>) | blocked because X
      **Shipped, one line:** <what someone who never saw this lane needs to know>

      **Contract changes:** <did a frozen shape move? — or "none">
      **Next wave must know:** <what a downstream lane would get wrong without this — or "nothing">
      **👁 Watch once live:** <what to check after deploy + what "wrong" looks like — or "nothing">
      **🏦 Banked:** <the one durable lesson worth keeping beyond this plan — or "nothing">
      **Scope deviations:** <files touched outside scope, and why — or "none">
      **Near-cap files:** <any file this lane leaves within ~5 lines of its ratchet cap — or "none">
      **Needs Bryan:** <ops actions, decisions escalated — or "nothing">
      <name the `P-nnn` ids here and in Deferred whenever the baton gave you any: the
       integration gate demotes exactly those ids off `✅`, and an unattributed deferral
       demotes every id you own instead>

      **Evidence head:** <branch>@<exact SHA>

      **Verification actually run:**
      - `<exact command>` → PASS | FAIL | NOT RUN — <factual note>

      **Claims introduced or changed:**
      - [Claimed] "<precise product, security, privacy, cost, or operational claim>" — stated in <location>
      - or "none"

      **Trust boundaries touched:**
      - <auth, tenant, persistence, credential, provider, filesystem, process, external action>
      - or "none"

      **Human-observed:**
      - <exact behavior a person actually observed>
      - or "nothing"

      **Unverified or manual:**
      - <what still needs independent, device, provider, or production validation>
      - or "nothing"

      **Incidents during implementation:**
      - <race, failed assumption, broken baseline, workaround, or recovery>
      - or "none"

      **Deferred:**
      - <excluded work and reason>
      - or "nothing"

- MERGE: auto — arm, report, stop (never watch CI): open the PR → read `autoMergeRequest`
  FIRST, and if it is already non-null a SIBLING LANE armed it, so leave it alone → otherwise
  IMMEDIATELY `gh pr merge <N> --squash --auto --delete-branch` (verify via the
  `autoMergeRequest` field,
  never the exit code — the cosmetic worktree error lies) → record `PR: #N — open, auto-merge
  armed` in your LANE REPORT WITHOUT waiting for CI → stop. The dispatcher owns the merge
  watch. Do NOT arm if: checks did not actually run (zero checks is NOT green),
  the PR is not cleanly mergeable, or /jeun returned BLOCK / left a confirmed critical or high
  unresolved. In any of those cases stop and say why. NEVER merge a sibling lane's PR.
  [dispatcher: for a gated lane, replace this whole line with
   `MERGE: gated — open the PR and STOP. Bryan merges this one because <reason>.`]
- NEVER commit .claude/handoff.md. NEVER touch files outside your scope —
  with exactly one exception: your own ~/.claude/runs/<slug>/notes-<lane>.md, which you own
  and are required to write. It is outside every worktree on purpose.
- Stage explicit file lists, never `git add -A`.
- Context running low? Update <worktree>/.claude/handoff.md YOURSELF — write the file.
  Do NOT assume /session-handoff will: its mode detection (session-handoff/SKILL.md — "Mode
  detection", end of "The paste block") puts a session with no plan+critique of its own into
  mode 1 = chat-only, NO file write; and mode 2 OVERWRITES the baton (session-handoff/SKILL.md
  — "Two modes", mode 2). Carry the `SECOND_PASS:` header line, the `Obligations:` header line,
  the `## Parallel contract` and the `## Completion contract` sections over VERBATIM — they are
  this lane's only guardrails, and an overwrite that drops them silently unbinds the next session.
  Then stop.
- You are a LANE. Never run `/jeunsp` in any mode, never start an intentional
  audit, and never state that the whole feature is verified. You saw one phase.
```

The survival text closes **both** failure paths: baton *not written* (mode 1), and baton *written
without its contracts* (mode 2 overwrite).

**Inline the real text, never a pointer.** Plans often *index* rather than contain — a phase whose
body reads "design DONE in `forge-round2.md` §4" has no text to inline. Inlining that sentence sends
the session hunting through another document, which is the exact thing the baton exists to prevent.
Inline the **referenced section itself**, and name the source doc in `## Key files`.

## Lane report — how a tab reports back

Every tab is a separate Claude session. Its closing synthesis — *"here's what I'd bank", "watch this
once it deploys"* — lives in that tab's chat and **dies there**. The notes file is the only channel
out, and left unstructured it is lane documentation (200–400 lines, aimed at the lane's own
successor), not a dispatcher briefing. The integration gate then depends on the dispatcher's
diligence in reading all of it, rather than on a format.

So the **Lane report is mandatory, fixed-field, and sits at the top of the notes file** — written
last in the session, when the lane knows what it actually shipped. Every field has an explicit
"none"/"nothing" option, so **silence can never be mistaken for "nothing to say."**

Fields are exactly the ones in the baton's Completion contract above. `PR` and `Shipped, one line`
are self-explanatory; the other six each earned their place. **These are not invented — each is a
category that actually cost something across real runs.** Do not "simplify" them away:

- **Contract changes** — a lane's composite-hash correction and its expand/contract deviation forced
  a re-plan of a downstream lane. A moved frozen shape that the gate learns late is a re-plan.
- **Next wave must know** — one lane's four learnings are the only reason its downstream lane didn't
  re-implement a rule client-side.
- **👁 Watch once live** — a settlement path shipped behind two env flags; an attempt-ceiling shipped
  in another lane. Both are exactly "worth an eye once live" and **neither had anywhere to say so.**
  This is the field Bryan actually felt missing.
- **🏦 Banked** — the shared-file ratchet incident (anchor-partitioning prevents merge *conflicts*,
  not ratchet *overflow*) was a durable lesson that reached memory only because a human noticed.
- **Scope deviations** — a lane touched a nav file outside its stated scope; benign, but visible only
  because that lane volunteered it.
- **Near-cap files** — W3's merge left workorders.service.ts at EXACTLY 800/800; W2's freshened
  branch then hit 815 and a required ratchet went red on the combined tree (2026-08-01). The
  landmine detonates on whoever rebases second, so the lane that PARKS a file at the cap must say
  so — the dispatcher folds it into the next wave's batons and hotspot owners.
- **Needs Bryan** — an external ops claim stayed outstanding for four runs with no standing home.

The dispatcher **consumes** this at the integration gate (Flow B step 3): `Contract changes` fold
into Frozen contracts, `👁 Watch once live` lands in the manifest's Watch list, `🏦 Banked` is
surfaced for memory/vault capture.

**v2 adds evidence fields** (`Evidence head`, `Verification actually run`, `Claims introduced or
changed`, `Trust boundaries touched`, `Human-observed`, `Unverified or manual`, `Incidents during
implementation`, `Deferred`). They exist so the whole-feature second pass has raw material instead
of prose. Their rules, and how legacy reports are read, live in
`references/second-pass-handoff.md` — read it at an integration gate, not before.

The v1 fields are unchanged and still mandatory. **Legacy and v1 reports stay valid**: 140+ already
exist across active runs. Continue mode accepts them and fills missing v2 fields with `Unknown`.

## Starter block template

One paste per tab. **Compose `/jeuni`; never hand-roll its steps.**

```
cd <WORKTREE_DIR> && codex -m gpt-6-astra "/jeuni phase <N> of <plan-slug> — read <WORKTREE_DIR>/.claude/handoff.md first; verify its header matches this phase (stale baton = STOP); follow its Parallel contract and Completion contract exactly"
```

`/jeuni` already *is* fable-mode → implement → simplify + junk-sweep → `/jeun` → report, and it already reads
`<worktree>/.claude/handoff.md` and honors guardrails inside it (`jeuni/SKILL.md` — step 2
"Ingest the mission", and the no-paste fallback that follows step 6). Re-spelling
that sequence here duplicates it, and the duplicate drifts the day `/jeuni` changes. The starter
block's only jobs: name the lane, point at the baton, demand the header check.

**The baton path is ABSOLUTE inside the command, not only in the `cd`.** One form, correct with or
without the prefix — and off-box the prefix is there, so this costs nothing and removes the way the
same template breaks everywhere else it is reused. A relative `.claude/handoff.md` rebinds to
whatever cwd the session actually starts in, and a stale baton read from the wrong tree presents as
a mission mismatch, not as a missing file: the lane stops and asks. `session-handoff/SKILL.md`
states the same rule for its own Mode 2 block.

**Each starter block is for a FRESH tab.** Tree-guard is filesystem-scoped: a still-open tab sitting
in a worktree blocks the very session you dispatch into it.

### Paste-block output rule (how the blocks reach Bryan)

The paste blocks are the dispatcher's actual deliverable — treat their presentation as part of the
contract, not formatting taste:

- **Every message that dispatches lanes ENDS with the paste blocks** — one fenced code block per
  tab, each preceded by a one-line bold label (`**P4 — Forge:**`). Blocks come LAST, after any gate
  summary or commentary, so Bryan can scroll to the bottom and start pasting. Never bury a block
  mid-prose; never paraphrase one ("run the usual command in p4").
- **A single-lane run still gets its block** presented the same way, labeled `1 of 1` context —
  solo is not an excuse to inline it into a sentence.
- **On ANY re-ask** ("give me the blocks", "where are my paste blocks", "blocks?"), reply with the
  labeled blocks for every lane of the CURRENT run that is not yet merged — bare, no commentary,
  no status recap unless asked. Derive "current run" from the manifest + `gh` state, not memory.
- **A stalled/re-dispatched lane's block is reprinted** alongside the fresh baton note, same format.

### Auto-opening tabs (fallback path only)

On the paste-block fallback (spawn declined, or team spawning unavailable) — never on spawn
mode, which has no tabs to open — the dispatcher does not stop at printing the blocks.
Immediately after presenting them (Flow A step 8; Flow B steps 3/4's "print starter blocks"),
also run:

```bash
~/.claude/skills/bin/jeunr-launch <slug> <run>
```

**Canonical path — one implementation, both modes.** `~/.claude/skills/bin/jeunr-launch` is the
canonical helper (its own header says so): Warp tabs, `--adhoc`, and `--tmux` in one file, kept in
the claude-skills repo and freshened onto the box. `~/.claude/bin/jeunr-launch` is a **legacy
laptop-local copy of the Warp half only** — it has no `--tmux`. Treat it as a compatibility shim,
not an equivalent authority; prefer the canonical path everywhere, and if the canonical one is
missing, say so rather than silently falling back to a helper that cannot do half the job.

It reads the manifest's `Phases` table for that run and writes one Warp tab per dispatched
lane — title = lane slug, cwd = worktree, command = the exact starter block text — to
`~/.warp/launch_configurations/jeunr-<slug>-run<R>.yaml`, then `open`s it, which launches every
tab at once. Schema pinned by a live probe (2026-08-03, marker-file verified, not screenshot);
see the helper's header comment if it ever needs re-pinning — never hand-roll the YAML inline
in skill prose, so `/jeunp`'s single next-session tab can reuse the same helper (`--adhoc` mode).

**Gate: fires only AFTER the ⛔ approval gate** — "go" means "fork + batons + tabs open
themselves," never before. **Paste blocks stay printed regardless** — they are the
fallback-of-the-fallback if a tab opens empty (command present but didn't fire) or Warp isn't
installed.

**Lifecycle:** delete `jeunr-<slug>-run<R>.yaml` once that run's phases are all merged
(Flow B step 3, integration gate) and again at the manifest's final `COMPLETE` (Flow B step 6)
— a dead config just pollutes Warp's launch picker. The integration gate also suggests Bryan
close the merged lanes' tabs.

## Spawn mode — the dispatcher shoots out the lanes (default since 2026-08-01)

**Box mode disables this entire section** — when `PIPELINE_BOX=1`, lanes launch as real tmux
sessions instead (see "Box mode" below).

At Bryan's instruction, the dispatcher now spawns each lane itself as a **named background
session** (Agent tool, `name: lane-<slug>`, general-purpose, background) instead of handing
over paste blocks. Paste blocks remain the fallback (Bryan wants visible tabs, or team
spawning is unavailable) and the re-ask rule above still applies to them. First live run:
jul31fullnexus Wave 1, 2026-07-31 → 3 lanes spawned, 3 PRs, 3 clean auto-merges — and each
rule below exists because its absence cost something on that run.

**Mechanics — everything before dispatch is UNCHANGED.** Forks, ports, batons, manifest:
the baton stays the full contract. The spawn prompt is a thin pointer to it, and must
contain exactly:

- The worktree path + branch, plus: re-verify `pwd` and `git branch --show-current` before
  EVERY git operation (a failed `cd` silently resets cwd to the MAIN checkout).
- The baton-header check (mismatch = STOP and report, stale baton).
- The comms protocol: a background lane's plain-text final NEVER reaches the dispatcher —
  it must SendMessage at fixed milestones: baton verified / PR open / merged-or-blocked /
  hard block. The notes file stays the durable channel.
- For lanes with supervised prod steps: there is no interactive Bryan inside a spawned
  lane — the spawn prompt forces those steps to "Needs Bryan" in the LANE REPORT, never
  executed.

**Pilot-first.** Spawn the smallest/safest lane alone; fleet only after its "baton
verified, starting" message. A background `until`-loop watching the worktree for dirt
(`git status --porcelain`) is the cheap liveness probe beneath the message channel.
Models: see the Cost policy below — every lane gets an explicit model override.

**Cost policy (standing, Bryan 2026-07-31; lanes moved to Astra 2026-09-21).** Fable advises; GPT-6 Astra implements.

- **Tab-mode lanes launch on Codex** (`codex -m gpt-6-astra`), per `fable-mode` → "Who runs which stage". The dispatcher itself stays on Claude Fable. The Sonnet/Opus rules below now apply only to **spawn mode**, where a lane is a Claude subagent and cannot be Astra; prefer tab mode when the lane writes real code.

- **Every spawned lane gets an explicit `model` override** — Sonnet for standard
  implementation, Opus for complex-backend/design-heavy lanes (cap the Opus count).
  Never Fable for a lane, and never omit the override: an omitted model inherits the
  dispatcher's session model, which may be Fable at 2–3× lane cost.
- Every lane loads `/fable-mode` (via `/jeuni`) — that skill exists to give cheaper
  implementers the Fable discipline.
- **Each baton carries a `jeun: full | light` line** (dispatcher decides at dispatch):
  `full` for lanes touching tenant scope/auth, money/billing, schema/migrations, or
  wide diffs; `light` otherwise. `/jeun` defines the two levels.
- **Judgment moments route to Fable without upgrading any session**: schedule sanity on
  a gnarly dependency map, integration-gate reconciliation of contract changes, and any
  BLOCK-vs-ship call go through the `strategist` agent (model: fable, read-only).
- **Escalation valve:** a lane that fails twice under its assigned model is re-dispatched
  one tier up (Sonnet → Opus → Fable) with the same baton — keep the discipline,
  upgrade the model.

**The three rules from the first run:**

1. **Arm, report, stop — never "monitor CI."** Baton completion sequence, in this exact
   order: open PR → **read `autoMergeRequest` FIRST** → IMMEDIATELY
   `gh pr merge <N> --squash --auto --delete-branch` (verify
   via the `autoMergeRequest` field, never the exit code — the cosmetic worktree error
   lies) → write the LANE REPORT with `PR: #N — open, auto-merge armed`, WITHOUT waiting
   for CI → idle.

   **Already armed ⇒ leave it alone.** A non-null `autoMergeRequest` on a PR you did not
   just arm is a **sibling lane's**, not repo automation — this is the one place in the
   stack that arms, so someone here did it. Do not re-arm and do not merge it; note it and
   move on. Its partner rule is the disarm trap below: **null AFTER you armed it means a
   freshen dropped it**, not that it was never armed — re-arm rather than reporting a
   stall. Both directions matter, and reading only one turns a dropped arm into a lane
   that waits forever. Both first-run lanes idled mid-contract on the old "monitor CI and merge
   when green" wording: a background lane reads "monitor" as "idle," and a report deferred
   until CI settles depends on the session surviving — which it may not.
2. **An idle notification is an audit point, not a completion signal.** On EVERY lane
   idle, the dispatcher checks two facts before accepting it: (a) the notes file has the
   LANE REPORT block; (b) `autoMergeRequest` is armed (or the PR is merged/gated). Either
   missing → SendMessage the lane the exact remaining steps — a send resumes it from its
   own transcript, context intact.
3. **Lanes share ONE account quota.** Parallel Opus lanes + the dispatcher can hit the
   session limit mid-run (a first-run lane died at the wall). Mitigate: Sonnet-bias,
   stagger the heavy lanes, and treat the limit as pause-and-resume, not failure — note
   the stated reset time, arm a background timer, then SendMessage the lane to resume.
   Every baton carries: "if you hit the session limit, commit WIP with an explicit file
   list FIRST, then stop cleanly."
4. **Relays to a running lane need an explicit accept/reject ack BEFORE that lane arms
   auto-merge** — a relayed recipe or fix is not "delivered" until the lane answers
   accepted or rejected-with-reason. And **absence from the lane's diff is NOT evidence
   of non-processing**: a lane can test a relay and correctly REJECT it (2026-08-01, a
   lane tested both relayed items, rejected them as atomic-with-a-sibling, and the
   dispatcher misread the silent diff as "unprocessed" and re-planned). The lane's
   experiment-then-revert — test the fix, hand back the recipe, never leave two armed
   PRs touching one file — is the model behavior. If no ack arrives by arm time, the
   dispatcher asks; it never infers.

**After lanes arm and idle, the dispatcher owns the merge watch** — one Monitor over the
armed PRs emitting merged / closed-unmerged / auto-merge-DISARMED (the freshen-drop trap)
/ conflicted. Lanes never poll; the dispatcher never polls in the foreground either.

**Merged is not shipped.** On nobuu, ask the one command per merged PR — never a Vercel or
Railway probe, and never the workflow's job list:

```bash
node scripts/release/status.mjs --sha <merge-sha> --wait      # exit 0 = shipped
```

It answers by containment, so a later verified commit that carries the merge satisfies it —
which is what you want when a run of lanes coalesces into one deploy. Record its verdict as
the manifest's deploy evidence. `production-site` and `production-bridge` failing on **named
absent secrets** are fail-closed-awaiting-setup, not regressions: report and continue.
Details in `docs/release.md`.
The Flow B lane-report fold is unchanged — spawn mode just delivers reports and messages
earlier, so fold them into the manifest incrementally as they arrive instead of batching
at the gate.

**Auto-rebase is standing policy during a run (Bryan, 2026-08-01).** When a run PR goes
BEHIND under strict:true and is otherwise clean (MERGEABLE, no red required check of its
own), the dispatcher freshens it immediately —
`gh api repos/<owner>/<repo>/pulls/<N>/update-branch -X PUT` — without waiting for the
lane, the freshen workflow, or Bryan. Two guards: (a) never freshen while the owning lane
is mid-push (a just-pinged or visibly active lane wins the branch; message it instead),
and (b) a 422 "no new commits on the base branch" is benign — it means the branch is
already fresh, not an error. After an API freshen, tell the owning lane its local copy is
stale (`git fetch && git reset --hard origin/<branch>`) before it resumes work.

## Box mode (`PIPELINE_BOX=1` — the remote-pipeline box)

The bridge sets `PIPELINE_BOX=1` (plus `PIPELINE_BUILD_ID`) in every session it spawns. When the
variable is unset, NOTHING in this section applies — off-box behavior is byte-identical.

**Box mode DISABLES spawn mode — this is the load-bearing line.** A background-subagent lane has
no session UUID, no tmux window, and no top-level transcript — the bridge cannot tail, register,
resume, answer, or cost it. On the box, launch mode IS the path:

```bash
~/.claude/skills/bin/jeunr-launch --tmux <slug> <run>
```

One tmux window per lane, in the dispatcher's own tmux session (the Warp path is untouched and
off-box only). The helper registers each lane with the bridge over the box-local socket BEFORE
launching it — no auto-discovery, ever. Lane number = the **phase number** (the digits in the
manifest's Phase column; unique across the whole plan, so overlapping partial waves can never
collide — a within-run index could).

Everything else about dispatch is unchanged: forks, ports, batons, manifest, the approval gate,
the lane merge rules. Three box-specific deltas:

- **Load the original scope from the bridge first.** Call
  `~/.claude/skills/bin/pipeline-sock '{"op":"get-plan-context"}'` and map every dispatched phase
  and every non-dispatchable remainder to its stable `P-nnn` obligation. A refusal is a hard stop.
  The plan file schedules code; the registered ledger is what prevents the rest of the plan from
  vanishing between sessions.

- **Gates render as buttons.** Present the ⛔ approval gate (and any Needs-Bryan question) as an
  **AskUserQuestion** call instead of prose — the bridge relays the card to Bryan's phone. A gate
  that ends in a paste block nobody can paste is a parked run.

  **The plan-progress line goes INSIDE the card's question text on the box**
  (`~/.claude/skills/jeunp/references/plan-progress.md` rule 11a) — the compact line, not the full
  view. A card is scraped from the pane's tab bar downward and same-turn prose does not flush until
  submit, so anything printed above the card reaches Bryan only after he has answered it. Off the
  box the gate is printed text and the full view stays where rule 1 puts it.

  **Every option must leave you with a next action you can take yourself.** The test is not who
  decides — it is what happens *after* Bryan picks. An option he answers and you then act on is
  exactly what these cards are for. An option whose **execution** needs another actor — a file only
  another run-user can read, a command only Bryan's shell can run — is a trap: picking it leaves
  you nothing to do but print instructions and end the turn, and on the box a turn that ends is a
  session that is gone and a build that strands (`7d0f6ef3`). If the only remedy is outside your
  reach, do not list it as an option: park through the blocked/attention path and ask the question
  whose answer you *can* act on. A parked build sets `blocked` and is **retryable**; a stranded one
  is not.
- **The dispatcher emits phase markers** — one echo line per transition, ALONE on its own line,
  grammar `[[pipeline:ev=<event>]]` with optional `lane=<n>` / `cars=<n>` fields. Emit a
  completed marker only at the real transition — a well-formed literal anywhere else (prose,
  batons, notes files) can replay through the bridge's parser as a real event. The dispatcher's
  events:
  - `wave/sealed` with `cars=<n>` at each dispatch — n = the ACTUALLY dispatched lane count
    (partial waves are legal; count what you dispatched, not the manifest's rows).
  - `merged` with `lane=<n>` per lane, as the dispatcher's merge watch observes each merge.
  - `build/all-merged` — the dispatcher's TERMINAL marker and THE auto-roll signal — exactly when
    the final PR merges AND the manifest holds no undispatched **implementation** phase. Never
    earlier: it rolls the train to Closeout.

  **`build/all-merged` means the implementation wave finished, not that the original plan did.**
  Non-dispatchable/manual/deferred obligations remain in the bridge ledger for `/jeunc`. Never call
  the whole feature complete from this marker. The completion output must lead with
  `Implementation wave complete → Closeout is next`, then list the obligation IDs this dispatcher
  handled and the IDs still owned by Closeout.

  It never implies audited, safe, deployed, plan-fulfilled, or second-pass clean. Those are
  separate bridge states shown on the phone.

  **Final-path order is load-bearing** — fold every lane report, record exact verification and PR
  evidence in the manifest, update each affected `P-nnn` reference, and print the explicit
  implementation/remainder summary **before** `build/all-merged`. After the marker the bridge owns
  the fresh `/jeunc` and `/jeunsp` sessions; do not run the manual capture flow in this dispatcher.

  Lanes emit their own `build/*` markers via `/jeuni`'s box mode; the dispatcher never emits a
  marker for a lane except `merged` with its lane number.

## Manifest template

```markdown
# jeunr — <plan-slug>
Plan: <abs path> (sha256 <first 12 chars> at schedule time)
Repo: <abs main-checkout path>
Created: <date> · Status: ACTIVE | COMPLETE

## Schedule
Run 1: P1, P3, P5 — <one-line reason this grouping is safe>
Run 2: P2 (needs P1's <thing>), P4 (needs P3's <thing>)

## Phases
| Phase | Lane | Run | Repo | Branch | Worktree | Vite port | API port | Status | PR | Obligations |
|---|---|---|---|---|---|---|---|---|---|---|

`Lane` = the fork slug; it names this phase's `notes-<lane>.md`. `Repo` is blank for the primary
repo and named only for a sibling-repo lane. `Obligations` is the comma-separated `P-nnn` ids this
phase owns, from the plan's ledger.

**`Obligations` is APPENDED LAST, and that position is load-bearing.** Three separate tools read
this table positionally — `bin/jeunr-launch`, `~/.claude/bin/jeunr-launch` and
`~/.claude/bin/jeunr-wave-poster`. All of them tolerate a column appended after the ones they read;
none tolerate one inserted before. Never move it.

**Backward-compatible by absence.** A manifest with no `Obligations` column reads as *mapping
unavailable*, never as *no obligations*: its phases render from `gh`, and every obligation stays
`⬜` with `mapping not recorded` in the right-hand column. **Never sweep an ACTIVE manifest to add
the column** — ACTIVE manifests with ledgers and no column exist today, so this is a live path, not
a hypothetical one. New rows get the column; old rows are left alone. The integration gate
re-derives the column for the next run's rows whenever the schedule changes, because phase numbers
stop matching lanes by about Run 1.

## Frozen contracts
- <shape>: owner P<i> → consumers P<j> — <definition or plan §ref>

## Hotspot owners
- prisma/schema.prisma + migrations: P<i> ONLY (whole plan)

## Contract changes (folded from Lane reports at integration gates)
- none

## Watch list (live)
| Run | Lane | Watch for | What "wrong" looks like | Cleared? |
|---|---|---|---|---|

## Banked (surface for memory/vault, then tick)
- none

## Needs Bryan (open ops actions, carried across runs)
- none

## Intentional second pass

Boundary status: NOT_READY | READY
Capture status: NOT_CAPTURED | CAPTURED | SKIPPED
Preparation id: <sha256-12 of plan+repo/revision set+final revision set, or "none">
Source path: <absolute path or "none">
Source fingerprint: <sha256 of the source file, or "none">
Dossier path: <absolute path or "none">
Prepared at: <timestamp or "not yet">
Captured at: <timestamp or "not yet">
Reason not ready: <active lanes · undispatched phases · missing merge · failed integration ·
                   required check missing or never ran · incomplete lane evidence · or "none">
Skip reason: <explicit user instruction and reason, or "none">

### Revisions (one row per participating repository)
| Repository | Feature base SHA | Final merged SHA | Expected PRs | All PRs in history? | Required CI | Local verification | Unknown/unresolved |
|---|---|---|---|---|---|---|---|
```

**Two independent facts, two fields.** Readiness and capture are orthogonal: a boundary can be
`NOT_READY` while capture has already happened (`NOT_READY` + `CAPTURED` is legal and useful), and a
`READY` boundary can sit uncaptured indefinitely. One enum could not express either.

**Ownership is split and enforced by convention:**

- **`/jeunr` writes** Boundary status, Preparation id, Source path, Source fingerprint, Prepared at,
  Reason not ready, and the Revisions table. It never writes capture fields.
- **`/jeunsp capture` writes only** Capture status, Dossier path, Captured at, and
  Skip reason — and only after confirming the source fingerprint matches what it read. It must not
  touch schedules, lanes, PR state, watch items, or any other dispatcher-owned field.
- All writes atomic (temp file beside the manifest, then `mv`).
- `CAPTURED` requires an **existing completion dossier** at Dossier path. `SKIPPED` requires an
  explicit user instruction, recorded in Skip reason. The dispatcher never chooses `SKIPPED`.

**Backward-compatible by absence.** A manifest without this section reads as Boundary `NOT_READY`
and Capture `NOT_CAPTURED` — that is every manifest written before it existed. **Never sweep active
manifests to add it**; write it only when the dispatcher is legitimately writing that manifest at a
gate. Legacy single-`Status:` values map **conservatively** — the old enum conflated the two facts, so
readiness is never inferred from a capture having happened: `NOT_READY`→(NOT_READY, NOT_CAPTURED),
`READY`→(READY, NOT_CAPTURED), `CAPTURED`→(**NOT_READY**, CAPTURED), `SKIPPED`→(NOT_READY, SKIPPED).
A legacy `CAPTURED` says a dossier exists; it says nothing about whether a gate ever passed, and
inventing `READY` from it would fabricate exactly the certification this split exists to protect.

Field rules, transitions, and the readiness test: `references/second-pass-handoff.md`.

**The Watch list outlives its lane.** A `👁 Watch once live` item whose only home is a merged lane's
notes file is an item nobody will ever read again — that is precisely how ~15 merged-and-deployed PRs
across earlier runs left nothing tracking what to keep an eye on. Rows stay until explicitly cleared,
including after the manifest goes `COMPLETE`; the completion summary reprints any uncleared row.

`Status` ∈ `pending | dispatched | resuming | PR #n | merged | stalled` — **a cache only; GitHub is
the truth.** `resuming` = the worktree was REUSED and may carry prior WIP.

## Port scheme

The two ports have **different provenance**. Conflating them is how a session ends up QA'ing another
tree.

- **Vite port — READ, never computed.** fork.sh already allocates a free port in **5174–5220** and
  writes `PORT`/`VITE_PORT` into `<worktree>/.env.development.local`
  (`~/.claude/skills/fork/SKILL.md:75–77`); claude-fork then reconciles duplicates against other
  worktrees' `.fork.meta`, rewrites that file, and prints `PORT_REASSIGNED=` (`claude-fork:102–127`).
  - **Primary source of truth — the env file:**
    ```bash
    sed -n 's/^PORT=//p' <WORKTREE_DIR>/.env.development.local | head -1
    ```
    It is the only source correct on **every** path: the `REUSED=1` path exits at `claude-fork:69`,
    *before* both fork.sh and the reconcile block, and prints **no port at all**.
  - **Fallback only:** the **last** `PORT=`/`PORT_REASSIGNED=` line in fork output. Taking the *first*
    `PORT=` is a bug — a reconciled fork prints `PORT=5174` then `PORT_REASSIGNED=5175`, and 5174
    belongs to someone else.
  - Never compute it. A computed `5180+N` lands inside fork.sh's own 5174–5220 range and collides.
  - **`PORT_UNRESOLVED=` in the output means the reconcile found nothing free.** The env file then
    holds a *known-colliding* port. Assign one by hand and say so in the preview — never dispatch on it.
  - **Verify, don't assume it worked.** After forking a whole run, read the env files back and confirm
    the ports are actually distinct **before** writing the batons:
    ```bash
    for w in <worktree dirs>; do printf '%s ' "$w"; sed -n 's/^PORT=//p' "$w/.env.development.local" | head -1; done
    ```
    Four consecutive runs shipped with every fork on 5174 because nobody read them back.
- **API port — computed:** phase N → **`3020 + N`**. No fork tooling covers it. Keyed by **phase
  number** (unique across the plan, so overlapping partial waves can never collide — a within-run
  index could).
- **Second ACTIVE plan in the same repo:** stagger its api ports to **`3120 + N`**.
- Generic repos: assign distinct ports if the repo runs dev servers; same provenance rule.

## Flow B — continue mode

1. **Locate the active manifest** (discovery above).
2. **Derive real state from GitHub**, per phase in the current run:
   ```bash
   gh pr list --repo <origin> --head <branch> --state all --json number,state,mergedAt
   ```
3. **All merged → integration gate.** With auto-merge on, a run can reach "all merged" **without
   Bryan having done anything** — so the gate is now the *first* place he sees what landed. Open it
   with the plan-progress full view (rendered per step 3's own bullet below, after the lane
   reports are folded); beneath it, in one line each, name any lane that merged while a gated
   sibling is still open. A lane's `Shipped, one line` is what fills that lane's ROW — do not
   also reprint the set of them as prose. Never dispatch the next run straight through a
   fully-automatic gate without showing that summary first.
   - **Fallback path only:** delete the just-completed run's `jeunr-<slug>-run<R>.yaml` (dead configs
     pollute Warp's picker) and tell Bryan he can close those lanes' tabs.
   - `git fetch`; re-check freshness against fresh `origin/main` — a parallel session may have shipped
     overlapping work, so re-verify the next run's phases still make sense.
   - **Read each lane's `LANE REPORT` first** — the top block of every `notes-<lane>.md`. It is the
     briefing; the rest of the file is backup you read only when a field raises a question. Then fold
     it, field by field, into the manifest:
     - `Contract changes` → **Frozen contracts** + the Contract changes log. If a change affects a
       downstream phase's frozen shape, update it and **say so** in the next schedule preview.
     - `Next wave must know` → into the affected downstream batons, verbatim.
     - `👁 Watch once live` → a new row in the manifest's **Watch list (live)**.
     - `🏦 Banked` → **Banked**, and surface it to Bryan for memory/vault capture in the gate report.
     - `Scope deviations` → check it against the next run's collision map before assigning waves.
     - `Needs Bryan` → **Needs Bryan**, and repeat it in the gate report every run until it clears.
   - **A merged lane with no LANE REPORT is a gate failure, not a formatting nit.** Say so, and ask
     that lane's tab (if still open) to write it rather than reconstructing it from the diff.
   - **Verify v2 evidence completeness now, while the lane is still reachable.** A v2 report missing
     its evidence fields is the same class of gate failure as a missing report — ask the lane. A
     legacy or v1 report is NOT a failure: record its missing fields as `Unknown` and move on.
     Never reconstruct optimistic evidence from prose, and never rewrite an old report.
     Compilation happens once, at the final gate — not here.
   - **Render the plan-progress full view now — after folding every lane report, BEFORE the next
     run's starter blocks.** Bryan's literal ask, and the second of the two full-view anchors.
     Statuses come from step 2's `gh` read (current run only; earlier runs come from the manifest's
     `Obligations` column), then through the **merged-PR demotion rule**
     (`~/.claude/skills/jeunp/references/plan-progress.md` rule 4) — a merged PR is where a status
     starts, never where it ends.
   - Generate the next run: fork worktrees, write batons (contracts as amended), print starter blocks
     (fallback path also auto-opens the tabs — see "Auto-opening tabs" above). Same approval gate if
     anything material changed. **Paste blocks stay last in the message; the render goes above them.**
   - **Next-run batons are never pre-written.** A baton written before its run opens is drift: it
     encodes contracts that the integration gate may have just changed.
4. **Partially merged → offer a partial wave:** dispatch only next-run phases whose dependencies are
   **ALL merged** AND whose file scope **does not overlap any still-running phase**. Name what is
   blocked and why.
5. **A phase stalled/failed** → report it; offer re-dispatch (fresh baton into the same
   worktree/branch) or re-planning that phase. Downstream dependents stay blocked-listed.
   **Re-dispatch runs the claim-liveness probe on the target worktree FIRST** — a stalled phase very
   often means the tab is still open, and writing a baton into a tree a live session owns is exactly
   the corruption tree-guard exists to prevent:
   **Tri-state — `UNKNOWN` is not `FREE`** (rationale: `references/second-pass-handoff.md` §8):
   ```bash
   W=<worktree>
   GITDIR=$(git -C "$W" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo UNKNOWN; exit; }
   REG="$GITDIR/claude-tree-claims"
   [ -d "$REG" ] || { echo UNKNOWN; exit; }        # no registry at all — NOT proof of absence
   KEY=$(printf '%s' "$W" | shasum | cut -c1-12); F="$REG/$KEY.json"
   [ -f "$F" ] || { echo FREE; exit; }             # registry readable, this tree unclaimed
   PID=$(jq -r '.pid // empty' "$F" 2>/dev/null) || { echo UNKNOWN; exit; }
   case "$PID" in ''|*[!0-9]*) echo UNKNOWN; exit ;; esac
   [ "$PID" -gt 1 ] && kill -0 "$PID" 2>/dev/null && echo CLAIMED || echo FREE
   ```
   **`CLAIMED` *or* `UNKNOWN` both block the write.** `CLAIMED` → tell Bryan to close that tab.
   `UNKNOWN` → say what you could not read, and stop: a mistyped path, a moved worktree and an
   empty registry all look exactly like "nobody is there." Only an authoritative `FREE` permits
   writing a baton. Never write a baton under a live session; never work around the claim.
6. **All runs merged** → **the final combined integration gate, then implementation-wave
   completion.** This is the integration boundary, not proof that the whole original plan closed.

   **Box override:** perform 6a and 6d, then follow Box mode's final-marker order. Skip 6b, 6c,
   and 6e: the bridge starts fresh `/jeunc` and `/jeunsp` sessions and carries their state to the
   phone. The manual source/capture path below remains the off-box fallback only.

   **a. Final combined gate** — establishes the final revision set and whether evidence is
   complete. It does NOT audit claims. Full step list and the readiness test:
   `references/second-pass-handoff.md`.

   **Run it per participating repository, not once over "the repo."** A wave may carry a sibling-repo
   lane, so the boundary is **the complete revision set across every repository in the plan**. For
   each: fetch → resolve that repository's exact final SHA → confirm its expected PRs are in **its
   own** history → required CI and its actual outcome → local verification performed → unresolved or
   unknown checks. **Never check a sibling repository's PR against the primary repository's
   history** — it will not be there, and reading that as a failure (or waving it through) are both
   wrong. Then, once across the plan: no undispatched implementation phase → no live lane ownership claim → read
   every lane report → reconcile contract changes and scope deviations → run only already-approved,
   safe, local combined checks → record exact commands and outcomes. **Missing CI, skipped checks,
   manual validation and live/provider tests are Unknown or open — never green.**

   **b. Write the whole-feature source**, atomically and private:
   `~/.claude/runs/<slug>/second-pass-source-<preparation-id>.md`, with `second-pass-source.md` pointing at the current one (template and supersede rule in the reference). It folds every lane's
   evidence while **preserving epistemic status** — a lane claim stays `Claimed`, a passing command
   is `Test-run`, a human observation is `Human-observed`, absence is `Unknown`, a scope decision is
   `Deferred`. **Never upgrade a lane self-report into a confirmed guarantee.** This is source
   material, not a dossier and not an audit.

   **Preparation is keyed to an identity, so a retry cannot corrupt it.** Derive
   `Preparation id` = sha256(plan fingerprint + repository/revision set + final merged revision
   set), first 12 chars. One source artifact per identity:

   - An identical **validated** source already exists for this identity → **reuse it, do not
     rewrite.** Re-print the command and move on.
   - The final revision set changed → **new identity, new source.** Mark the older one superseded;
     **never silently overwrite evidence describing a different final revision.**
   - Record the source's SHA-256 in the manifest's `Source fingerprint`.

   **The source is written whether or not the gate passed** — a blocked gate's evidence is what
   makes the blockage legible. Only the status below is conditional.

   **c. Set `Boundary status: READY`** — **only** if the gate passed in **every** participating
   repository. A required check that failed, is missing, was skipped, or never ran keeps it
   `NOT_READY` with the reason recorded. Not-passing and never-ran are the same answer. Leave the
   capture fields alone; they are not yours.

   **d. Implementation-wave summary** as before — **the plan-progress full view first** (same rules
   as the integration gate; if this summary shares a message with the last run's gate render, print
   it ONCE, not twice) — then PRs, what shipped per phase from `Shipped, one line`,
   **reprint every uncleared Watch list row and every open `Needs Bryan` item** (they must survive
   into the capture source too), mark the manifest `COMPLETE`, delete any remaining
   `jeunr-<slug>-run*.yaml` configs (fallback path), suggest `/cleanup-update` for the worktrees.
   `COMPLETE` closes the dispatch loop only—not the original plan, the second pass, or the watch
   list. Lead the human-facing output with `Implementation wave complete → Closeout is next`.

   **e. Print one next step per preparation identity.**

   **Gate passed (`READY`)** — one paste-ready block, per the Paste-block output rule: fenced, labelled,
   and the LAST thing in the message, so Bryan can scroll to the bottom and paste it into a fresh tab.
   **It starts with `cd` into the repo's MAIN CHECKOUT** (the manifest's `Repo:` value) — `/jeunsp`
   reads the merged PRs and the repo, so a block that assumes the right cwd is a block that fails in a
   new tab:

   ```text
   cd <repo main checkout> && claude '/jeunsp capture "<feature name>" --source "<absolute second-pass-source.md>" --next audit-plan'
   ```

   Then, as plain text beneath the block (NOT inside it — it is prose, not arguments):

   ```text
   Whole-feature boundary at <final revision set>. Also read the plan, manifest, lane reports, and merged PRs.
   ```

   **Quote the `/jeunsp …` argument in SINGLE quotes** so the inner `"<feature name>"` and
   `"<path>"` survive the shell verbatim. If a feature name or path contains an apostrophe, fall back
   to double quotes outside and escape the inner ones — do not hand over a block that will not parse.

   Emit `--next auto` **only** if Bryan asked for the unattended path for this feature. Default
   `audit-plan`.

   **Gate blocked (`NOT_READY`)** — the source exists and capture is still worth running, but the
   line must never certify a boundary the gate refused, and must never offer the unattended path:

   State the refusal as plain text FIRST, then the same shape of paste block:

   ```text
   NOT READY — <reason>. The source is written; the boundary is NOT certified.
   ```

   ```text
   cd <repo main checkout> && claude '/jeunsp capture "<feature name>" --source "<absolute second-pass-source.md>" --next audit-plan'
   ```

   ```text
   Final revision set <…>; treat readiness as unestablished.
   ```

   **The refusal must never ride inside the paste block** — a line of prose pasted as a shell command
   is either a syntax error or, worse, silently swallowed as part of the prompt.

   Never print the `READY` wording over a blocked gate, and **never emit `--next auto` for a
   `NOT_READY` boundary.** "This is the whole-feature boundary" is a claim the gate just declined to
   make.

   **Replay-safe, not exactly-once.** The *artifact* is one-per-preparation-identity and that is
   enforceable. The *printed line* is not: a crash between writing the source and printing, or
   between printing and Bryan reading, can lose or repeat it. Re-running continue mode after a
   crash is safe and expected — it will find the validated source, reuse it, and print again. Say
   "replay-safe"; never claim the print happened exactly once.

   `/jeunsp` is `disable-model-invocation: true` — the dispatcher **cannot** invoke it and must not
   try. **Do not start a nested Claude Code process**: do not run the block, do not background it, do
   not wrap it in a Bash call. You PRINT it; Bryan pastes it.

   **The `cd … && claude '…'` block is the deliverable, and printing it is not invoking it**
   (Bryan's instruction, 2026-08-18, superseding an earlier rule here that forbade the launcher shape
   outright). That earlier rule conflated two different things — the dispatcher *starting* a nested
   process, which is still forbidden, and the dispatcher *handing Bryan a block he runs*, which is the
   same proven shape every lane starter block already uses. A bare `/jeunsp …` line is not pasteable
   into a fresh tab: it assumes a cwd the new tab does not have.

   Printing the line does **not** make the status `CAPTURED`. `CAPTURED` requires proof a completion
   dossier was actually written.

   **The dispatcher never performs the audit.** It never declares it passed, predicts findings,
   marks a product claim Confirmed, selects findings for implementation, or writes the improvement
   plan. It establishes the boundary and stops.

**The dispatcher never calls `gh pr merge`** — it never chains check-and-merge (verify mergeable as
its own step), and **never auto-deletes worktrees**. It only *verifies* merged state before
dispatching the next run.

**Say it that precisely, because "never merges" is not true in effect.** Under the Layer-1 setup
this skill recommends (`strict:true` + auto-merge armed), the dispatcher's standing auto-rebase
(`update-branch`, below) writes to the PR head, re-triggers CI, and green CI fires the merge. The
dispatcher does not merge; it performs the act that causes the merge, with no human in that loop.
That is a deliberate, Bryan-approved policy — but do not describe it as hands-off.

**Lanes DO merge — that is the default.** Bryan overrode a blanket "NEVER merge" in every run to
date by telling lanes to merge their own PRs when green, so lane self-merge (arm auto-merge, then
stop — the Spawn-mode rule) is now the documented default rather than a rule everyone breaks. A rule that is always broken teaches lanes the baton is
negotiable, which is corrosive to its load-bearing rules.

**🛑 EXCEPTION THAT NOW OUTRANKS THE DEFAULT: A REPO WITH A MERGE OPERATOR HOLDING
AUTHORITY. LANES DO NOT ARM THERE — THEY OPEN THE PR AND STOP.** (Bryan's ruling, 2026-08-28.)

**Live instance: `Flowhighlevel/nobuu` since 2026-08-28T09:31:15Z**, when PR #904 handed merge
authority to the Sunrise PR operator. Its own body states the contract: *"Sunrise alone owns every
subsequent branch update, ordering decision, and merge. Do not arm auto-merge or manually merge
it."*

**Why arming there is worse than useless, mechanically.** Sunrise's lifecycle
(`app/server/sunrise-global-lifecycle.mjs`) carries `modify_repository_settings` in
`SUNRISE_LIFECYCLE_ACTIONS` and `allow_auto_merge` in `REPOSITORY_SETTING_KEYS`. It flips that
setting on to act and restores it to `false` afterwards — and **setting a repository's
`allow_auto_merge` to false disarms auto-merge on EVERY open PR in that repository, in one call.**
So a lane's arm survives only until Sunrise's next cycle, at an unchanged head, with no push and no
`synchronize`.

**How to recognise it, so nobody investigates it a second time.** Measured on hikari Run 6:
`auto_merge_disabled` on #908 at 10:12:53Z, #907 at 10:12:59Z, #906 at 10:13:04Z — **an 11-second
spread across three unrelated PRs**, actor `bryan-flowhighlevel` (the token), `User` type. A
per-PR cause cannot produce that; a repo-wide setting toggle is the only thing that can. #908's
lane then armed five times against it and Sunrise merged the PR itself with no arm standing.
**A tight cluster of disarms across unrelated PRs is a repo-setting toggle, not a rogue session
and not a freshen drop.**

**What the dispatcher does in such a repo:**
- Write `MERGE: gated — open the PR and STOP. <operator> owns the merge on this repo.` into every
  baton. Never `MERGE: auto`.
- Do **not** treat a null `autoMergeRequest` as a stall, and do **not** re-arm. The
  "null after you armed it means a freshen dropped it" rule in Spawn mode **does not apply here**;
  a merge operator is the likelier cause and re-arming just feeds the churn.
- Still own the freshen watch and still report merge state — the operator merges, the dispatcher
  observes.
- **Detect it before dispatch, cheaply:** if the repo has a merge operator, or if a recent PR shows
  disarms clustered within seconds across unrelated PRs, gate every lane.

**Everything below still governs repos with no merge operator**, which is the ordinary case.

**Default baton instruction: the arm-report-stop rule from Spawn mode above, verbatim** (the baton
template already carries it). Prefer GitHub's native auto-merge so nobody sits in a polling loop:

```bash
gh pr merge <N> --squash --auto --delete-branch    # merges itself the moment checks pass
```

**`--auto` requires `allowAutoMerge`, and with it OFF the command does NOT fail safely — it
degrades to an IMMEDIATE MERGE at rc=0.** Do not rely on it erroring out. **Check `autoMergeAllowed`
BEFORE calling merge, never after** — verifying `autoMergeRequest` afterwards tells you what
happened, not what was safe, and by then a PR with zero green checks may already be on `main`. Both
`Flowhighlevel/claude-skills` and `Flowhighlevel/flowhighlevel` were OFF as of 2026-07-20. Check
once per repo, and fall back to watch-then-merge:

```bash
gh repo view --json autoMergeAllowed -q .autoMergeAllowed     # false → --auto will fail
gh pr checks <N> --watch && gh pr merge <N> --squash --delete-branch
```

**A lane merges only when ALL of these hold. Any one fails → do not merge, say why, stop:**

1. **It is your OWN PR.** Never a sibling's, ever. This was never negotiable.
2. **The merge-time preflight found no overlap** with any open sibling PR (script below). This
   checks the *actual* diff, not the predicted map.
3. **Checks actually ran and passed.** ⚠️ **Zero checks configured is NOT green.** A repo with no CI
   (the skills repo has no `.github/workflows` at all) reports "nothing failing", which is not the
   same as "verified". No checks → the lane stops and asks; it does not merge on a technicality.
4. **`mergeable` is clean** — no conflicts against fresh `origin/main`. Never force, never
   `--admin`, never merge a PR whose base has drifted underneath it.
5. **`/jeun` came back APPROVE or FIX-with-fixes-applied.** A BLOCK verdict, or any unresolved
   confirmed critical/high, forbids merging regardless of CI.
6. **The lane is not merge-gated** (below).

**Merge-gated lanes — the dispatcher decides this at dispatch, not the lane.** Mark a lane
`MERGE: gated (Bryan merges)` in its baton when auto-merging it could break `main` in a way CI on
*its own* PR cannot see:

- **Any lane in a run that partitions a shared or near-ratchet-cap file.** This is the concrete
  hazard: two lanes each add a "harmless" 20 lines to a 780-line file, both PRs are individually
  green, both auto-merge, and `main` lands at 820 and breaks for everyone. CI on each PR tests its
  own tree, never the combined result.
- The schema/migration owner, and any lane a downstream phase's frozen contract depends on.
- A lane whose `/jeun` surfaced anything Bryan should see before it lands.

**Never leave both instructions in one baton.** A baton says *either* the auto-merge line *or*
`MERGE: gated` — never a `NEVER merge` line alongside a merge instruction.

### Making the collision map non-load-bearing

The collision map is a **prediction** — which files a lane *will* touch, written before it has
written any code. Predictions of that kind are wrong sometimes and always will be: a lane discovers
a helper it must edit, a plan under-specifies, a lane deviates and says so afterwards. **So the fix
is not a better predictor. It is to stop letting the prediction be the thing that keeps `main`
green.** Three layers, in order of how much you should trust them:

**Layer 1 — the repo enforces it (trust this one).** Turn on *Require branches to be up to date
before merging* (`strict: true`) alongside the required checks. Then lane B physically cannot merge
a tree that was never tested against lane A's merged result: once A lands, B is out of date, GitHub
forces it to update, CI re-runs on the **combined** tree, and a ratchet or test failure blocks the
auto-merge by itself. This converts "two PRs that are green apart and broken together" from a
prediction problem into an impossibility.

```bash
gh api repos/<owner>/<repo>/branches/main/protection --jq '{strict:.required_status_checks.strict, contexts:.required_status_checks.contexts}'
```

`strict:false` with auto-merge on is the dangerous combination — **verify this before dispatching a
wave with `MERGE: auto`**, and if it is false, either turn it on or gate every lane that shares a
file. **`Flowhighlevel/flowhighlevel` was configured for this on 2026-07-20**: `strict:true` with
`Client (test)`, `Server (test)`, `Nexus (test)`, `File size (ratchet)`, `Read scoping (ratchet)`
required, and `allow_auto_merge:true`. `enforce_admins` is on, so the rule binds Bryan too —
everyone updates a branch before merging it now, not just lanes.
**`Flowhighlevel/claude-skills` has no CI at all**, so it cannot support `MERGE: auto`: gate every
lane there.
*Cost, stated honestly:* `strict:true` serializes merges — each merge invalidates the other open PRs
and forces a re-run. That is slower, and it is the price of the guarantee. A merge queue batches
this if the plan supports it.

**Layer 2 — the lane checks reality before merging (mechanical, no prediction).** At merge time the
actual diff exists, so the lane compares *its own real files* against *every sibling's real files*
instead of trusting the map. Run this before merging; any output means **do not merge — report it**:

```bash
# my PR's real files vs every other open PR in this run
gh pr diff <MY_PR> --name-only | sort -u > /tmp/mine.txt
for p in $(gh pr list --state open --json number -q '.[].number'); do
  [ "$p" = "<MY_PR>" ] && continue
  ov=$(gh pr diff "$p" --name-only | sort -u | comm -12 - /tmp/mine.txt)
  [ -n "$ov" ] && printf 'OVERLAP with #%s:\n%s\n' "$p" "$ov"
done
```

**Layer 3 — the dispatcher's map, deliberately demoted.** It is still worth building: it produces
good waves, sane ownership, and honest previews. But it is now a **scheduling heuristic, not a
safety guarantee.** Never let a wave's safety rest on it alone — that is what Layers 1 and 2 are
for. When Layer 1 is unavailable (no CI, no protection), gating is not optional: **a repo with no
required checks cannot support `MERGE: auto` at all.**

`gh pr merge` can exit **non-zero with a cosmetic error** when the main checkout has `main` checked
out (`fatal: 'main' is already used by worktree`). **The merge already succeeded server-side**;
what silently didn't run is `--delete-branch`. Confirm with `gh pr view --json state,mergedAt` before
treating that exit code as a failure, and delete the branch separately.

## FlowAgentOS addendum (repo landmines baked into every baton)

- **Prisma:** schema/migrations owned by ONE phase per plan; everyone else — `prisma migrate` is
  forbidden, and never `prisma format`.
- **Locale JSON:** keys only under your phase's namespace.
- **New top-level routes** need `RESERVED_TOP_PATHS`.
- **Vite proxy** must point at your own api port (stale proxy = QA'ing another tree).
- **File-size ratchet:** run checks from the repo root.
- **Pre-commit runs lint-staged;** stage explicit file lists, never `git add -A`.
- **Shared backends:** worktrees share `DATABASE_URL` and friends — no seeds, no migrations, no
  destructive fixtures, no webhook tests, no deploys.

## v1 non-goals (deliberate)

- ~~No auto-opening terminal tabs — paste blocks are the interface.~~ **Superseded
  2026-08-01, Bryan's instruction:** spawn mode (its own section above) is the default;
  paste blocks are the fallback interface. **Further superseded 2026-08-03 (WS-A):** the
  fallback path itself now auto-opens real Warp tabs via `jeunr-launch` — see
  "Auto-opening tabs" — so paste blocks are belt-and-suspenders, not the only door in.
- No live status dashboard — GitHub PR state is the status.
- ~~No cross-session messaging mid-run — start-time contract + notes files cover it.~~
  **Superseded by spawn mode:** milestone SendMessages and dispatcher relays exist; relayed
  items follow the accept/reject-ack rule in the dispatcher's merge-watch section above.
- **The dispatcher still never merges** — but lanes now auto-merge their own PRs on green by default
  (see Flow B). This reverses the original v1 non-goal, deliberately, at Bryan's instruction: he
  overrode the blanket "NEVER merge" in every run, so the rule was fiction. What remains absolute:
  no lane touches a sibling's PR, and a **merge-gated** lane opens its PR and stops.

## Failure smells

- **A dispatch message that opens with prose instead of `dispatched: <lane-slug>`** → the one fact
  Bryan wanted (what is running, what can he point at) is buried under reasoning he did not ask
  for. Happened for an entire four-run plan before he asked for it by name.
- **A dispatch message with no plan-progress render at all** → plan-progress rule 6 says every
  message printing a starter block renders first. Skipping it is the single most common way a
  plan's non-code obligations quietly vanish: nobody sees the `⏸` rows, so nobody does them.
- **A render whose `P-nnn` ids were invented while `<plan>.ledger.json` sat beside the plan file**
  → rule 9 says derive the path before concluding there is no ledger. Invented ids renumber
  between turns, so the render stops being a thing Bryan can track against.
- **A render using glyphs or a legend recalled from memory or copied off a screenshot** → the four
  marks and the footer sentence are fixed in `plan-progress.md`, and `contract-test.py` asserts
  the footer verbatim. Read the spec.
- **The dispatcher explaining a phase's design in the dispatch message** → that is baton content,
  written for a model. The dispatch message is read on a phone.

- A baton whose Parallel contract lists no sibling files → ownership analysis was skipped.
- Two batons in one run naming the same file → dispatch bug; stop before pasting.
- Pre-written batons for run N+1 sitting around while run N is still open → drift.
- The dispatcher "helpfully" starting to implement a phase → it's a dispatcher; stop.
- A schedule preview with no stated reason for any grouping → the analysis was vibes.
- A baton whose ports were **invented rather than read from the worktree** → the env file is the
  truth; a computed vite port collides with fork.sh's own 5174–5220 range.
- A baton whose `## Plan section` is a **pointer to another document** → the session will hunt for
  context; inline the referenced text instead.
- A phase in a wave that **produces no diff** → it was an action item, not a phase; it should never
  have passed the dispatchability filter.
- **A lane that merged without a LANE REPORT** → the integration gate is now reconstructing the
  lane's intent from the diff, which is the exact guesswork the report exists to delete. Auto-merge
  makes this worse, not better: the PR closes itself, so the report is the *only* trace left.
- **A lane that auto-merged on a PR with zero checks** → "nothing failing" was read as "green". In a
  repo with no CI, every lane must be gated.
- **Two lanes sharing a near-cap file, both set to auto-merge** → dispatch bug; gate them. Their PRs
  are green individually and break `main` together.
- **`MERGE: auto` dispatched into a repo with `strict:false`** → the safety of the wave is resting
  entirely on the dispatcher's prediction being complete, which is exactly the thing that cannot be
  guaranteed. Turn on require-up-to-date, or gate.
- **A schedule preview that presents the collision map as a safety argument** ("these can't collide,
  so auto-merge is safe") → it is a scheduling heuristic. Cite the protection settings instead.
- A run that merged and deployed with an **empty Watch list across every lane** → plausible once,
  suspicious twice; nobody ships four lanes with nothing worth an eye.
- **A spawned lane idle with an unarmed PR or missing LANE REPORT** → the idle-audit was
  skipped. Idle ≠ done; resume the lane with the exact remaining steps.
- **Paste blocks handed out for worktrees with live spawned lanes** → two sessions, one
  tree — the exact collision tree-guard exists to prevent.
- **A baton telling a spawned lane to "monitor CI"** → it will idle instead; the sequence
  is arm auto-merge → write report → stop.
- **A lane that ran a second pass, or a second-pass line printed per wave** → the boundary is the
  whole feature, once, at the end. A lane saw one phase; a wave saw one slice.
- **A dispatcher final answer that says “complete” without “implementation wave” and the named
  Closeout next step** → it just converted a lane milestone into a whole-plan claim. Fix the report
  before emitting the terminal marker.
- **A second-pass source whose evidence is all `Test-run` and no `Unknown`** → statuses were
  upgraded on the way in. Real runs have gaps; a source with none is a source that flattened them.
- **`READY` set while a required check is missing rather than passing** → missing CI was read as
  green. Missing is `Unknown`, and `Unknown` is not readiness.
- **A final `/jeunsp` next step printed as a bare line instead of a `cd … && claude '…'` block** → it
  is not pasteable into a fresh tab, because it assumes a cwd that tab does not have. Same defect as a
  lane starter block without its `cd`.
- **Prose inside the paste block** (a NOT-READY reason, a revision-set note) → pasted as a shell
  command it is a syntax error at best and silently swallowed into the prompt at worst. Prose goes
  above or below the fence, never inside it.
- **A baton missing its `SECOND_PASS:` line after a context-low refresh** → the survival text was
  not carried verbatim. It defaults to `defer`, so nothing breaks — but the next refresh drops
  something load-bearing the same way.
