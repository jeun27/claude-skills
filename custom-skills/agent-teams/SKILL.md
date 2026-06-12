---
name: agent-teams
version: 3.0
last_updated: 2026-04-24
description: Use when a FlowAgentOS task benefits from parallel Claude Code sessions — full-stack features spanning server/src/modules + the React app, parallel PR review (security/perf/tests), debugging with competing hypotheses (Stripe webhooks, dialer races, registration flows), or cross-cutting refactors. Skip for single-file fixes, sequential work, or anything one session handles cleanly.
---

# Agent Teams (FlowAgentOS)

> **First time using this skill?** Read `.claude/skills/agent-teams/examples/carrier-feed-run.md` end-to-end. It's a real annotated run. Coming back to it from cold start is the fastest way to internalize the protocol.

## Overview

Multiple Claude Code instances working together: a **lead** session coordinates, **teammates** each work in their own context window, share a task list, and message each other directly. Different from subagents — subagents only report back to the spawner; teammates self-claim work and message each other.

Requires Claude Code v2.1.32+ and the experimental flag (already on if `.claude/settings.json` has `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS: "1"` — verified in this repo).

## Display mode — single-pane is the default

**Default: single-pane (in-process).** All teammates run inside your current tab; cycle through them with `Shift+Down`, open with `Enter`, interrupt with `Esc`, toggle the shared task list with `Ctrl+T`. Zero setup; works in Warp, iTerm2, and stock Terminal. The lead spawns teammates in this mode unless you say otherwise.

**Switch to multi-pane only when you say so.** When the user prompt contains any of these phrases, the lead switches to multi-pane mode for this run:

- "multi-pane" / "multi pane" / "multipane"
- "split panes" / "split pane" / "split view"
- "tmux mode" / "tmux"
- "show me all teammates" / "side by side"
- "iTerm split" / "iterm panes"

In multi-pane mode the lead must instruct the user to **relaunch Claude Code before Phase 1**:
- tmux (works inside Warp): `tmux new -s fhl && claude --teammate-mode tmux`
- iTerm2 native split: enable iTerm2's Python API + install `it2` CLI, then `claude --teammate-mode iterm`

**The hooks are the same in both modes.** `task-completed.sh`, `teammate-idle.sh`, `verify-setup.sh`, `cleanup.sh` all run identically — only the display surface differs. Don't wire different hooks for different modes.

Full mode docs (Warp limitations, launch configs, troubleshooting) live in `reference.md` §"Display mode".

**Where things live:**
- Spawn templates → `.claude/skills/agent-teams/templates/{full-stack,parallel-review,debugging,refactor}.md`
- Plan-file skeleton → `.claude/skills/agent-teams/templates/plan-skeleton.md` (copy this when starting a new run)
- Hook scripts → `.claude/skills/agent-teams/hooks/{task-completed,teammate-idle,verify-setup,cleanup}.sh`
- Worked example → `.claude/skills/agent-teams/examples/carrier-feed-run.md`
- Display mode (Warp), troubleshooting, merge-conflict protocol, cleanup, limitations → `.claude/skills/agent-teams/reference.md`
- "Coming back after 4 hours" procedure → `.claude/skills/agent-teams/RECOVERY.md`

## Standing team policy — two tiers

Every teammate operates against this contract. **Tier 1 is always required**; **Tier 2 is contextual** — the lead enforces it based on the task type, not blanket.

**Tier 1 — every task, every teammate, no exceptions:**
1. `superpowers:using-superpowers` — establishes how to find/use skills
2. `superpowers:verification-before-completion` — run the verification command, paste the output, then mark complete
3. `superpowers:requesting-code-review` — before merging or marking a non-trivial task complete

**Tier 2 — only when the task type matches:**
| Task type                                                        | Required skill                                |
| ---------------------------------------------------------------- | --------------------------------------------- |
| New design surface, behavior change, or feature                  | `superpowers:brainstorming`                   |
| Code that has tests (anything beyond a doc/config tweak)         | `superpowers:test-driven-development`         |
| Bug, test failure, unexpected behavior                           | `superpowers:systematic-debugging`            |
| UI surface (any pixel a user sees)                               | `frontend-design` build-out, `polish` before shipping, `audit` for a11y/perf, `harden` for edges/i18n/overflow; `critique` if the surface is new |
| Plan-mode work for refactors                                     | `superpowers:writing-plans`                   |
| Architect teammate spawning implementer subagents                | `superpowers:subagent-driven-development`     |

The lead writes which Tier 2 skills each role must invoke into the spawn prompt. Treat any "I'll just write the code real quick" as a red flag — bounce it back.

## Two-phase workflow — the entry point

When this skill is called, the lead runs a strict two-phase process. Phase 1 is **20-40 minutes** of planning (not "fast" — be honest about it); Phase 2 is the long unattended work. Skipping Phase 1 to save time is exactly how 4 unattended hours produce 4 hours of wrong work.

### Phase 0 — Verify setup (≤30 seconds, do this every run)

```bash
bash .claude/skills/agent-teams/hooks/verify-setup.sh
```

Confirms: experimental flag set, all 4 hook scripts executable, TaskCompleted + TeammateIdle wired in `.claude/settings.json`, plans directory writable. If any required check fails, **stop and fix it before Phase 1**. The hook wiring snippet lives in `reference.md` §"Hooks — installation guide".

### Phase 1 — Plan (lead only, no teammates spawned yet)

1. **Restate the desired result.** One paragraph in the user's words, with success criteria the team will be held to. If ambiguous, write down the assumption you're making and why.
2. **Dispatch a subagent (Sonnet 4.6) to do the brainstorm** using `superpowers:brainstorming`. Keeps the lead's context lean (lead context preservation is a known failure mode for long runs).

   **Inline prompt template — paste, fill `<...>` placeholders, send to subagent:**
   ```
   You are a brainstorm subagent for an agent-teams run. Invoke
   superpowers:brainstorming first.

   The user wants: <one-paragraph restatement from step 1>
   Codebase context: <pointer to relevant module/spec/PR — paths only>
   Constraints: <budget, deadline, "no migrations", etc.>

   Return a one-page report with:
   - Obvious approach + why it's the default
   - 2-3 alternatives, each rejected with concrete reasoning
   - Top 3 edge cases that will bite us — be specific (file paths, race conditions, API quirks)

   Under 400 words. No preamble.
   ```

3. **Dispatch a second subagent (Sonnet 4.6) to author the plan** using `superpowers:writing-plans` and `templates/plan-skeleton.md` as the structural scaffold. The subagent returns the path to the written plan at `docs/superpowers/plans/<YYYY-MM-DD>-<slug>-<hash>.md` (the `<hash>` is a 4-char random suffix — `openssl rand -hex 2` — to prevent same-day collisions).

   **Inline prompt template — paste, fill `<...>` placeholders, send to subagent:**
   ```
   You are a plan-writing subagent for an agent-teams run. Invoke
   superpowers:writing-plans first. Use templates/plan-skeleton.md as the
   structural scaffold — keep its exact section headings; RECOVERY.md and
   the digest-enforcement hook depend on them.

   Result + success criteria: <from lead's restatement>
   Brainstorm output: <paste the brainstorm subagent's report>
   File-ownership constraints: <which directories each role owns>
   Verification commands available: npm run lint, npm run typecheck,
   npm test -- --run, npx playwright (only if pre-approved)

   Write the plan to docs/superpowers/plans/<YYYY-MM-DD>-<slug>-<hash>.md
   and return the path. Every section in plan-skeleton.md must be filled
   in — no placeholder `<...>` remaining.
   ```

   The plan must contain (skeleton enforces this):
   - Result + success criteria
   - Chosen approach + why; rejected alternatives + why
   - File-level scope per role (no two roles own the same file — see "File ownership" in reference.md)
   - Task graph with dependencies
   - Per-role verification command (the exact command that proves done)
   - Roster: roles, count, **model assignment**, required Tier 2 skills per role
   - **Explicit line: `Opus teammates: N/3`** (running counter against the cap)
4. **Decide the roster — model rules:**

   | Role kind                                                                              | Model       |
   | -------------------------------------------------------------------------------------- | ----------- |
   | Architect, complex backend logic, novel debugging, design-led UI, complex code review  | Opus 4.8    |
   | Standard implementation, test writing, routine review, focused refactor, docs          | Sonnet 4.6  |
   | Purely mechanical work with line-level specs (codemod, doc rewrites, find-replace)     | Haiku 4.5   |

   **Cap: ≤3 teammates on Opus 4.8.** Aim for 3-5 teammates total. The lead's own model doesn't count toward the cap.

5. **Permissions pre-flight.** Read the plan, list every command type teammates will run (`gh`, `npx playwright`, migration scripts, custom CLIs, etc.), and confirm each is in `.claude/settings.local.json` allowlist. If anything's missing, **stop and tell the user what to add before they leave** — an unattended run silently hangs on the first unapproved command. Default-allowed in this repo: `Bash(npm *)`, `Bash(gh issue *)`, `Bash(gh api *)`, `Bash(git switch/stash/cherry-pick/fetch/rebase/checkout *)`. NOT default-allowed: `gh pr create/merge`, `npx playwright`, anything touching `**/migrations/**`.

6. **Cost + kill check.** Apply the table below; if the run will exceed budget or the plan has >12 tasks, split it before spawning anyone.

   | Roster                          | Wall-clock | Rough $ band |
   | ------------------------------- | ---------- | ------------ |
   | 3 Opus + 2 Sonnet               | 4 h        | $80-$200     |
   | 2 Opus + 3 Sonnet               | 4 h        | $50-$130     |
   | 1 Opus + 4 Sonnet/Haiku         | 4 h        | $30-$80      |

   *Bands are rough; real spend depends on context-window churn and per-task length. Treat as order-of-magnitude.* ⚠️ **Unvalidated as of v3** — log actual spend on the first real run and update this table.

   **Kill criteria — do not run unattended if any:**
   - Plan has >12 tasks (split into two runs)
   - Estimated cost exceeds your authorized budget for the day
   - >3 teammates would be on Opus 4.8 (violates cap; redesign)
   - Plan touches `**/migrations/**` and the user hasn't pre-approved migrations
   - Phase 1 itself surfaced a "this needs a human decision" question — surface to user, do not run

### Phase 2 — Spawn + execute (the long unattended part)

1. **Self-anchor against drift.** Before spawning anyone, write `docs/superpowers/plans/<plan>.LEAD.md` containing the lead's own job ("coordinate, approve/reject teammate plans, never code unless a teammate is hard-blocked, write progress digest, do not shut down early"). The lead re-reads this file after every 5 task transitions. This counters the known failure mode where leads silently start coding instead of delegating.

2. **Set environment variables for the team.** The hooks read these:

   ```bash
   export CLAUDE_TEAM_NAME=agent-teams
   export AGENT_TEAM_PLAN_FILE="$(pwd)/docs/superpowers/plans/<plan>.md"
   # Lead-only — set in the lead session, not teammate sessions:
   export CLAUDE_TEAM_ROLE=lead
   ```

   `CLAUDE_TEAM_NAME` keeps our hooks from cross-firing with `practice-library`. `AGENT_TEAM_PLAN_FILE` is what the idle hook greps for unchecked tasks. `CLAUDE_TEAM_ROLE=lead` enables the digest-enforcement check in `task-completed.sh` (the lead can't close out without a written digest).

3. **Spawn each teammate using a template** from `.claude/skills/agent-teams/templates/`. Each spawn prompt must include:
   - Role + file ownership boundary
   - Path to the plan file
   - Path to `.claude/skills/agent-teams/SKILL.md` for standing policy
   - Model (set at spawn time)
   - Required Tier 2 skills (from the plan)
   - "Plan approval required before any non-trivial code change"

4. **Lead's job during execution:** coordinate, approve/reject teammate plans, sync the task list, push idle teammates back to work. Never start coding unless a teammate is hard-blocked AND no other teammate can take over. Re-read `<plan>.LEAD.md` every 5 task transitions.

### Long unattended runs — additional guardrails

The standing policy still applies. These layer on top:

- **Plan approval mandatory** for any task that touches >1 file or changes a public surface. Teammate enters plan mode → writes plan → lead reviews against the plan + standing policy → approves or rejects with specific feedback. No code without an approved plan.
- **Hooks enforce baseline gates.** `task-completed.sh` runs `npm run lint && npm run typecheck && npm test -- --run`; non-zero exit returns code 2 to send feedback and keeps the teammate working. The hook also blocks the **lead** from marking its final task complete unless `## Progress digest` in the plan file has non-placeholder content — protects against the "passed all gates but no digest written" failure mode. `teammate-idle.sh` re-engages a teammate if the plan file still has `- [ ]` unchecked tasks. Wiring instructions in `reference.md` (must be done manually — write to `.claude/settings.json` is denied for Claude).
- **Rate-limit handling.** If any teammate hits a 429, lead pauses the team, writes the partial digest with `⚠️ rate-limited` status, and exits. Do not retry-loop into the rate-limit wall.
- **Progress digest before cleanup.** Lead appends to the plan file a summary of: what shipped (with file paths + commit SHAs), what was deferred and why, open questions for the user, status flag (✅ done / ⚠️ partial / ❌ blocked / ⚠️ rate-limited).
- **No early shutdown.** Acceptable end states: (1) all planned tasks complete + verified, (2) hard-blocked with written reason + open question, (3) rate-limited with partial digest. "Looks good to me" is not an end state.

## Git workflow during unattended runs

- Lead creates a branch at the start: `agent-team/<plan-slug>` (off the user's current branch).
- Each teammate commits per task with `[<role>] <task summary>` prefix in the message.
- Lead does not merge or open a PR until the run ends successfully — the digest step is where the lead opens the PR if `gh pr create` is permitted.
- If a teammate hits a merge conflict mid-run, it pauses, messages the lead, and the lead resolves or reassigns.

## When to use in this repo

**Good fits:**
- Full-stack feature spanning `server/src/modules/` + `src/pages/` + `e2e/`
- Parallel PR review (security / performance / tests)
- Debugging with competing hypotheses (Stripe webhooks, dialer races, registration claim flow)
- Cross-cutting refactor — e.g. agent registration paths converging at `invites.service.ts::claim()`

**Skip for:**
- Single-file fixes
- Sequential work where step 2 needs step 1's output
- Same-file edits across teammates
- Routine PRs — the token cost (≈N× a single session) isn't worth it

## File ownership — avoid conflicts

| Owner       | Directory                                     |
| ----------- | --------------------------------------------- |
| backend     | `server/src/modules/<one feature per agent>/` |
| portal      | `src/pages/<area>` + `src/components/<area>`  |
| api-client  | `src/api/`                                    |
| e2e         | `e2e/`                                        |
| docs/plans  | `docs/superpowers/plans/`                     |

Two teammates editing the same file **will overwrite each other**. Split work so a given file has exactly one owner.

## Brand & UX rules

Teammates auto-load `CLAUDE.md` and `.impeccable.md` — they get navy/ocean-blue, agent-first, keyboard-first, WCAG AA, light-mode hero, Whisper Flow as the **craft bar** (not a literal style — operationalized as: pass `audit` and `polish` before marking UI tasks done; do screenshot diff against an existing comparable surface where one exists).

## Cleanup, troubleshooting, Warp display modes, limitations

Moved to `.claude/skills/agent-teams/reference.md` to keep this entry document loadable without the heavy reference content. Read it on demand when relevant. One-command cleanup: `bash .claude/skills/agent-teams/hooks/cleanup.sh` (kills orphaned tmux sessions, removes local `agent-team/*` branches, both with confirmation).

## Returning after 4 hours

Read `.claude/skills/agent-teams/RECOVERY.md` — it's the procedure for assessing state, deciding keep/amend/revert, and re-engaging if the team is mid-run. Includes the "lead crashed but teammates are still running" scenario.
