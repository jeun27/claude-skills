# /jeunr — Design Spec

**Date:** 2026-07-15 · **Status:** approved design, pre-implementation
**Deliverable:** `~/.claude/skills/jeunr/SKILL.md` (self-contained, inline templates)

> **⚠️ Historical record — `SKILL.md` is the truth.** This is the design as approved on
> 2026-07-15, kept unedited on purpose. Four real runs since then contradicted parts of it;
> those were corrected in `SKILL.md` and deliberately **not** back-edited here. Where the two
> disagree, `SKILL.md` wins. Superseded as of 2026-07-20:
> - **Notes files** are `notes-<lane>.md`, not `notes-p<N>.md` (phase numbers stopped matching
>   lanes by Run 1), and they now open with a mandatory **LANE REPORT** block for the dispatcher.
> - **"≤3 phases per run"** — ran 6/5/5/5 with no harm; the real constraint is file disjointness
>   plus schema ownership, and the count is a review-attention guideline, not a safety cap.
> - **"NEVER merge"** — overridden by Bryan every run; there is now a documented delegated-merge path.
> - **Port scheme** — the reconcile step described here never fired in practice: fork.sh's
>   5174–5220 window is exhausted in long-lived repos, and `claude-fork` failed *silently* on
>   exhaustion. Fixed in `claude-fork` (searches to 5320, prints `PORT_UNRESOLVED=`).

## Purpose

`/jeunr` is the dispatcher between planning and implementing. It takes a phased plan
(from `/jeunp` or `plan-a-feature`), figures out which phases are independent of each
other, groups them into **runs** (waves) of parallel Claude Code sessions, and hands
Bryan one paste block per terminal tab. Runs execute sequentially with an integration
gate between them. Each parallel session starts from — and survives on — its own
phase-scoped `/session-handoff` baton.

Family: `/jeunp` plans it → `/jeunr` runs it in waves → each session is a `/jeuni`-style
implementation lane → `/jeun` reviews inside each lane.

**Batons ride sanctioned channels** (A8 — the design's riskiest assumption, deliberately kept
visible). A baton's authority is borrowed, not inherent: it binds the phase session only because
`/jeuni` step 2 explicitly honors "any mission header / guardrails inside the handoff"
(`~/.claude/skills/jeuni/SKILL.md:11`). So a baton must never *silently contradict* a lane skill's
hard rule — it either aligns with that rule, or overrides it EXPLICITLY in the baton text, naming
what it overrides and why. A baton that quietly disagrees with the skill reading it loses.

## Vocabulary

| Term | Meaning |
|---|---|
| Plan | The phased plan file (input, read-only to this skill) |
| Phase | One shippable slice of the plan; executes in exactly one session lane |
| Run (wave) | A set of phases dispatched simultaneously, one session each. Runs are sequential: Run 1 → integrate → Run 2 → … |
| Baton | `<worktree>/.claude/handoff.md` — the phase's session-handoff file; the session's whole starting context and its survival file across `/clear` |
| Dispatcher session | The session where Bryan invokes `/jeunr`; schedules, forks worktrees, writes batons |
| Phase session | A tab Bryan opens and pastes a starter block into; implements one phase |
| Manifest | `~/.claude/runs/<slug>/manifest.md` — the dispatcher's state file, outside any repo |

## When to use / when to refuse

Use for plans with **≥2 phases that are independent of each other** somewhere in the
graph, typically 5–10 phases total, multi-day scope.

The skill must refuse honestly:
- **Fully sequential plan** (no two phases independent) → say "this plan is sequential;
  `/jeunr` adds nothing — run `/jeuni` phase by phase" and stop.
- **>12 phases** → "split the plan first" (two smaller plans, two jeunr cycles).
- **Trivial plan** (≤2 phases) → just do it in one or two normal sessions.

Cost honesty, stated at schedule time: parallel doesn't shrink the work, it shrinks the
calendar — roughly N× tokens for 2–3× wall-clock, plus Bryan's attention at each merge
gate.

## Invocation modes

1. **`/jeunr <plan-file>`** (or plan pasted inline) — first invocation: schedule + dispatch Run 1.
   **A pasted plan is persisted before anything else** (A6): write it verbatim to
   `~/.claude/runs/<slug>/plan.md`, and from that moment that path is the canonical "Plan:" in the
   manifest, in every baton, and in every starter block. A plan that exists only in the dispatcher's
   context cannot be read by the phase sessions that need it.
2. **`/jeunr`** (no args) — continue mode: check current run, integrate, dispatch next run.
3. Manifest discovery in continue mode (A7a): manifests record the repo's **main-checkout** path.
   Resolve the current repo's main checkout with `dirname "$(git rev-parse --git-common-dir)"` and
   match THAT against manifests — cwd is frequently a worktree, and a raw cwd/toplevel match would
   miss every manifest when invoked from one. If more than one manifest is ACTIVE for this repo, ask which.

## State model

- **Manifest** `~/.claude/runs/<slug>/manifest.md` — written **only by the dispatcher**.
  Lives outside every repo on purpose: tree-guard never fights it, and it survives
  worktree cleanup. Records: plan path + content hash at schedule time, repo path,
  schedule, phase table (branch, worktree, status), frozen contracts, hotspot owners,
  folded-in contract changes.
  **Record actuals, never intentions** (A4): the branch and worktree go in **exactly as parsed from
  claude-fork's output** (it silently suffixes a colliding slug `-2`, `-3`, … — `claude-fork:61–76`,
  so the name you asked for is not always the name you got); the vite port goes in **as read from the
  worktree's `.env.development.local`**; the api port is the computed value. Anything the dispatcher
  assumed rather than observed is a bug waiting for the first collision.
- **Notes files** `~/.claude/runs/<slug>/notes-p<N>.md` — written only by phase session N
  (one writer per file, no races). Used for: PR number, "frozen shape X is wrong because Y",
  anything the integration gate must know.
- **GitHub is status truth.** The manifest's status column is a cache; continue mode
  derives real state from `gh pr list --head <branch>` / merged state.
- **The plan file is never modified.** (A pasted plan's persisted copy at
  `~/.claude/runs/<slug>/plan.md` *is* the plan file from then on — written once, then read-only.)

### Manifest template (A5)

```markdown
# jeunr — <plan-slug>
Plan: <abs path> (sha256 <first 12 chars> at schedule time)
Repo: <abs main-checkout path>
Created: <date> · Status: ACTIVE | COMPLETE

## Schedule
Run 1: P1, P3, P5 — <one-line reason this grouping is safe>
Run 2: P2 (needs P1's <thing>), P4 (needs P3's <thing>)

## Phases
| Phase | Run | Branch | Worktree | Vite port | API port | Status | PR |
|---|---|---|---|---|---|---|---|

## Frozen contracts
- <shape>: owner P<i> → consumers P<j> — <definition or plan §ref>

## Hotspot owners
- prisma/schema.prisma + migrations: P<i> ONLY (whole plan)

## Contract changes (folded from notes-p*.md at integration gates)
- none
```

**Status** ∈ `pending | dispatched | resuming | PR #n | merged | stalled` — a cache only; GitHub stays
the truth. `resuming` means the worktree was REUSED and may carry a prior attempt's WIP.

## Flow A — first invocation (schedule + dispatch Run 1)

1. **Parse phases** from the plan. Accepts `/jeunp`/fable-plan format and `plan-a-feature`
   format; anything with recognizable "Phase N" sections works.
2. **Build the dependency map** — phase B needs phase A's output (API, schema field,
   component, helper). Source: the plan text.
3. **Build the collision map** — per phase, the files/directories it will create or edit.
   If the plan lacks explicit file scope, the dispatcher does a quick repo-grounded pass
   (grep/glob the areas each phase names) and writes the inferred ownership into the
   schedule preview. **Ownership must be explicit before dispatch, never implicit.**
4. **Apply hotspot rules** (shared files that murder parallel merges):
   - `schema.prisma` + migrations: **exactly one phase in the whole plan** may touch
     them, scheduled as early as possible. All other phases build on its merged schema.
   - Append-heavy shared files (locale JSON, route registries, nav): one owner per run,
     OR namespace-partitioned edits, OR the edit is deferred to the integration gate.
   - Two phases needing the same hotspot in the same way → different runs.
5. **Wave assignment**: topological levels from the dependency map, constrained by the
   collision map, then balanced:
   - ≤3 phases per run (default cap; more = merge-review burden explodes).
   - Aim 2–5 runs.
   - Front-load risky/unknown-heavy phases (they reshape later runs' plans).
   - Balance phase sizes within a run — the run ends when its slowest phase does.
6. **Present the schedule** in plain language with reasons ("P3 can't join Run 1: it
   edits the same routes file as P1"), including per-phase file ownership and the frozen
   contracts. **Approval gate — nothing is created until Bryan says go.**
7. **On go, for each phase in Run 1** (worktrees are created per-run at dispatch time,
   never in advance — later runs must fork off *fresh* origin/main). **This order is load-bearing
   (A1): fork → derive ports → write baton.** The baton *contains* the ports, so deriving them after
   writing it is unfillable.
   - `bash ~/.claude/bin/claude-fork <plan-slug>-p<N>` → worktree + branch off origin/main.
     **Parse `WORKTREE_DIR=` and `BRANCH=` from its output — never assume the names** (silent slug
     suffixing, `claude-fork:61–76`). `REUSED=1` in the output means an existing worktree was reused:
     it is *resuming*, not fresh, and may carry a prior attempt's WIP — say so in the preview.
   - **Derive ports** (see Port scheme) — now, while the worktree exists and before the baton.
   - Write the baton to `<worktree>/.claude/handoff.md` and git-exclude it:
     `git check-ignore -q .claude/handoff.md || echo ".claude/handoff.md" >> "$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"`
8. **Write the manifest**, print one starter block per tab, stop. Dispatching means stop —
   the dispatcher never starts implementing a phase itself.

## Baton template (phase-scoped session-handoff)

Mode-2 session-handoff format plus one new section, **Parallel contract**:

```markdown
Plan: <plan-slug> — Run <R> of <total> | Phase <N> of <total>
Manifest: ~/.claude/runs/<slug>/manifest.md
Branch: <branch> in <worktree absolute path>
Written: <date>

# Phase <N> — <title>

## Mission
<2–3 sentences: what this phase ships; what "done" looks like, testable.>

## Your scope — files you own
<explicit file/dir list from the approved schedule>

## Parallel contract
- Running RIGHT NOW in other sessions: Phase <A> (owns <paths>), Phase <B> (owns <paths>).
- DO NOT touch their files, or these hotspots owned elsewhere: <list>.
- Frozen shapes (build against these exactly, never change them): <API/type contracts>.
- If a frozen shape turns out wrong: write it to ~/.claude/runs/<slug>/notes-p<N>.md,
  stub locally, keep moving. The integration gate reconciles — never change it unilaterally.
- Landmines: <repo-specific — see FlowAgentOS addendum>.
- Your ports: vite <port>, api <port>. Point the vite proxy at YOUR api port.

## Plan section (inlined)
<this phase's full text from the plan — the session never hunts for context>

## Key files
- Plan: <absolute path>  ·  Manifest: <absolute path>  ·  This baton.

## Completion contract
- Implement → run the relevant tests → /jeun → /pr. Append the PR # to your notes file.
- NEVER merge. NEVER commit .claude/handoff.md. NEVER touch files outside your scope.
- **Context running low? Update `<worktree>/.claude/handoff.md` YOURSELF — write the file.**
  Do NOT assume `/session-handoff` will write it: its mode detection (session-handoff:42) puts a
  session with no plan+critique of its own into mode 1 = **chat-only, no file write**, and mode 2
  *overwrites* the baton ("a baton, not an archive", session-handoff:22). Carry the
  `## Parallel contract` and `## Completion contract` sections over **VERBATIM** — they are this
  lane's only guardrails, and an overwrite that drops them silently unbinds the next session.
  Then stop.
```

**Why the survival text is explicit (A3).** The baton has two failure paths, not one: it can be
*not written* (mode 1 chat-only) or *written without its contracts* (mode 2 overwrite). The text
above closes both by commanding the write and pinning the two sections verbatim.

## Starter block template (one paste per tab) — A2: compose `/jeuni`, don't hand-roll

```
cd <WORKTREE_DIR> && claude "/jeuni phase <N> of <plan-slug> — read <WORKTREE_DIR>/.claude/handoff.md first; verify its header matches this phase (stale baton = STOP); follow its Parallel contract and Completion contract exactly"
```

**Route through `/jeuni`, never re-spell its steps.** `/jeuni` already *is* fable-mode → implement →
`/jeun` → report (`~/.claude/skills/jeuni/SKILL.md:8–16`), and it already reads
`<worktree>/.claude/handoff.md` and honors guardrails inside it (`:11`, `:16`). Hand-rolling that
sequence into the starter block duplicates it, and the duplicate drifts the day `/jeuni` changes.
The starter block's only jobs are: name the lane, point at the baton, demand the header check.

**Tab hygiene.** Each starter block is for a **fresh tab**. A phase session must not share a tree
with another live session — tree-guard is filesystem-scoped, so a still-open tab sitting in a
worktree blocks the very session dispatched into it. When a phase is re-dispatched into an existing
worktree, the claim probe (Flow B step 5) runs first.

## Flow B — continue mode (integration gate + next run)

1. Locate the active manifest (see Invocation modes).
2. For each phase in the current run: `gh pr list --head <branch>` → open/merged/none.
3. **All merged** → integration gate:
   - `git fetch`; freshness re-check against fresh `origin/main` (a parallel session may
     have shipped overlapping work — re-verify the next run's phases still make sense).
   - Read all notes files; fold contract changes into the manifest. If a change affects
     a downstream phase's frozen shape, update it and SAY SO in the next schedule preview.
   - Generate the next run: fork worktrees, write batons (with contracts as amended),
     print starter blocks. Same approval gate if anything material changed.
4. **Partially merged** → offer a **partial wave**: dispatch only next-run phases whose
   dependencies are ALL merged AND whose file scope doesn't overlap any still-running
   phase. Name what's blocked and why.
5. **A phase stalled/failed** → report it; offer re-dispatch (fresh baton into the same
   worktree/branch) or re-planning that phase. Downstream dependents stay blocked-listed.
   **Re-dispatch runs the claim-liveness probe on the target worktree FIRST (A7b)** — a stalled
   phase very often means the tab is still open, and writing a baton into a tree a live session owns
   is exactly the corruption tree-guard exists to prevent. Probe (claude-fork's own semantics,
   including the pid floor at `claude-fork:58`):
   ```bash
   KEY=$(printf '%s' "<worktree>" | shasum | cut -c1-12)
   PID=$(jq -r '.pid // 0' "$(git -C "<worktree>" rev-parse --path-format=absolute --git-common-dir)/claude-tree-claims/$KEY.json" 2>/dev/null)
   case "$PID" in ''|*[!0-9]*) PID=0 ;; esac
   [ "$PID" -gt 1 ] && kill -0 "$PID" 2>/dev/null && echo STILL-CLAIMED || echo FREE
   ```
   `STILL-CLAIMED` → tell Bryan to close that tab; never write the baton under a live session.
   Never work around the claim.
6. **All runs merged** → completion summary (PRs, what shipped per phase), mark manifest
   `COMPLETE`, suggest `/cleanup-update` for the worktrees. Never auto-delete worktrees.

Bryan merges PRs himself, exactly as today. The skill never chains check-and-merge; it
only *verifies* merged state before dispatching the next run.

## Port scheme (A1 — provenance matters more than the formula)

Per-session ports live in the baton. The two ports have **different provenance**, and conflating
them is how a session ends up QA'ing another tree:

- **Vite port — READ, never computed.** The fork tooling already allocates it: `fork.sh` picks a free
  port in **5174–5220** and writes `PORT`/`VITE_PORT` into `<worktree>/.env.development.local`
  (`~/.claude/skills/fork/SKILL.md:75–77`), and `claude-fork` then reconciles duplicates against every
  other worktree's `.fork.meta`, rewriting that file and printing `PORT_REASSIGNED=`
  (`claude-fork:102–127`). So:
  - **Primary source of truth: `sed -n 's/^PORT=//p' <worktree>/.env.development.local | head -1`.**
    This is the only source that is correct on **every** path — the `REUSED=1` path exits at
    `claude-fork:69`, *before* both fork.sh and the reconcile block, and prints **no port at all**.
  - Fallback only: the **last** `PORT=` / `PORT_REASSIGNED=` line in fork output. Taking the *first*
    `PORT=` is a bug — a reconciled fork prints `PORT=5174` and then `PORT_REASSIGNED=5175`, and 5174
    belongs to somebody else. (Observed live, 2026-07-15.)
  - A computed vite port (the earlier `5180+N` idea) is **wrong**: 5180+N lands inside fork.sh's own
    5174–5220 allocation range and collides with it.
- **API port — computed**, because no fork tooling covers it: phase N → **`3020 + N`**. Keyed by
  **phase number** (unique across the whole plan, so overlapping partial waves can never collide — a
  within-run index could).
- **Two ACTIVE plans in one repo:** the second plan staggers its api ports to **`3120 + N`**. Otherwise
  the collision is invisible-but-confusing rather than loud.
- Generic repos: "assign distinct ports if the repo runs dev servers", same provenance rule.

The baton carries both ports plus the instruction: **point the vite proxy at YOUR api port** (a stale
proxy means you are QA'ing another tree).

## FlowAgentOS addendum (repo-specific landmines baked into batons)

- Prisma: schema/migrations owned by ONE phase per plan (see hotspot rules); everyone
  else: `prisma migrate` is forbidden, and never `prisma format`.
- Locale JSON: keys only under your phase's namespace.
- New top-level routes need `RESERVED_TOP_PATHS`.
- Vite proxy must point at your own api port (stale proxy = QA'ing another tree).
- File-size ratchet: run checks from repo root.
- Pre-commit runs lint-staged; stage explicit file lists, never `git add -A`.

## v1 non-goals (deliberate)

- No auto-opening terminal tabs (paste blocks are the interface; add later if wanted).
- No live status dashboard (GitHub PR state is the status).
- No cross-session messaging mid-run (start-time contract + notes files cover it).
- No auto-merge of anything, ever.

## Verification plan for the skill itself

1. **Dry run**: point `/jeunr` at a real past plan (already shipped) and check the
   proposed schedule against what actually happened — groupings sane, collisions caught.
2. **First live run**: a small real feature with 3–4 phases where at least 2 are
   independent. Watch for: baton completeness (zero-context test — could a fresh session
   execute from the baton alone?), merge cleanliness at the integration gate, and
   whether continue mode correctly derives state from `gh`.
3. First live run's actual token/wall-clock cost gets written back into the skill's cost
   note (measure, don't borrow).

## Failure smells (go in the skill)

- A baton whose Parallel contract lists no sibling files → ownership analysis was skipped.
- Two batons in one run naming the same file → dispatch bug, stop before pasting.
- Pre-written batons for run N+1 sitting around while run N is still open → drift.
- The dispatcher "helpfully" starting to implement a phase → it's a dispatcher; stop.
- A schedule preview with no stated reason for any grouping → the analysis was vibes.
- A baton whose ports were **invented rather than read from the worktree** → the env file is the
  truth; a computed vite port collides with fork.sh's own 5174–5220 range.
