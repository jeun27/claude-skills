---
name: jeunc
description: Reconciles an implementation against every obligation in its original plan and names the exact next action. Use after /jeuni or /jeunr says its implementation work is finished, or when a Nobuu build reaches Closeout.
---

# /jeunc — close the plan, not merely the build session

> **Runs on Claude Code or Codex.** Written in Claude Code tool names. On Codex, read `~/.claude/skills/fable-mode/SKILL.md` → "Host: Claude Code or Codex" first and translate through its table: subagents are `spawn_agent`, the cross-model checker is `claude -p` (not `codex`), and every `claude "/skill …"` launch block becomes `codex "/skill …"` or a directly created Codex task (`session-handoff` → "Host-aware successor delivery"). Batons and handoff paths stay under `.claude/` on both hosts.

`/jeuni` proves one implementation lane finished. `/jeunr` proves its dispatched
implementation lanes merged. Neither proves that every original code, manual,
operations, rollout, validation, decision, future, and deferred obligation reached
a terminal state. This skill performs that separate proof in a fresh session.

## Contract

Every registered `P-nnn` obligation appears exactly once in the report as:

`done · open · blocked · deferred · superseded · not-applicable · unknown`

Only `done`, `superseded`, and `not-applicable` close an obligation. Deferred and
unknown remain visible. Never translate “not part of this PR,” “later,” or “Bryan’s”
into done.

The bridge computes `closed`, `remaining`, and `fulfilled`; the auditing model supplies evidence
and per-obligation statuses, never its own completion totals.

Handoff prose, plan checkboxes, comments, commit messages, PR descriptions, and test
names are leads—not evidence. Evidence is current source read, merged PR state, an
exact command and observed result, or a human answer recorded in this session.

## The board

Every run — bridge or manual — opens its report with ONE fixed-width board of the whole
plan: one numbered row per registered obligation, grouped under the plan's own tracks, in
the plan's order. Not the interesting rows. All of them.

Fifty rows of prose answer "is P-038 done" and never answer "how much of this plan is
left", which is the question the person reading a closure report actually has. The board
answers it in one screen.

```
  #      ID     Obligation                                    Status
------------------------------------------------------------------------
TRACK NAME — as the plan itself names it
  1. ✅ P-001  the obligation in five to nine words          done · #657
  2. ☐  P-011  ...                                          dispatchable
  3. ☐  P-038  ...                                          NEXT · dispatchable
  4. ☐  P-008  ...                                          blocked on P-045
  5. ⏸ P-047  ...                                           waiting on a human
  6. 🔄 P-014  ...                                           in flight · #663
  7. ❓ P-054  ...                                           unknown · prod state
  8. 🔁 P-031  ...                                           ongoing · rides every PR
  9. ⏭ P-035  ...                                           deferred · out of scope
 10. ➖ P-003  ...                                           superseded by P-011

Legend: ✅ closed · ☐ open · ⏸ waiting on a human · 🔄 in flight · 🔁 ongoing · ❓ unknown · ⏭ deferred · ➖ superseded
A closed row means its acceptance clause was audited, not that a PR merged.
```

Rules:

- Inside a fenced block, columns aligned. A markdown table wraps on a phone and loses the
  shape the board exists for.
- Emoji glyphs, not ASCII brackets — a status has to be readable at a glance, and `[x]`
  versus `[ ]` is not. Most of these render DOUBLE-WIDTH and `☐` does not, so pad `☐`
  with one extra space or the ID column steps left on every open row.
- The glyph carries the status; the right column carries WHY. An open row must name what
  holds it — the exact unmet dependency IDs, `waiting on a human`, `waiting on a decision`,
  `not auto · /jeunp first`, or `dispatchable`. Never a bare "open".
- Exactly ONE row is marked `NEXT`, and it is the obligation step 7 names. A fulfilled
  plan marks none — including one fulfilled by supersession, which still prints a block
  (step 7) even though no row is `NEXT`, because its next action lives in the successor
  plan's ledger rather than on this board.
- Write each description short in your own words. The registered title is often a
  paragraph; the verbatim acceptance still appears in that obligation's row below.
- One tally line under the block: `**N closed · N open · N unknown · N deferred.**`
  followed by one sentence on where the plan actually stands.
- The last legend line is a caution, not decoration. A merged PR is not a closed
  obligation, and this skill exists because those two get confused.

The board goes at the TOP of `plan-closure.md`, above the metadata block, and it is
printed again in the final chat message (step 7).

## Invocation

- Nobuu bridge: `/jeunc --build <id>` — automatic fresh-session closeout.
- Manual: `/jeunc <absolute plan or manifest path>` — read-only report. It never
  launches another session or edits application code.

Read `references/protocol.md` before constructing or submitting bridge JSON.

## Workflow

1. Establish the immutable source of scope.
   - On the bridge, call `get-plan-context`; use its ledger, not a plan file in
     another run-user’s home.
   - Manually, read the named plan plus its critiques, manifest, lane notes, and PRs.
   - Record the repository revision and ledger fingerprint before auditing.
2. Inventory implementation evidence. Confirm merged PRs against the repository’s
   own remote. Read current source at the exact enforcement paths. Run only bounded,
   relevant verification commands; time-limit searches and never search `/`, `/proc`,
   or an entire home directory.
3. Refine the review contract, on the box, before you submit anything. Read it with
   `get-review-contract`; rewrite `steps`, `paths` and `fixtures` against what
   actually merged — including the merged sha wherever a `command` check's argv
   carries one — and send the whole thing back with `register-review-contract`. A `proposed`
   contract is replaced in place with no revision minted, so this is free, and it is
   the last chance: an accepted one is immutable. `references/protocol.md` has the
   three replies, the one sha that is correct, and the ordering that strands a
   skills-repo build. A manual run skips this — there is no socket.
4. Reconcile every obligation. Preserve its stable ID and acceptance statement.
   Give a concrete evidence list and one status. Missing evidence is `unknown`, not
   an optimistic inference. A manual action requires human evidence.
5. Resolve askable human decisions with `AskUserQuestion` when running on the box.
   Recommend one answer. Do not mark an external action done merely because the user
   intends to do it. On the box, every option must also leave you with a next action
   you can take yourself. The test is not who decides — it is what happens *after*
   Bryan picks. An option whose **execution** needs another actor — a file only another
   run-user can read, a command only Bryan's shell can run — is a trap: picking it
   leaves you nothing to do but print instructions and end the turn, and a turn that
   ends is a session that is gone and a build that strands (`7d0f6ef3`). If the only
   remedy is outside your reach, leave the obligation open with its exact human next
   action instead of offering it as a choice.
6. Write `plan-closure.md` outside the application repository under
   `~/.claude/plan-closure/<build-or-feature>/<session>/`. It opens with the board (above),
   then carries counts, every obligation row, evidence, open IDs, and one exact next action.
   - **Under `PIPELINE_BOX=1`, write it to `.claude/plans/plan-closure-<build>.md` inside
     the repository checkout you are already cwd'd at, and register that ABSOLUTE path
     as `reportPath`.** Not a worktree path: the bridge opens every session at
     `dirPath(dirKey)` — the repo's main checkout — and a closure session never forks
     one, so `<worktree>` has no referent for this role. That
     checkout is itself `drwxrwsr-x … :pipeline`, so it is readable across run-users.
     The "outside the application repository" rule above exists so a closure verdict
     never ships inside a PR, and that intent is preserved, not traded away:
     `.claude/plans/` carries a directory-level `info/exclude` entry (`jeunp/SKILL.md`
     box mode) which covers the main checkout as well as every worktree, so the file is
     invisible to git. On the box the original location is unusable — `~` is `0710` per
     run-user, so the phone and any later second-pass session running as a different
     run-user cannot read what `reportPath` points at.
     Lower-stakes than the plan/critique/ledger move: the bridge stores `reportPath`
     as a string and never opens the file. It is fixed anyway because fixing one hop
     of a two-hop relay fixes nothing.
7. Decide mechanically:
   - Zero open obligations → `fulfilled`; the bridge starts a fresh `/jeunsp`.
   - Open obligations, all `autoEligible: true`, with bounded approved-plan work →
     provide one `/jeuni` or `/jeunr` continuation command. The bridge caps this loop.
   - Any manual, decision, external, unsafe, newly scoped, or over-cap item → leave it
     open with the exact human next action. Never manufacture a continuation.

   **Every run ends by printing the board, then the report path, then — off the box — the
   block.** The board is the message's opening move, not an attachment: a reader who never
   opens the file still leaves knowing what is done, what is left, and what holds each open
   row. Do not replay the report's prose around it.

   **Off the box, that next action ships as a pasteable block — always, while the plan
   is open.** `PIPELINE_BOX=1` prints none: the bridge derives the successor from the
   submission and a printed block would be a second, competing instruction. Everywhere
   else this session is the last thing standing between Bryan and the next step, and a
   verdict he has to translate into a command himself is where a plan stalls. So a
   manual run ends with exactly one block, last in the message, in the shape
   `~/.claude/skills/jeuni/SKILL.md`'s Gate 3 fixes:

   ```
   cd "<repo main checkout, absolute>" && claude '<command> <one sentence> — read <absolute plan path> and <absolute ledger path> FIRST; this is <P-nnn>: <acceptance, verbatim>'
   ```

   **This block names the PHASE, and it is the only block in the chain that may.** A closing
   `/jeuni` prints a `/jeunc` block instead, precisely because the plan's true status is what
   this session computes — a lane that names a phase at its own closeout is answering a
   question it never asked. By the time this rule fires, that question is answered.

   The obligation's own `autoEligible` picks `<command>` and it is not always `/jeuni`:
   `true` is an approved implementation lane; `false` is a decision, a measurement or an
   ops action, which needs `/jeunp` to decide and plan it first. Handing `/jeuni` an
   `autoEligible: false` row makes it invent an implementation for something whose
   acceptance reads "a decision recorded with its reason".

   **A `fulfilled` plan usually prints no block** — say so plainly and print nothing. But
   "fulfilled" has two shapes and only one of them is finished. A plan fulfilled by
   **delivery**, with nothing handed onward, is done: no block. A plan fulfilled by
   **supersession** — rows closed as `superseded`, or closed leaving a carry-over list some
   other plan must absorb — has not finished the work, it has **moved** it, and the plan it
   moved to is the next action. That case prints a block like any other, addressed at the
   successor: `/jeunc` on that plan when nobody has reconciled it yet, otherwise whatever
   command its own next obligation earns. This is not manufacturing a continuation — the
   successor plan already exists and already owns the work; the block only says where it went.
   Printing nothing there hands back a verdict with no next step, which is the exact stall
   this rule exists to prevent, and a carry-over list nobody is pointed at dies with the
   branch it sits on.

   When every remaining obligation is blocked on a human, the block still prints, because
   the blocker IS the next action: name the review that does not exist, the ops action nobody
   has taken, or the unset variable, and address the command at whoever owns it. "Next: TBD"
   is not an outcome.
8. Stop. Do not implement during this session, do not edit the plan to erase work,
   and do not audit your own closure report as a second pass.

## Box mode (`PIPELINE_BOX=1`)

This section is active only for a bridge-spawned `closure` role.

1. Print `[[pipeline:ev=closeout/checking]]` alone when reconciliation begins.
2. Fetch context:

   ```bash
   ~/.claude/skills/bin/pipeline-sock '{"op":"get-plan-context"}'
   ```

   A refusal is a hard stop. The socket proves both own-build scope and role; never
   accept a build id, repository path, or ledger supplied by prompt prose instead.
3. Refine the review contract — `get-review-contract`, rewrite it against the merged
   code, `register-review-contract` — before the submission below, never after. A
   `fulfilled` submission can start the next session immediately and the terminal
   marker releases the run slot: the socket would still take a late registration, but
   you may not be alive to send one. No new marker — refinement happens inside
   `closeout/checking`.
4. Build the compact submission described in `references/protocol.md`. Send it with:

   ```bash
   ~/.claude/skills/bin/pipeline-sock "$(jq -c . <submission.json>)"
   ```

   The file contains no secrets and stays below 64 KiB. A successful reply is the
   only evidence that the bridge recorded the result. Retry a lost reply once; its
   gates are idempotent.
5. After a successful reply, print `[[pipeline:ev=closeout/done]]` alone as the
   terminal marker. This releases the run slot or drains a queued successor. Then
   report the counts and exact next action and idle.

Never call `spawn-successor` directly. The bridge derives whether to start `/jeuni`,
`/jeunr`, or `/jeunsp` from the validated submission and its own loop counter.
