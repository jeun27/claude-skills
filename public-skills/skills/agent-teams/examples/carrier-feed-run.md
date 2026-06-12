# Worked example — NLG carrier feed (full-stack run)

A real annotated run through the agent-teams workflow. Use this as the model when you kick off your own team. 4 phases mirror SKILL.md exactly.

## The user prompt that started it

> "Build the NLG carrier feed: parse NLG SFTP feeds, credit production to registered and unclaimed producers, let agents claim their production at signup via NPN, roll agency totals up the sponsorId tree on the leaderboard. Real spec at docs/superpowers/plans/2026-04-23-nlg-carrier-feed-spec.md."

## Phase 1.1 — Lead restates the result

The lead wrote:

> **Goal**: Ship the NLG carrier feed end to end. Success means: (1) the SFTP ingest job runs on schedule and inserts rows into `CarrierPolicy`; (2) agents can claim uncredited production at signup using their NPN; (3) the leaderboard rolls up agency totals through the existing `sponsorId` tree; (4) all new code is green in CI.
>
> Success criteria:
> - `CarrierAgent` and `CarrierPolicy` tables exist and are migrated
> - NLG SFTP parser handles all 5 feed types without crashing on fixture data
> - `/api/carriers/nlg/ingest` route returns 200 with a row count
> - Leaderboard query includes unclaimed and claimed production in totals
> - `e2e/carrier-feed.spec.ts` passes in a local Playwright run

## Phase 1.2 — Brainstorm subagent dispatch

The lead dispatched a Sonnet 4.6 subagent with this prompt:

```
Read docs/superpowers/plans/2026-04-23-nlg-carrier-feed-spec.md in full.
Then answer:
1. Obvious approach to ingest NLG SFTP feeds into the existing Fastify/Prisma stack.
2. Two alternatives and why each is worth considering or rejecting.
3. Top 5 edge cases that could break the ingest or the leaderboard rollup.
Keep each answer to 3-5 lines. No code yet.
```

Subagent returned (excerpt):
```
Obvious approach: scheduled job polls NLG SFTP → parses XML/CSV → upserts CarrierPolicy rows →
leaderboard query UNIONs CarrierPolicy with existing policy table.

Alternative 1: NLG webhook push instead of SFTP poll. Rejected: NLG doesn't offer webhooks per spec.
Alternative 2: One-time bulk import script, no recurring job. Rejected: spec requires daily updates.

Edge cases:
1. NLG retry storms — same feed delivered twice; need upsert-on-external-id not insert.
2. Agent NPN in feed not yet onboarded — must land in CarrierAgent (unclaimed), not crash.
3. Daylight-saving rollovers in carrier timestamps — normalize to UTC on ingest.
4. Feed file larger than Node.js default stream buffer — stream-parse, don't read whole file.
5. SSN in commission CSV — must be scrubbed before fixture commit and before DB insert.
```

## Phase 1.3 — Plan subagent dispatch

Lead dispatched a Sonnet 4.6 subagent with `superpowers:writing-plans` and the brainstorm output. It produced `docs/superpowers/plans/2026-04-23-nlg-carrier-feed-impl-7a4c.md` using `templates/plan-skeleton.md` as scaffolding.

## Phase 1.4 — Roster decision

| Role     | Model       | Why                                                          |
| -------- | ----------- | ------------------------------------------------------------ |
| Lead     | Opus 4.7    | Coordination + ambiguous edge-case calls                    |
| backend  | Opus 4.7    | NLG payload semantics need real reasoning                   |
| portal   | Sonnet 4.6  | Standard React + leaderboard cell — well-specified          |
| e2e      | Sonnet 4.6  | Playwright scaffolded against backend contract              |

**Opus teammates: 2/3** (within cap).

## Phase 1.5 — Permissions pre-flight

Required: `gh pr create`, `npx playwright`, `npx prisma migrate dev`, no other elevated ops. Pre-flight grep against `.claude/settings.local.json`: `gh pr create` was missing. Lead stopped, told user, user added it, lead resumed. `npx prisma migrate dev` was already in the allowlist from a prior run.

## Phase 1.6 — Cost + kill check

3 teammates, ~3h estimated, ~$60-80 estimated. 11 tasks. Within all caps.

## Phase 2 — Spawn

Lead wrote `docs/superpowers/plans/2026-04-23-nlg-carrier-feed-impl-7a4c.LEAD.md` (the self-anchor file). Then pasted this filled-in spawn prompt:

```
You are the **backend** teammate on the NLG carrier feed team.
Plan file: docs/superpowers/plans/2026-04-23-nlg-carrier-feed-impl-7a4c.md
Your tasks: all rows tagged [backend] in the task graph.
Start with the Prisma migration (CarrierAgent + CarrierPolicy tables), then the SFTP ingest service,
then the /api/carriers/nlg/ingest route. Commit after each green test.
Required skills: superpowers:using-superpowers, superpowers:test-driven-development,
superpowers:verification-before-completion.
Do NOT start the portal or e2e tasks — those belong to other teammates.
File ownership: server/src/modules/carriers/, server/prisma/migrations/.
When done with your last task, write your status to the shared task list and idle.
```

Portal and e2e teammates received equivalent prompts scoped to their own files and task rows.

## Phase 2 — Mid-run incidents (real things that happened)

- portal teammate hit a merge conflict on `src/components/leaderboard/Cell.tsx` because backend had
  added a `carrierProduction` field the portal was simultaneously reshaping for the new column layout.
  Followed the merge-conflict protocol in reference.md: portal set task to BLOCKED-merge-conflict,
  lead resolved with `git checkout --theirs src/components/leaderboard/Cell.tsx` (backend's version
  was a superset), committed `[lead] resolve conflict on Cell.tsx`, messaged portal to pull and re-run.
- backend teammate's plan was rejected once for "no NLG retry handling". Resubmitted with upsert
  logic keyed on `externalPolicyId` rather than insert; lead approved on second review.

## Phase 2 — Progress digest

What ended up in the plan file at the end:

```
**Status**: done
**Completed**: 2026-04-23
What shipped:
| server/src/modules/carriers/nlg.service.ts        | new | 142 lines |
| server/src/modules/carriers/nlg.parser.ts          | new | 98 lines  |
| server/prisma/migrations/20260423_carrier_feed/    | new | 2 files   |
| src/pages/leaderboard/CarrierFeed.tsx              | new | 89 lines  |
| src/components/leaderboard/Cell.tsx                | mod | +14 lines |
| e2e/carrier-feed.spec.ts                           | new | 67 lines  |
Verification: all green (lint, typecheck, vitest, Playwright).
Open questions: NLG webhook signature key needs to be rotated next quarter.
  SSN scrubber should move to a shared util before the annuity feed is added.
```

## What this run got right

- Phase 1 took 32 minutes — felt slow but caught the missing `gh pr create` permission and the
  retry-storm edge case before the long run started. Both would have been mid-run fires otherwise.
- Plan skeleton meant all three teammates had matching expectations from minute one — no teammate
  asked "what's my file ownership?" during the run.
- The teammate-idle hook re-engaged backend twice on the NLG retry edge case, keeping it from
  moving to the next task until the upsert path was proven green.

## What would have gone wrong without the skill

- Backend would have shipped without NLG retry handling (the brainstorm caught it).
- Portal would have used CSS class selectors the design system's next theme update would have
  broken (DoD bullet required semantic data attributes instead).
- Lead would have started coding the carrier feed payload parser at hour 2 (the LEAD.md
  self-anchor stopped it — its first instruction is "you coordinate, you do not code").
