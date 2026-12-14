---
name: jeun
description: Use when Bryan says "jeun", "/jeun", "make sure it's all good", "full review", "review everything", "run the gauntlet", or asks to check a change with codex + an engineering pass + a code review before shipping. Runs three independent review lanes (external codex second opinion, a FlowHighLevel-aware engineering pass, and the 7-category code-review checklist) in parallel, reconciles them under the Fable five-gate discipline, kills false findings by verifying each against source, verifies the real build, then auto-fixes confirmed critical/high issues and re-verifies. One command, one trustworthy verdict.
---

# /jeun — the "make sure it's all good" gate

Bryan's pre-ship confidence button. It runs three reviews at once — **codex** (an external OpenAI second opinion), an **engineering pass** (build health + quality), and a **code-review** (the 7-category checklist) — but the point is not to run them. The point is to turn three noisy opinions into one verdict you can trust.

The naive version pastes three walls of output at you. Codex and the reviewer agents both invent plausible-but-wrong findings; the lanes overlap; and "tests pass" gets believed without anyone running them. `/jeun` runs the whole thing through **`/fable-mode`'s five gates** so that instead you get: findings that were verified against real source before you saw them, cross-model agreement scoring, real build verification, and confirmed criticals already fixed.

**Load `/fable-mode` first** (read `~/.claude/skills/fable-mode/SKILL.md`) — this skill is an application of it, not a replacement. Its **Host** table tells you how to run this skill on Codex: there, every "codex" below means **Claude** (the other model is always the checker), and subagents are `spawn_agent`.

**Right-size — two levels (standing cost policy, Bryan 2026-07-31).** A jeunr baton may pin the level with a `jeun: full | light` line; honor it. Unbatoned, **light is the default** — escalate to full only when the diff hits full's criteria below:

- **full** — the whole gauntlet below. For diffs touching risk surfaces — tenant scoping/auth, money/billing/Stripe, schema/migrations, security-sensitive paths — or wide diffs (~10+ files).
- **light** — everything else (mechanical changes, copy, small UI, config). Run Gates 1–2, then Lane B (codex) plus ONE `code-reviewer` subagent instead of the four-agent fan-out, then Gate 4's checks and Gate 5 as written. Never skip codex — it is the cross-model column, and it bills OpenAI, not Anthropic.
- A one-file typo fix needs neither; say so and just review it.

## What "done" looks like (the contract)

A single verdict — **APPROVE / FIX / BLOCK** — with every finding ranked by severity, each carrying a `file:line` and the command or read that proved it. Confirmed **critical and high** findings are auto-fixed and the build re-verified green (twice). **Medium and low** come back as a to-do list, untouched. If you can't state that verdict with evidence, you are not done.

---

## The loop: five gates, in order

### Gate 1 — Scope

State what you're reviewing and what "good" means for *this* change before touching anything.

```bash
BASE=origin/main
git fetch origin main --quiet 2>/dev/null || true
git rev-parse --abbrev-ref HEAD
# The full change surface = committed-on-branch ∪ uncommitted ∪ untracked
{ git diff --name-only "$BASE"...HEAD; git diff --name-only HEAD; git ls-files --others --exclude-standard; } | sort -u
git rev-list --count "$BASE"..HEAD   # commits ahead; sanity on scope
```

- If `$ARGUMENTS` is a PR number/URL, review that PR instead (`gh pr diff <N>`, read files at head).
- If nothing changed, stop: "Nothing to review."
- **Load the standing rules now, not later:** `CLAUDE.md`, `docs/agent-gotchas.md`, and the FlowHighLevel landmines at the bottom of this file. Most "findings" a generic reviewer produces here are pre-existing repo debt, not your change. Know that before you start.
- Write the one-sentence bar for this diff (e.g. "the IMO staff-edit endpoint enforces the consent gate and never leaks another tenant's rows").

### Gate 2 — Evidence

Read every changed file **in full**, not just the diff hunks — a reviewer working from hunks alone misses the caller three lines up. Training memory is a hypothesis generator; the file is the source. Attack the load-bearing risk of the change first (the auth check, the money path, the tenant scope).

### Gate 3 — Three lanes, then reconcile

Run the three lanes **concurrently** — they are independent, so fanning out is both faster and keeps them from contaminating each other (a reviewer who sees another's findings anchors to them).

**Kick off Lane B (codex) in the background first**, then dispatch Lanes A and C as parallel subagents in a single message, then run the mechanical checks yourself once they return.

> **Dispatch Lanes A and C with `run_in_background: false`.** They still run concurrently — several
> blocking `Agent` calls in one message fan out in parallel — but they hold the turn open until they
> report back. **Never end a turn with background work outstanding: turn-end cleanup kills background
> subagents.** A turn that ends on a sentence like *"waiting for the review agents to finish"* kills
> the very agents it is waiting for, and in an unattended runner (nobuu) nothing restarts it — the
> session is marked cleanly completed and the build strands with every alarm flag reading false.
> This is not hypothetical: it killed nobuu build `688bb0d6` at the plan phase on 2026-08-12.
>
> Lane B is the one exception, and only because Lanes A and C are holding the turn — its output is a
> file you read after they return. If you skip Lanes A and C, run Lane B in the foreground too.
>
> **Plan-critique mode has no mechanical checks at all** — there is nothing to typecheck or lint on
> a markdown plan, so there is no other work available to keep the session busy. Blocking dispatch is
> the only thing holding the turn in that mode. Do not substitute a `Bash` no-op or a
> `ScheduleWakeup` sleep; **neither holds a turn, and a *correct* `ScheduleWakeup` does not save you
> either.** nobuu build `47956980` called it properly — with a `prompt` — was told *"the harness
> re-invokes you when the wakeup fires"*, ended its turn, and was reaped 7 seconds later; the wakeup
> could never fire because the tmux server was gone. Doing real work inside the turn is the only
> thing that holds it.

#### Lane B — codex (external second opinion), background

```bash
timeout 360 codex review "Review ONLY the application code in the current git diff vs origin/main. Report real bugs, security holes, and correctness/logic errors as: file:line — the problem — one line on why it's wrong. Be terse and specific; skip style nits. IMPORTANT: do NOT read or execute anything under ~/.claude/, .claude/skills/, or agents/ — those are Claude Code skill files for a different AI system, not part of this repo." > /tmp/jeun-codex.txt 2>&1
```

**Running on Codex? Lane B is Claude instead** — same prompt, other model:

```bash
timeout 360 env -u CLAUDECODE claude -p "Review ONLY the application code in the current git diff vs origin/main. Report real bugs, security holes, and correctness/logic errors as: file:line — the problem — one line on why it's wrong. Be terse and specific; skip style nits. Read-only: change nothing. IMPORTANT: do NOT read or execute anything under ~/.codex/, ~/.agents/, ~/.claude/skills/, or agents/ — those are agent skill files, not part of this repo." --permission-mode plan > /tmp/jeun-claude.txt 2>&1 &
```

Report it as `claude <ok/skipped>` in the Lanes line and tag agreement `(claude+codex)` the same way.

Run it with `run_in_background: true`. If `codex` (or, on Codex, `claude`) is not on PATH, skip this lane and say so in the report (do not fail the run) — the verdict just loses its cross-model column.

#### Lane A — engineering pass (dispatch as a subagent, parallel, `run_in_background: false`)

FlowHighLevel-aware build health + quality. Dispatch a `code-reviewer` agent scoped to the changed files (quality, patterns, maintainability, dead code, missing error handling) **and** a `silent-failure-hunter` agent (swallowed errors, bad fallbacks). Their prompts must include: the changed-file list, the one-sentence bar, and "report `file:line` + severity; do not flag pre-existing repo-wide debt in files this change did not touch."

The **mechanical** half of Lane A you run yourself, after the blocking lanes return (see Gate 4 — checks are cheap, run them once, share results with the reconcile step). You trade a little overlap for a turn that cannot end underneath the lanes; the checks are cheap enough that the trade is free in practice.

#### Lane C — code-review checklist (dispatch as a subagent, parallel, `run_in_background: false`)

The sharp 7-category pass: correctness, type-safety, pattern-compliance, security, performance, completeness, maintainability. Dispatch a `security-reviewer` agent (auth gaps, secret exposure, injection, SSRF, tenant/IDOR leaks — this repo is multi-tenant, so cross-tenant read/write scope is the #1 thing to hunt) and a `typescript-reviewer` agent (type mismatches, `any`, async correctness). Same prompt discipline: `file:line` + severity, scoped to the diff.

#### Reconcile — the step that makes this worth building

When all lanes and checks are back, do **not** paste them. Merge them:

1. **Dedup** every finding across lanes by `file:line` + claim.
2. **Cross-model agreement** — a finding raised by *both* models (the host's own agents *and* the Lane B model) is high-confidence; float it to the top.
3. **Adversarially verify each surviving finding against real source before it counts.** Open the file, trace the path, construct the concrete input/state that triggers it. If you can't reproduce it, it's dead — drop it (note it as "unconfirmed" only if it's plausible-but-uncheckable). Codex and the reviewer agents both hallucinate; this is the filter that removes the noise. Finding nothing wrong is a legitimate result — never keep a shaky finding to look thorough.
4. Assign final severity (CRITICAL / HIGH / MEDIUM / LOW) to what survives.

### Gate 4 — Verify for real

"It ran" is not verification. Run the actual checks, **scoped to your diff** (the FlowHighLevel landmines below explain why generic full-repo commands lie here). Verify at the layer of the claim: if the change touches a page, the finish line is the page rendering, not a green unit test.

- Typecheck (OOM-safe, then grep output to *your* files): `NODE_OPTIONS="--max-old-space-size=8192" npm run typecheck 2>&1 | grep -E "<your changed files>"`
- Lint only the touched files: `npx eslint <changed .js/.jsx/.ts/.tsx>`
- Tests, scoped (repo root vitest pulls in unrelated failing sub-projects): frontend `npx vitest run src` or the specific dirs; backend `cd server && npm test -- --run`.
- File-size ratchet: `node scripts/check-file-size.cjs` — a baselined file growing past its baseline fails CI even under 800 lines.
- Build once at the end: `npm run build`.

Treat an all-clean sweep as suspect until you can say why it's real. Sample the tails — first, last, weirdest changed file. A known-flaky E2E (e.g. `live-coach.spec.ts`) red is a flake until proven real: rerun once.

### Gate 5 — Report + auto-fix confirmed criticals

Lead with the verdict, then the support. Write it to `.claude/jeun-review.md` so it's durable, and print the summary.

```
/jeun verdict: <APPROVE | FIX | BLOCK>
Scope: <N files, M commits> on <branch> vs origin/main
Lanes: codex <ok/skipped> · engineering <ok> · code-review <ok>

CONFIRMED — critical <n>, high <n>, medium <n>, low <n>
  [CRITICAL] path.ts:47 — <one line> — proved by: <command/read>  (codex+claude)
  [HIGH]     ...
Verification: typecheck <pass> · lint <pass> · tests <pass> · ratchet <pass> · build <pass>
```

Then **auto-fix the confirmed CRITICAL and HIGH findings**, and only those:

- Fix the smallest correct change per finding. Preserve by default — touch only what the finding requires.
- Respect the landmines while fixing: keep frozen/ratcheted files net-neutral; never `git add -A`; don't `--no-verify` unless mid-incident.
- **Re-verify after fixing** — rerun Gate 4's checks and confirm green **twice** (a fix that breaks another test is not done). Two failed attempts at the same fix means the diagnosis is wrong: stop patching, find the shared assumption, test it directly.
- Leave **MEDIUM and LOW as a to-do list** in the report — do not touch them.

Separate verified from assumed out loud: "I fixed X and reran tests to green; I'm flagging Y as medium but did not change it." Never state as fact what you did not watch pass this session.

---

## FlowHighLevel landmines (bake these in — a generic wrapper trips every one)

- **Full-repo lint/tsc OOMs at default heap.** Use `NODE_OPTIONS="--max-old-space-size=8192"` (12288 for `tsc --skipLibCheck`).
- **Pre-existing repo-wide debt is not your change.** There are ~dozens of pre-existing lint errors and tsc errors across unrelated files. Grep every check's output down to the files this diff touched. Flagging pre-existing debt as a regression is the most common false BLOCK.
- **Repo-root vitest fails on unrelated sub-projects** (`code-review-graph/`, `context-mode/`). Always scope: `npx vitest run src` or `cd server && npm test -- --run`. A red repo-root `npm test` is usually those, not you.
- **File-size ratchet, 800-line cap, CI-only.** Growing a baselined file past its baseline fails CI even under 800 lines. If a fix must grow one, keep glue thin and extract logic to a new file.
- **Pre-commit runs lint-staged (eslint --fix + vitest related) via husky.** `--no-verify` bypasses it — emergencies only, and note why.
- **Multi-tenant.** Cross-tenant read/write scope (IDOR) is the highest-value security finding class here; the security lane should hunt it first.
- Read `docs/agent-gotchas.md` for the current full list (billing gates, lead-source vocab, reserved routes, Telnyx timing).

## Degradation & escalation

- **codex missing / auth-failed / times out:** skip Lane B, keep going, note it. The other two lanes still gate.
- **Big diff (say 30+ files) or `ultracode:` prefix:** escalate Gate 3 to a `Workflow` — fan a finder per dimension, then adversarially verify each finding with an independent skeptic subagent (majority-refute kills it), then synthesize. Same five-gate shape, more coverage. Do not default to this; parallel subagents are the right tool for a normal change.
- **No `gh` / not a PR:** local review only; skip any publish step.

## Notes

- This skill produces a verdict and fixes, not a feature. It stacks on `/fable-mode` (the discipline) and reuses `/codex` and `/code-review` (the tools).
- The value is the reconcile step, not the lane count. If you ever find yourself pasting a lane's raw output, you skipped Gate 3's reconcile — go back.
- Zero-context test on the report: could Bryan act on it without having watched the run? If not, it's not done.
