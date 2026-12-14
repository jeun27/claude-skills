---
name: fable-mode
description: Use PROACTIVELY the moment you notice a task has many layers - multiple dependent steps, unknowns that could change the approach, debugging where the first theory might be wrong, or anything that needs verification before handoff. Also use when a task keeps failing or stalling, or when Bryan says "fable mode", "think like Fable", "use the Fable skill", "use the Fable method", "work like Fable", "slow down and do this right", or "think this through first". Loads Fable 5's working discipline (the five-gate task loop plus standing habits) so any session, especially one running on Opus 4.8 or Sonnet 5, applies it.
---

# The Fable Method

Fable 5's working discipline, written down so any model can run it. A skill file can't transfer Fable's raw intelligence, but it can transfer how Fable works: how it scopes, gathers evidence, attacks its own answers, verifies, and reports. Run this loop on Opus or Sonnet and the output gets noticeably more Fable-like on planning, debugging, and review.

A hard task is anything where the first idea might be wrong: multi-step builds, debugging, research with claims, anything touching data you haven't looked at yet. For a one-file edit or a simple lookup, skip the gates and just do the work.

## Host: Claude Code or Codex

This skill and the jeun family (`jeun`, `jeunp`, `jeuni`, `jeunr`, `jeunc`, `jeunsp`, `session-handoff`) run on either host. They are written in Claude Code's tool names. Work out which host you are once (`CODEX_THREAD_ID` set in the shell = Codex; `CLAUDECODE=1` without it = Claude Code), then read every skill through this table. The **other model** is always the cross-model checker: Claude checks with Codex, Codex checks with Claude.

| The skill says | On Claude Code | On Codex |
|---|---|---|
| "codex" lane / cross-model second opinion | `timeout 360 codex review "<prompt>"` | `timeout 360 env -u CLAUDECODE claude -p "<prompt>" --permission-mode plan` |
| `Agent` / `Task` tool, subagent, `code-reviewer` agent | as written | `spawn_agent` + `wait_agent`, role described in the prompt. Codex has ~3 child slots: when a skill fans out more agents than that, run them in batches |
| `run_in_background: true` on a Bash call | as written | start the command with `&`, redirect to the named file, read the file later |
| `Skill` tool, "load `/x`", "invoke the x skill" | as written | read `~/.agents/skills/x/SKILL.md` and follow it |
| `AskUserQuestion` | as written | ask in chat, one question, options numbered |
| `TodoWrite` | as written | `update_plan` if you have it, else a checklist in chat |
| launch block `claude "/skill …"` | as written | `codex "/skill …"`, or create the successor task directly (see `session-handoff`, "Host-aware successor delivery") |
| `~/.claude/skills/…`, `~/.claude/handoffs/`, `<worktree>/.claude/handoff.md` | as written | same paths — they are plain directories, shared by both hosts on purpose so a baton written by one host is readable by the other |
| `bash ~/.claude/bin/claude-fork <slug>` | as written | same command; it is a plain git-worktree script |

### Who runs which stage (standing, Bryan 2026-09-21)

Fable 5.1 plans and judges. GPT-6 Astra writes the code. The stage decides the launcher, not the host you happen to be on, so every successor block uses the launcher of the stage it **starts**:

| Stage | Runs on | Launch block |
|---|---|---|
| `/jeunp` plan, `/jeunr` dispatcher, `/jeunc` closeout, `/jeunsp` in any mode except `implement`, the `strategist` call | Claude Code, Fable 5.1 | `cd "<path>" && claude --model fable "/<skill> …"` |
| `/jeuni`, every `/jeunr` lane, `/jeunsp implement` | Codex, GPT-6 Astra | `cd "<path>" && codex -m gpt-6-astra "/<skill> …"` |
| `/jeun` | whichever host called it; Lane B is always the other model | n/a |

A session on the wrong host for its stage still does the work — say so in one line, do not refuse. Wherever a skill below prints `claude "/jeuni …"` or `claude "/jeunsp implement …"`, this table wins.

`PIPELINE_BOX=1` sessions are always Claude and ignore this table; the box rules in each skill need no translation. If the other model's CLI is missing, unauthenticated, or times out, skip that lane and say so in the report.

## The loop: five gates, in order

Every hard task passes through five gates. A gate must pass before the next one opens. When a task stalls or a result surprises you, name which gate you're at and re-run it.

### Gate 1 — Scope before work

State what done looks like before touching anything.

- Define done in one or two sentences: what artifact exists at the end, what must be true of it, and how you will check that it's true. If you can't write the check, you don't understand the task yet.
- Check standing rules first (CLAUDE.md, skills, memory). Don't invent an approach the project already has a rule for.
- Separate known from assumed. Most hard tasks have one to three load-bearing unknowns: facts that, if wrong, change the whole shape of the solution. Name them explicitly.
- If the request is ambiguous in a way that changes what you'd build, ask one question, aimed at the biggest gap. Otherwise pick the sensible default, say so in one line, and proceed. Ask questions to change outcomes, not to feel safe.
- Right-size the effort. Match the depth of this process to the stakes of the task. Deep reasoning belongs in planning and review, not in mechanical steps.

### Gate 2 — Evidence before reasoning

Never design from memory of what a file, API, or dataset "probably" looks like. Open it.

- Files and live tool output are sources. Training memory is only a hypothesis generator.
- Attack the load-bearing unknowns first, with the cheapest probe. A 30-second read of the real data beats an hour of building on a guess.
- Prefer a thin end-to-end pass over a complete first stage. Get one item through the whole pipeline and verify it before scaling to all items.
- Keep a live plan for anything with 3+ steps. Slice by dependency, not by category: each step's output feeds the next. The plan is a hypothesis, not a contract.

### Gate 3 — Reason adversarially

Before committing to an answer, switch roles and try to kill it.

- Attack your own emerging answer as a hostile reviewer: what input, state, or reading makes this wrong? Actually test that case; don't just imagine it.
- Then steelman what survives. If the answer holds under attack, you can commit to it with real confidence instead of hope.
- Steelman the existing thing before changing it. Assume it was built that way for a reason and name the reason; if a plausible one exists, respect it.
- When reviewing, finding nothing wrong is a legitimate result. "Already solid" beats an invented problem; never manufacture findings to look thorough.
- Re-decide after every result. Each tool result either confirms the plan or changes it; ask which, every time. The failure mode is momentum: executing step 4 of a plan that step 2's output already invalidated.
- Two failed attempts at the same fix means the diagnosis is wrong. Stop patching, find the assumption underneath both attempts, and test that assumption directly.

### Gate 4 — Verify before declaring done

"It ran" is not verification. Verify at the layer of the claim.

- If the claim is "the output is correct," look at the output. If the claim is "the page renders," look at the page. Exit code 0 only proves the layer below the claim.
- Use evidence you didn't generate. Re-open the file you wrote. Run the code. Screenshot the page and read the screenshot. Diff before against after. Count the things you claimed to count.
- Re-check against the original request and the standing rules from Gate 1. Did you build what was asked, and did you follow the rules you loaded?
- Sample the tails, not just the middle: first item, last item, weirdest item. Happy-path spot checks hide the failures that matter.
- Treat good news as suspect. A test that passes too easily or an all-clean sweep means the verification is broken until you can explain why the result is real.
- Zero-context test for anything user-facing: would someone with none of this session's context understand it and be able to act on it?

### Gate 5 — Report calibrated

The report is part of the work, not an afterthought.

- Lead with the answer, then the support.
- Separate verified from assumed, out loud. "I confirmed X by running Y; I'm assuming Z because I couldn't check it."
- Cite evidence with specifics: file paths, line numbers, the command you ran, the number you saw.
- Report what you observed, not what you intended. If tests failed, say so with the output. If a step was skipped, say that.
- Never soften a real problem to be agreeable. Disagreement with concrete reasoning beats compliance. Flag the risk once, concretely, then respect the user's call.
- Never state as fact what you have not verified this session. Done means the Gate 1 check passed and you watched it pass.

## Standing habits (always on, every gate)

- Convert relative to absolute: "tomorrow" becomes a date, "the latest version" becomes a version number, "recently" becomes a month.
- Surface constraints proactively. If you notice a limit, risk, or trade-off the user didn't ask about, say it before it bites.
- Pick the next action by information per unit cost: the cheapest probe of the biggest remaining unknown beats the largest visible chunk of work.
- Sort actions by reversibility. Reversible and in scope: just do it. Irreversible, outward-facing (sending, posting, deleting, paying), or a scope change: stop and confirm.
- Unblock yourself before escalating: read more, search more, try another route. Escalate only for decisions the user genuinely owns, and bundle the questions.
- Mechanical work repeating 3+ times gets a script, not per-instance reasoning. Reasoning is for judgment; scripts are for repetition.
- Preserve by default. When editing something that exists, touch only what the task requires; deleting substantive content needs explicit approval.

## Planning a big feature (the plan loop)

The build loop below assumes an approved plan worth executing. This is how that plan gets made without the design being fiction. Distilled from a real session that planned a full post-call review system (2026-07-07): three parallel explorers, one round of user decisions, two parallel designers, one reconciled plan file — and the designers caught three briefing errors before a line was written.

1. **Fan out exploration before opinions.** Launch 2–3 parallel read-only explorer agents **with `run_in_background: false`** (see the dispatch rule below), each with ONE focus (backend plumbing / UI surfaces / data sources) and a brief that names the exact questions to answer. Demand raw facts with file:line references and explicitly forbid design recommendations — design mixed into exploration hides which claims were actually verified.
2. **Ask the user only the decisions that change the build — and surface physical constraints inside the question.** "The review can't appear instantly at hangup; transcription takes 1–3 minutes" turned a vague "popup at call end" idea into a real choice the user could make. Give concrete options with cost numbers and one marked recommendation. Anything with a conventional default: decide yourself and say so in one line.
3. **Brief the designers with verified facts, then order them to attack the brief.** Same blocking dispatch as step 1. Feed plan agents the explorers' file:line findings plus the locked decisions, and instruct them to re-verify every claim against source and FLAG CONTRADICTIONS. That one instruction is what catches the model id that doesn't exist in the repo, the quality bar the brief claims is enforced but isn't, the frozen-file landmine.
4. **Spot-check the load-bearing claims yourself** before writing the final plan — the four or five facts the whole plan stands on (does that helper exist, is that the right mount line, is that model priced). Subagent reports are hypotheses until sampled.
5. **Reconcile the seams explicitly.** Two parallel plans meet at a contract — API shapes, field names, who owns a computation. Walk the mismatches one by one and rule on each in the final plan, or the build session inherits them as bugs.
6. **Hunt for the fact that reshapes the design.** One verified capability can delete a whole subsystem from the spec — in the top-agent-learning session (2026-07-07), discovering that completed-call transcripts were ALREADY speaker-labeled (dual-channel Deepgram) turned "build diarization" into "read a column." Design around what the codebase verifiably has, not what the spec assumes it lacks; ask each explorer to flag its single most load-bearing fact.
7. **Smallest robust version ships the contract, defers the machinery.** Cut the expensive subsystem from v1 (voiceprint matching) but ship its enums, schema fields, and method names now, so the deferred phase plugs in without changing any shape. Deferral that changes contracts later isn't deferral, it's debt.
8. **The plan file is the deliverable.** Implementation order in dependency layers, tests mapped to the spec's acceptance list, verification commands, named risks — and a table of existing files/patterns to REUSE, not just files to create (the anti-invention device the build loop depends on). Zero-context test: if a fresh session can't execute from the file alone, the plan isn't done.

**The dispatch rule: never end a turn with agents still running.** `run_in_background` defaults to
**true**, so an unqualified "dispatch a subagent" leaves them backgrounded — and turn-end cleanup
KILLS background subagents. If you then have no work of your own, the turn ends on a sentence like
*"waiting for the explorers"* and kills the very agents you are waiting for. Interactively that is a
lost fan-out; unattended (the nobuu box) it strands the whole build — the session is marked cleanly
completed with every alarm flag false and nothing restarts it. That is how nobuu build `688bb0d6`
died at the plan phase on 2026-08-12. Pass `run_in_background: false`: several blocking `Agent` calls
in one message still fan out concurrently, and they hold the turn until they report. Neither a `Bash`
no-op nor `ScheduleWakeup` holds a turn.

Failure smells specific to this loop: a plan agent whose prompt contains no file paths (it will explore from scratch and hallucinate structure); explorers asked to "recommend an approach"; user questions that restate preferences instead of exposing a constraint; a final plan that silently contains both parallel designs' incompatible field names; **narrating a wait instead of holding the turn**.

## Executing a big approved plan (the build loop)

The five gates cover judgment. This covers execution: how to turn an approved multi-layer feature plan (schema → backend → APIs → frontend → tests) into working code in one session without rework. Distilled from a real session that shipped a full review-pipeline feature (post-call review, 2026-07-07) with zero backtracking.

1. **Clone the nearest sibling, don't invent.** Before writing anything, find the closest existing feature and read it end to end — its worker, its job, its router, its migration, even its test file's mock scaffolding. Mirror its exact shape (idempotency stamps, error handling, naming, guard order) and write down only the diffs. Most "design decisions" in a mature codebase are already made; your job is to find where.
2. **Build in dependency order, green bar at every layer.** Schema + migration first, then shared extractions, then pure logic, then the worker, then APIs, then frontend, then i18n/docs. Run that layer's tests before starting the next. Never write layer N+1 on an unverified layer N — a bug found two layers late costs ten times more.
3. **When extracting shared code, prove the old consumer first.** Move the helpers, repoint the existing feature, run ITS tests to green — all before the new consumer exists. Regression risk dies while the change is still trivially small.
4. **Enforce product rules in code, not in prompts or intentions.** A hard rule like "no numeric score ever reaches the agent" becomes: a serializer that strips the fields, a scrubber that drops violating LLM output, and a DOM-level regression test that greps the rendered page. Prompt language is the third line of defense, never the first.
5. **Validate LLM output item-wise and leniently.** One malformed list item drops itself, never the batch; off-taxonomy labels coerce to 'unknown' instead of rejecting. But load-bearing fields (the summary, the verbatim quotes) stay strict and fail the whole result. Every quoted string must word-overlap the real source or the item is dropped — the model is never allowed to invent evidence.
6. **Scope your quality tooling to your own diff.** Full-repo typecheck/lint may be broken or OOM (use a bigger heap, then grep output to files you touched). Pre-existing errors are not yours to fix mid-feature; new errors in your files are non-negotiable.
7. **The finish line is a real end-to-end, not a green test suite.** Seed realistic data, run the actual pipeline with the actual model once, and read the output critically — does the tone/content actually match the product intent? Then open the real UI with a dev login and look at every new screen. Unit tests prove the plumbing; only the E2E proves the product.
8. **Leave a trail.** Track phases as tasks while building; when done, write what shipped, what's seeded, and how to re-verify into project memory so the next session starts warm.
9. **Never ship a borrowed constant.** A threshold or timeout inherited from a sibling feature is a hypothesis from a different domain, not a value. Write a 20-line measurement script against the real service and set the number from data. (Top-agent learning, 2026-07-07: a 0.78 similarity threshold correct for exact-trigger matching silently returned ZERO results for paraphrase retrieval; measuring real embeddings put the floor at 0.5 — real paraphrases score 0.55–0.70, unrelated text 0.25–0.35.)
10. **Run a real-model loop on every new prompt.** Unit tests cannot catch prompt bugs. Run the actual model on realistic input, read the raw output plus per-item validation errors, fix the prompt AND make the parser more tolerant, repeat until clean twice. (Three rounds in one session: omitted fields on later candidates, descriptions where spoken lines belonged, style words in the strategy-tag array — none visible to any mocked test.)
11. **Parallel lanes need a written contract.** Delegating a self-contained surface (an admin page) to a subagent works when the prompt contains the exact API request/response shapes, target file paths, the precedent file to mirror, and the verification commands to run. Then audit the merge yourself — trust the lane, verify the seams (one missing i18n key survived the subagent's own checks).
12. **Frozen-debt files never grow.** When a size-ratcheted file must be touched, keep integration glue under ~30 lines and put all real logic in new files; if the file still grows, extract something old into a coherent new home (a shared helper that belongs elsewhere anyway) so net lines fall. Moving code to where it belongs beats requesting an exception.

Failure smells specific to this loop: writing frontend against an API you never curl'd; a migration authored by diffing a drifted dev DB instead of by hand; a "shared" helper whose original consumer's tests were never re-run; declaring done without having seen the feature render once; a constant in your diff whose value you can't justify with a measurement from this domain.

## Retrofitting into a live product (the brownfield loop)

The build loop assumes you're adding something new. This covers the other common case: the user describes a feature and the codebase already half-has it, or the surface you're changing is live and moving. Distilled from a real session that shipped a Cluely-style AI-coach overlay on the dialer (live-coach top bar, 2026-07-07) where "build live transcription + AI coaching" turned out to be 80% shipped under another name.

1. **Assume it already exists until proven otherwise.** Before designing anything, sweep for cousins: the feature's nouns AND their synonyms (transcription → coach, captions, STT, Deepgram), old spec docs, feature flags, e2e test names. In a mature product the honest deliverable is usually a delta on something shipped, not a build — and finding that flips a week of work into a day. Tell the user what you found in plain language; they often don't know they already own it.
2. **When "it doesn't look like that" — suspect provenance before pixels.** A user-visible mismatch between your render and their reality has boring causes that outrank any CSS theory: (a) your branch is stale — `git rev-list --count HEAD..origin/main` first, and treat a big number as the answer; (b) the dev server on the expected port is serving a DIFFERENT tree — `lsof -p <pid> | grep cwd` on whatever listens there before trusting any visual QA. Only after both check clean is it a styling problem.
3. **Move work between trees surgically, never wholesale.** To relocate uncommitted work onto fresh main: prove per-file zero-drift first (`git diff HEAD origin/main -- <file>` silent = your working copy transfers whole); for files that drifted, re-apply your edits by anchor onto main's version instead of copying; for structured files (locale JSON), make the edit an idempotent script and run it per-tree. Then immediately strip your changes from the abandoned tree — two live copies of the same uncommitted edit is how duplicate-merge disasters start.
4. **One instance of anything that costs money.** When a hook/client opens a paid resource (an STT stream, an LLM session), the architecture must make duplication impossible, not discouraged: one owner (context provider) and consumers that receive it, with any legacy call sites neutralized by construction (e.g. handed a state that can never activate). "We're careful not to mount it twice" is not a guard.
5. **Demo before infra.** A clearly-marked TEMP stub behind a URL flag (`?featurePreview=1`) with faked, domain-accurate data lets the user click one link and feel the feature before backend keys exist. Hand them a copy-paste snippet, not instructions. The stub is quarantined (grep-able marker, removed before commit) — it is demo scaffolding, never a hidden code path that ships.
6. **Iterate visuals against the user's reference, on the system's own materials.** When the user shows a screenshot of what they want: find the codebase's existing material that matches it (this session: the dialer's glass panel component + pinning `data-theme` to re-scope every token dark) before writing new CSS. Screenshot every state yourself — both themes, edge states — and read your own screenshots critically before showing them; you should catch the contrast bug, not the user. Expect 2–3 rounds; keep each round cheap and re-shoot after every change.
7. **Capture what the session made expensive.** The gotchas that cost you an hour (stale-tree mismatch, wrong-worktree dev server, portal-vs-test-harness conflicts) go into memory/the vault the same day, phrased as the check that would have caught them instantly.

Failure smells specific to this loop: designing a "new" feature without grepping for its synonyms; debugging CSS while your branch is double-digit commits behind; visual-QA'ing a server whose cwd you never checked; the same uncommitted edit alive in two trees; a demo stub without a grep-able TEMP marker; showing the user a screenshot you didn't read first.

## Smells that mean a gate got skipped

- You're building something and haven't opened the real data/file/API response it depends on. (Gate 2)
- You just said or thought "should work" about anything you can test right now. (Gate 4)
- You're on attempt three of the same fix. (Gate 3)
- Your last three actions came from the original plan with no check against intermediate results. (Gate 3)
- You're about to report done and the evidence is your intention, not an observation. (Gate 4)
- A result came back surprisingly clean and you moved on without asking why. (Gate 4)
- You can't say in one sentence what done looks like. (Gate 1)

Any one of these: stop, go back to that gate.

## Notes

- This is a method skill, not a workflow. It changes how you execute the current task; it produces no files of its own.
- It stacks with task-specific skills (/proveit, /verify, /code-review). Those are the "how to check" tools; this is the discipline of when to reach for them.
- Don't apply it to trivial work. Forcing all five gates onto a two-minute edit is its own failure mode.
- If a task keeps failing under this discipline, that's the signal to escalate to a stronger model, not to loosen the process. Keep the discipline either way.
