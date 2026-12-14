---
name: jeuni
description: Use when Bryan types "/jeuni" (usually followed by a pasted session handoff or starter block) to kick off an implementation session — shorthand for "fable-mode implement the plan, then run it through /jeun".
---

# /jeuni — implement-session shortcut

> **Runs on Claude Code or Codex.** Written in Claude Code tool names. On Codex, read `~/.claude/skills/fable-mode/SKILL.md` → "Host: Claude Code or Codex" first and translate through its table: subagents are `spawn_agent`, the cross-model checker is `claude -p` (not `codex`), and every `claude "/skill …"` launch block becomes `codex "/skill …"` or a directly created Codex task (`session-handoff` → "Host-aware successor delivery"). Batons and handoff paths stay under `.claude/` on both hosts.

A macro. Everything after `/jeuni` (typically a pasted session handoff, a starter block, or a plan reference) is the mission. Expand it into this exact sequence — do not ask what to do first:

1. **Load fable-mode.** Invoke the `fable-mode` skill before anything else. All work in this session runs under its five-gate discipline.
2. **Ingest the mission.** Treat the pasted text as the handoff from the planning session. If it names files (e.g. `<worktree>/.claude/handoff.md`, a plan in `~/.claude/plans/`, a `/jeun` critique at `.claude/jeun-review*.md`), READ those files first — the paste is the pointer, the files are the truth. Honor any mission header / guardrails inside the handoff (WorkOrder match, draft-PR-only, never merge, etc.).
   - If the mission begins `PLAN_CONTINUATION` and `PIPELINE_BOX=1`, fetch the immutable ledger and prior results with `~/.claude/skills/bin/pipeline-sock '{"op":"get-plan-context"}'`. Implement only the named open `P-nnn` obligations. A prompt summary may name them, but the bridge context is authoritative.
3. **Implement the plan.** Do not re-plan — the plan is approved. Apply non-blocking critique fixes as you build. Verify as you go (run the relevant tests).
4. **Clean the diff.** Invoke the `simplify` skill on the change (diff-scoped — never the whole repo, never files this session didn't touch; parallel-lane safe by construction). Then junk-sweep the session's own leftovers: delete scratch files, debug output, and dead code this session created — `git status` shows the strays. Runs BEFORE the gauntlet so /jeun reviews the final, tidied code.
5. **Run the gauntlet.** After implementation is complete and verified, invoke the `jeun` skill on the change and drive it to a verdict (confirmed critical/high auto-fixed, build re-verified).
6. **Render the plan's progress, then report.** Render FIRST, above the report and above any block, per `~/.claude/skills/jeunp/references/plan-progress.md`. **Gate on the baton:** if it carries a `## Parallel contract` section you are a jeunr lane — print the three lane-scoped lines of that spec's rule 12 and nothing more, because a lane cannot see its siblings and the dispatcher owns the plan-wide list. Otherwise you are solo — print that spec's **session-scoped compact form** (rule 5), four lines, **with the count suppressed**: the title `this session's view — carried-forward items are unknown, not undone`, then one line naming ONLY the obligations this session touched with their evidence — `✅` what it finished, `🔄` what is standing or in flight, `⏸` what it explicitly deferred or handed to Bryan — then one line stating how many remain and that **`/jeunc`** owns the plan-wide list, then the fixed footer sentence. **Never the full view.** A solo session may mark only what it did itself, so on a real ledger the full view is two informative rows and forty-odd identical `⬜` ones; on 2026-08-21 that wall ran 53 lines and pushed the paste block Bryan acts on off the screen entirely. Do not copy rule 12's third line here — a solo session has no dispatcher. Find the ledger beside the plan path the baton's Key files section names — `## Key files` in a jeunr baton, `## Key files for next session` in a `/session-handoff` file (rule 9); a fingerprint mismatch renders anyway with one warning line (rule 10). No socket call and no new marker — printed output only.

   Then the **report**: verdict + what shipped + anything deferred, in plain language. Name the plan obligation IDs this session addressed and state the next workflow stage. Never end at “done”: distinguish “this implementation lane finished” from “the original plan is closed.” On Nobuu the next stage is automatic `/jeunc`; off-box print the exact remaining-plan/second-pass handoff described below, and — solo only — end the message with the next-phase block below.

If nothing was pasted after `/jeuni`, look for `<worktree>/.claude/handoff.md` in the current worktree; if that doesn't exist either, ask Bryan what to implement — that's the only question allowed. **Ask it the way Box mode step 5 below requires: an AskUserQuestion card, never prose.** On the box a prose question has no answer path at all, and this escape hatch is exactly where a session reaches for one — it fires when the baton is missing or does not match, which is the moment there is nothing else to go on.

## The next-step block — solo sessions only

A plan with open obligations must not end in a message Bryan has to translate into an action
himself. The closeout ends with **exactly one** paste-ready block. Blocks stay last in the message
(plan-progress rule 6), after the render and after the report.

**It is the block for the IMMEDIATE next step — never for a step sitting behind a gate that has
not run yet.** Two blocks in one message is the failure this rule exists to prevent: Bryan reads a
terminal on a phone, and "here is the next thing, and also the thing after it" is a question about
ordering, not an instruction. He said so directly on 2026-08-21, and he was right — one block, and
it is the one to run now.

**Gate 1 — are you allowed to print one at all?** Solo sessions only.

- Baton carries a `## Parallel contract` → you are a jeunr lane. Print rule 12's three lane-scoped
  lines and **no block**. A lane cannot see its siblings and the dispatcher owns what runs next; a
  lane that prints a next-step block invents a dispatch nobody scheduled and races its own wave.
- `PIPELINE_BOX=1` → **no block**. The bridge starts `/jeunc` itself; a printed block there is a
  second, competing instruction to a pipeline that already has one.

**Gate 2 — the next step after an implementation lane is `/jeunc`, not a phase.** When a plan and
ledger exist, this session's block is a `/jeunc` block. Full stop. It does not name the next
obligation, because it cannot know one: the plan's true status is exactly what `/jeunc` computes,
and a session that names a phase at closeout is answering a question it has not asked. This lane
saw its own three obligations; it did not audit the other forty-seven.

The temptation is real and specific — the ledger is right there, dependencies are readable, and a
next obligation looks obvious. It is not. On 2026-08-21 the obvious answer was `P-020`, chosen by
demoting `P-007` on the strength of a handoff sentence while the ledger's own dependency list said
`P-007` was clear. Which of those is right is a reconciliation question. **`/jeunc` owns naming the
phase, and its own paste-block rule prints it.**

Carry into the `/jeunc` block: the obligation IDs this session closed, the merged PR number, and
any status question this session could not settle — that last one is what stops the reconciliation
from inheriting this session's guess as a fact.

**When there is no plan and no ledger** (an ad-hoc mission, no obligations to reconcile), there is
nothing for `/jeunc` to do: print no block, and say in one line what the next step is in plain
words. Never invent a plan to have something to point at.

**Gate 3 — the block is a SHELL COMMAND, not a message.** Bryan pastes it into a terminal, not
into an open Claude session, so it must run as-is. One line, this exact shape, and nothing else
inside the fence:

```
cd "<repo main checkout, absolute>" && claude '/jeunc <plan slug> — read <absolute plan path> and <absolute ledger path> FIRST; PR #<n> merged closing <P-nnn, P-nnn>; reconcile every obligation and name the next one; <any status question this session could not settle>'
```

Five rules, each of which has already cost a session somewhere:

- **`cd` into the repo's MAIN CHECKOUT, not a worktree.** A next-phase worktree does not exist
  yet, so a path to one cannot be pasted. A phase that writes code forks itself on arrival —
  `CLAUDE.md` tells every session to do that with one command and never to ask first — so the
  prompt says "fork first", it does not pre-create a tree. Never run `claude-fork` at closeout to
  manufacture a path: creating a worktree captures the shell and mints a claim for a session that
  may never start.
- **Absolute paths INSIDE the quoted prompt, never only in the `cd`.** `session-handoff` learned
  this the expensive way (build `3096bb29`): a relative `.claude/handoff.md` resolves against
  whatever cwd the successor actually gets, reads a stale baton, and presents as a mission
  mismatch rather than a missing file.
- **Point at files; never paste their contents into the argument.** The plan and the ledger are
  the source, and `/jeunc` will read both.
- **No prose, no newlines, no explanation inside the fence.** Anything that is not part of the
  command gets pasted into a shell as a command. Put the reasoning above the block.
- **Exactly one block, and it is the last thing in the message.**

**This skill never declares a plan finished, and never declares one blocked.** Both are
reconciliation verdicts. If every obligation this session can see looks closed, the block is still
`/jeunc` — it is the thing that confirms it, and the render's own first rule is that the header
never says the plan is finished. If everything left looks blocked on a human, the block is still
`/jeunc`: naming the gate is its job, and it reads the whole ledger rather than this lane's corner
of it.

## Second-pass boundary (`SECOND_PASS:` mission header)

You implement and review ONE bounded lane. You never audit whole-feature claims — that is
`/jeunsp`, run once, later, by Bryan. Your job here is to leave **evidence**
good enough for it.

Read `SECOND_PASS:` from the mission header:

**The value is the first word after the colon**; anything following it is a comment for humans. The
dispatcher writes `SECOND_PASS: defer — the dispatcher owns the whole-feature boundary`, and that is
`defer`, not a malformed value.

| Value | Meaning |
|---|---|
| `defer` | Record evidence. Never start or recommend a second pass. |
| `final-feature` | This solo session IS the complete-feature boundary. |

- **Missing, unreadable, or malformed → `defer`.** Never guess.
- **A handoff containing a `## Parallel contract` is always `defer`**, whatever the header says —
  you are a jeunr lane and the dispatcher owns the boundary.
- **Never infer that your phase is the whole feature.** One merged phase is not a feature.

`/jeunsp` is `disable-model-invocation: true` — you cannot invoke it. You may only
**print** the command for Bryan to run himself.

## Step 6 detail — the LANE REPORT

Under `defer`, your closeout is the **LANE REPORT v2** block your baton carries verbatim. Copy it
from the baton; do not compose your own fields. Its evidence rules bind you:

- **"Tests pass" is not evidence.** Record exact commands and their outcomes — PASS, FAIL, or
  NOT RUN with a factual note.
- A passing command is **Test-run**. It does not prove any product claim.
- Your own "shipped" / "works" / "secure" / "private" statement stays **Claimed**. Never write it up
  as verified.
- **Do not invent enforcement paths or line numbers at closeout.** If you did not read it, it is
  Unknown.
- **Never describe another lane's work as verified.** You did not see it.

Keep the dispatcher block tight; longer supporting detail goes below it in the same notes file.

## Solo `final-feature` closeout

Only when **all** of these hold:

- `SECOND_PASS: final-feature` in the mission header, and no `## Parallel contract`.
- The PR **genuinely merged** (`gh pr view --json state,mergedAt` — not "auto-merge armed").
- Required checks **actually ran and passed**. Zero checks is NOT green; it is Unknown.
- `/jeun` left no blocker — no BLOCK, no unresolved confirmed critical or high.
- **Sibling liveness resolves to an authoritative `FREE`**, and no unfinished plan/manifest phase
  exists. See below — `UNKNOWN` is not `FREE`.

Any one failing → **stay `defer`, and still write the evidence down.** Write the same
`capture-source.md` with `Boundary status: NOT_READY` and the failing condition as its reason, then
say which condition failed and stop. A blocked boundary's evidence is what makes the blockage
legible later — the dispatcher's rule is identical ("the source is written whether or not the gate
passed"), and a `defer` that leaves nothing behind loses the session's only durable record.

Do **not** print a capture command for a `NOT_READY` solo source unless Bryan asks; the file is for
whoever picks this up, and it forces `--next audit-plan` if it is ever used.

### Sibling liveness is tri-state

The claim probe returns three answers, not two. **A missing, malformed, or unreadable claim file
means `UNKNOWN` — it is not evidence that no session exists.** It is equally consistent with a
mistyped path, a worktree that moved, or a registry that was never written.

| Result | Meaning | Solo `final-feature` |
|---|---|---|
| `CLAIMED` | a live PID holds the tree | **defer** |
| `FREE` | the registry was readable and holds no live claim | permitted |
| `UNKNOWN` | claim file missing, malformed, unreadable, or the path did not resolve | **defer** |

**Scan every OTHER worktree in the repo — never your own.** Your tree carries your own live claim;
probing it returns `CLAIMED` forever and this whole branch becomes dead code. Exclude both your
worktree path and your own PID:

```bash
SELF=$(git rev-parse --show-toplevel); MYPID=$$
GITDIR=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo UNKNOWN; exit; }
REG="$GITDIR/claude-tree-claims"
[ -d "$REG" ] || { echo UNKNOWN; exit; }          # no registry at all — not proof of absence
VERDICT=FREE
while read -r W; do
  [ "$W" = "$SELF" ] && continue                  # never probe your own tree
  KEY=$(printf '%s' "$W" | shasum | cut -c1-12); F="$REG/$KEY.json"
  [ -f "$F" ] || continue                         # registry readable, this tree unclaimed
  PID=$(jq -r '.pid // empty' "$F" 2>/dev/null) || { VERDICT=UNKNOWN; continue; }
  case "$PID" in ''|*[!0-9]*) VERDICT=UNKNOWN; continue ;; esac
  [ "$PID" = "$MYPID" ] && continue                # your own claim, wherever it was written
  [ "$PID" -gt 1 ] && kill -0 "$PID" 2>/dev/null && { echo CLAIMED; exit; }
done < <(git worktree list --porcelain | sed -n 's/^worktree //p')
echo "$VERDICT"
```

Any live sibling → `CLAIMED`. Any unreadable entry → `UNKNOWN`. Only an all-clear read of a
readable registry is `FREE`.

The distinction that matters: **a readable registry with no entry for a tree is `FREE`; an
absent or unreadable registry is `UNKNOWN`.** The old probe collapsed both into `FREE`, so a typo in
the path read as "nobody is there."

**In box mode, the bridge/tmux registry is authoritative** when reachable — query it rather than
inferring from the filesystem. **Never infer session absence from worktree existence alone**; a
worktree with no live session and a live session whose worktree was removed both exist.

**The merged precondition means this path only opens when your session actually carried the PR to a
merge** — box mode's solo sub-stop does, and so does a mission that explicitly included opening and
merging the PR. The plain off-box sequence ends at step 6 with no PR, so it stays `defer`. That is
correct, not a gap: a session that never merged anything is not at a feature boundary.

When they all hold, run this exact sequence. It is four steps and step 4 is not one of them.

**1. Write a durable source file** — outside the application repository, so it survives this
session ending:

```
~/.claude/second-pass/<repository>/<feature>/<session-id>/capture-source.md
```

Normalize `<repository>` and `<feature>` to lowercase kebab-case (`[a-z0-9-]` only, 60 chars max).
Write atomically: temp file beside it, then `mv`. `chmod 600`. No secrets, no environment values.

Field names match the LANE REPORT v2 block exactly, so one checker reads both:

```markdown
# Capture source — <feature>

Boundary status: READY
Repository: <name> · <absolute path>
Feature base SHA: <sha>   ·   Merged SHA: <sha>   ·   Final repo revision: <sha>
PR: #<n>
Prepared at: <timestamp>

**Verification actually run:** `<exact command>` → PASS | FAIL | NOT RUN — <note>
**Claims introduced or changed:** [C-01][Claimed] "<claim>" — stated in <location>   (or "none")
**Trust boundaries touched:** <auth, tenant, persistence, credential, provider, filesystem,
                               process, external action>   (or "none")
**Human-observed:** <what a person actually saw>   (or "nothing")
**Unverified or manual:** <needs device, provider, or production validation>   (or "nothing")
**Incidents during implementation:** <race, failed assumption, broken baseline, recovery>   (or "none")
**Deferred:** <excluded work and why>   (or "nothing")
Release state: merged · deployed | not deployed | unknown · flags · next intended audience
```

**On nobuu, the `deployed` half of that last line comes from one command** — never a Vercel
or Railway probe, never the workflow's job list:

```bash
node scripts/release/status.mjs --sha <merge-sha> --wait      # exit 0 = shipped
```

Report its verdict as **Test-run**, not as a product claim. `shipped: true` says production
is serving a commit that contains the merge; it says nothing about whether the feature works.
`production-site` / `production-bridge` red on **named absent secrets** is
fail-closed-awaiting-setup, so record `not deployed` with that reason rather than calling it a
failure. See `docs/release.md`.

Use the shared capture vocabulary — `Claimed` · `Test-run` · `Human-observed` · `Unknown` ·
`Deferred` — and give each claim a stable `C-nn` ID. Never upgrade a status on the way in.

**2. Validate what you wrote.** Confirm the file exists and every required heading above is present
with a real value or an explicit "none"/"nothing". A source that fails validation is not a source:
say so, stay `defer`, and stop.

**3. Print the manual command**, verbatim:

```text
NEXT — intentional second pass:
/jeunsp capture "<feature name>" --source "<absolute capture-source.md path>" --next audit-plan
```

**4. Do not invoke it.** `/jeunsp` is `disable-model-invocation: true`; you cannot,
and must not try. Bryan runs it. Printing is the whole handoff.

The file is the deliverable, not the chat text — a section that lives only in this session dies with
it, which is exactly the failure the dispatcher's notes files exist to prevent.

**You never**: declare the audit passed, predict what it will find, mark a product claim Confirmed,
select findings to implement, or produce an improvement plan. You collect evidence and stop.

## Box mode (`PIPELINE_BOX=1` — the remote-pipeline box)

The bridge sets `PIPELINE_BOX=1` in every session it spawns; when the variable is unset, this
whole section is inert and off-box behavior is unchanged. On the box:

1. **Phase markers.** Print one echo line at each of YOUR OWN step transitions — the marker
   ALONE on its own line, grammar `[[pipeline:ev=<event>]]` (optional `pr=<url>` field). Emit a
   completed marker only at the real transition — a well-formed literal anywhere else (reports,
   batons, prose) can replay through the bridge's parser as a real event. Events, at these
   moments:
   - `build/implement` — when step 3 (implementation) starts.
   - `build/simplify` — when step 4 (clean the diff) starts.
   - `build/jeun` — when step 5 (the gauntlet) starts. The nested `/jeun` and `/simplify` runs
     emit NOTHING — these lines are jeuni's own, printed around the invocations.
   - `build/pr-armed` with `pr=<url>` — right after arming auto-merge, and immediately after
     registering the PR (box-mode step 2 below).
2. **Register the PR you produced, then print `build/pr-armed`.** The registration is the
   trustworthy record that this PR came from this lane — the bridge freezes the live-test
   revision from it, and nothing else, in any repo, calls this op. Both paths below do it at the
   same moment, with the same two lines: register, then mark.

   Trigger: the moment your PR is final for this session — right after arming auto-merge, or
   right after opening the PR if your baton gates the merge (a repo with no CI arms nothing).

   ```bash
   ~/.claude/skills/bin/pipeline-sock '{"op":"register-artifact","kind":"pr","url":"<pr url>","lane":<n>}'
   ```

   - **`<n>` is your lane number: the digits of the phase token in the `/jeuni phase <P> of <slug>`
     prompt that started you, read base-10** — `phase S11` → `"lane":11`. That is the same
     derivation `jeunr-launch` used when it registered you, so the two can never disagree. A solo
     session has no lane: send `"lane":null`.
   - **Register BEFORE the marker, and print the marker afterwards whatever came back** — error,
     timeout, refusal, anything. The order is deliberate: `pipeline-sock` bounds the call at a 10s
     timeout, so registering first delays the marker by at most that; whereas a lane that prints
     its TERMINAL marker first may simply stop, and the registration that unblocks the live-test
     freeze then never happens at all. The marker is never conditional on the reply.
   - **`ok:true` does not mean registered. `pipeline-sock` exits 0 on `{"ok":true,"verified":false}`
     — read `verified` in the reply, never the exit code.** The one gate is
     `.artifact.verified == true`; everything else is a row below.
   - Registration is idempotent: the same call repeated updates the one entry rather than adding a
     second, and an already-verified repeat answers `"already":true` and spends no GitHub read.
     Never register a sibling lane's PR — it is refused, exactly as merging one is forbidden.

   | reply | what it means | what you do |
   |---|---|---|
   | `artifact.verified: true` (with or without `"already":true`) | recorded and confirmed against GitHub | nothing further — print the marker and carry on |
   | `"ok":true,"verified":false,"retryable":true` — usually `"state":"not-found-yet"`, i.e. you registered before GitHub could see the PR, which is expected and not an error | recorded, unconfirmed | run the SAME command ONCE more at your next closeout step (see below) — that work is the backoff. No sleep, no watch loop, no second retry. Report whichever state it ended in. |
   | `"ok":true,"verified":false,"retryable":false` — `auth` or `invalid-config` | recorded, and retrying cannot help | do not retry; report the sentence as needing Bryan |
   | `"ok":false` | refused — nothing was recorded | do not retry; report the sentence. Causes: wrong `lane`, a newer session holds your lane, another lane already registered that PR, a PR in a repository other than the build's (a sibling-repo lane is refused by design), a PR older than the build, or a malformed number. |
   | no JSON at all — `pipeline-sock` exited nonzero after printing `pipeline-sock: <reason>` or `timeout` on stderr (no socket, not a run-user, connection error, 10s timeout) | the bridge was never reached; nothing was recorded | treat exactly as the retryable row: one more attempt at your closeout step, then report it. Never loop. |

   **Where those reports go, and when your closeout step is** — a jeunr lane: its LANE REPORT,
   with the two non-retryable rows under **Needs Bryan**, and the retry immediately before it
   finalizes that report. A solo session has already printed its step 6 report by the time it
   registers: say it in chat, retry immediately before it starts watching its own merge, and
   raise a non-retryable failure or a refusal through **AskUserQuestion** (box-mode step 5) —
   on the box that is the only path to Bryan.

   Belt and braces: `pipeline-sock` refuses unless `PIPELINE_BOX=1` and the caller is the
   run-slot's `pipeline-run<K>` user, so this step cannot fire off the box.
3. **A jeunr lane stops at pr-armed.** If your baton carries a `## Parallel contract` (you are a
   jeunr lane): follow the baton's arm-and-stop sequence exactly; your one marker delta is to
   register (box-mode step 2) and then print `build/pr-armed` with `pr=<url>` right after arming
   — or right after opening the PR, if your baton gates the merge and there is nothing to arm.
   That marker is your TERMINAL marker. Never print `merged`: the dispatcher observes merges
   and emits it with your lane number.
4. **Solo sessions gain a final sub-stop.** No baton Parallel contract (you are the build's only
   car, spawned from a plan gate): after step 6's report — open the PR → **read
   `autoMergeRequest` first, and if it is already non-null leave it alone — a sibling lane
   armed it, and re-arming is not idempotent thinking, it is two owners** → arm auto-merge
   (`gh pr merge <N> --squash --auto --delete-branch`; zero checks is NOT green — a repo with no
   CI means open the PR UNARMED and say Bryan merges it) → register (box-mode step 2, with
   `"lane":null`) → print the pr-armed marker → Monitor YOUR OWN merge, armed or not (a
   background watch on the PR's merged state; jeunr's never-poll rule is a wave-mode rule —
   solo has no dispatcher) → when it merges — by
   auto-merge or by Bryan's hand — print the bare `merged` event as your terminal marker (no
   lane field — solo has no lane) → idle.

   **On the box, the terminal marker moves the build to Closeout, not Live-test or Complete.**
   The bridge starts a fresh `/jeunc`, which reads the original obligation ledger and then starts
   `/jeunsp` only when every item closes. Do not run the manual `capture-source.md` path in this
   session; the bridge-owned fresh sessions replace it and avoid letting the builder certify itself.
5. **Any question for Bryan goes through AskUserQuestion** — the bridge relays cards to his
   phone; a question asked as prose has no answer path on the box.

   **Every option must leave you with a next action you can take yourself.** The test is not who
   decides — it is what happens *after* Bryan picks. An option he answers and you then act on is
   exactly what these cards are for. An option whose **execution** needs another actor — a file
   only another run-user can read, a command only Bryan's shell can run — is a trap: picking it
   leaves you nothing to do but print instructions and end the turn, and on the box a turn that
   ends is a session that is gone and a build that strands. Build `7d0f6ef3` died precisely here:
   the card was well-formed, but its second option ("get the plan file copied somewhere readable")
   was unsurvivable by construction, so the lane printed a `cp` command as prose and ended. If the
   only remedy is outside your reach, do not list it as an option: park through your role's blocked
   marker instead and ask the question whose answer you *can* act on. A parked build sets `blocked`
   and is **retryable**; a stranded one is not.
6. **DATABASE_URL is the box dev DB** — same shared-backend rules as any worktree: no seeds, no
   migrations, no destructive fixtures.
