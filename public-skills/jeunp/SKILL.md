---
name: jeunp
description: Use when Bryan types "/jeunp" followed by a goal or feature idea to run a planning-only session — shorthand for "fable-mode plan it, run the plan through the /jeun gauntlet, then hand off to a fresh Claude or Codex implementation session".
---

# /jeunp — plan-session shortcut

A macro. Everything after `/jeunp` is the goal to plan. Expand it into this exact sequence — do not ask what to do first:

1. **Load fable-mode.** Invoke the `fable-mode` skill before anything else. This is a PLANNING session under its discipline: investigate the real code, surface unknowns, and produce a concrete plan (capture it durably — e.g. `~/.claude/plans/<slug>.md` or the worktree's `.claude/` — not just chat). **Under `PIPELINE_BOX=1` that choice is not free: fork first and write it to `<worktree>/.claude/plans/<slug>.md` — see Box mode below, before you write anything.**
2. **Step 0.5 — brainstorm if underspecified.** Before drafting the plan: if the goal has ambiguous scope, competing approaches, or unstated constraints, run a short structured brainstorm first (`grill-me` style — a handful of targeted questions, answers checkpointed into the plan doc's header) so the plan isn't built on a guessed framing. Skip this when the goal is already concrete — don't grill Bryan on a plan that doesn't need it. "brainstorm this" forces it regardless of how concrete the goal looks.
3. **Run the plan through the gauntlet.** Invoke the `jeun` skill against the PLAN (critique mode): attack assumptions, verify claimed file/behavior facts against source, rank findings. Save the critique to `<worktree>/.claude/jeun-review-<slug>-plan.md` (**under `PIPELINE_BOX=1`, to `<worktree>/.claude/plans/jeun-review-<slug>-plan.md` instead — that top-level path is git-TRACKED in nobuu and would ship the verdict into the PR; see Box mode**). Fix the plan for confirmed critical/high findings and note the rest.
4. **Freeze the whole-plan obligation ledger.** After the gauntlet changes the plan, write `<plan path>.ledger.json`. Include every promised outcome—not only dispatchable code: tests, manual validation, operations, decisions, rollout, future work, and anything the plan calls deferred. Stable IDs are `P-001`, `P-002`, … and never change after handoff. Each item carries `title`, `kind`, a falsifiable `acceptance`, `dependencies`, conservative `autoEligible` (true only for bounded work already approved by this plan that needs no human/external action), and a `stage` (below). Format:
   ```json
   {"version":1,"source":"<absolute plan path>","fingerprint":"sha256:<plan file hash>","obligations":[{"id":"P-001","title":"…","kind":"code","stage":"closeout","acceptance":"…","dependencies":[],"autoEligible":true}]}
   ```
   Allowed kinds: `code`, `test`, `manual`, `ops`, `decision`, `rollout`, `validation`, `future`, `deferred`. Maximum 50 compact obligations. Validate with `jq -e`; never collapse a non-code item into prose outside the ledger.

   **This ledger is what every later plan-progress render reads** (`references/plan-progress.md`) — in this session, in every `/jeuni` and `/jeunr` that follows, and in `/jeunc`. An outcome that is missing from it is invisible for the rest of the plan's life: nothing downstream will ever list it, chase it, or notice it never happened.

   **`stage` — when this obligation can honestly be checked.** One of `closeout` | `live-test` |
   `owner-review`, spelled exactly that way. The bridge reads a missing `stage` as
   `closeout`, but **emit it explicitly on every obligation anyway**: an implicit default is
   invisible to whoever reads the ledger six weeks later, and this ledger exists because implicit
   things kept getting treated as decisions.

   - **`closeout`** — checkable from the merged code alone. The default, and most obligations.
     Closeout does not advance while any of these is open.
     *`P-001` — "A cross-tenant request is refused by an automated test."*
   - **`live-test`** — needs the running preview app: a rendered screen, a real interaction, a
     round trip. Cannot honestly be checked from code.
     *`P-004` — "The coach bar appears within 3s of call answer and is legible in dark theme."*
   - **`owner-review`** — needs Bryan: a decision, an ops action, a judgement no agent may make.
     *`P-007` — "Bryan sets the production Deepgram key in Railway."*

   `stage` is not `kind`. A `code` obligation whose only honest proof is a rendered screen is
   `kind: "code", stage: "live-test"`.

   **A later stage is a deferral, not a discount.** A non-`closeout` obligation stays **open**,
   keeps its `acceptance` text byte-identical, and must still be closed — it only stops blocking
   the *earlier* gate. Reaching for `live-test` to get past a red closeout is misuse: if the merged
   code alone can falsify the acceptance text, the stage is `closeout`, and a failing check means
   fix the work, not restage the obligation.
5. **Do NOT implement.** No feature code gets written this session. The implementation happens in a fresh session.
6. **Classify the ending, then hand off.** **First, the same gate either path must honor:** if step 3's critique left unresolved CRITICAL or HIGH findings, STOP here — put "BLOCKED — needs Bryan's approval" at the top of the plan doc and ask the exact question(s), and skip straight to that instead of anything below. (This mirrors `session-handoff`'s own mode-2 gate; the `/jeunr` branch has no such gate of its own, so jeunp must enforce it before recommending either path — it is otherwise the one door that skips it.) Otherwise, ask: would `/jeunr` ACCEPT this plan under its own rules — ≥3 phases total, ≥2 of them independent AND dispatchable (jeunr's own filter: forkable code work in this repo, not human/ops-only, planning-only, or off-repo), ≤12 phases, not fully sequential (`~/.claude/skills/jeunr/SKILL.md` "When to use / when to refuse")? **Render the plan's progress first, above the recommendation and above any block** — the full view from `references/plan-progress.md`: the header `0 of <N> merged/reported · 0 verified closed`, then one numbered line per `P-nnn` obligation, every one of them `⬜` because nothing has been implemented yet, then the legend and footer. This is the numbered list of the plan Bryan asked for, and it is printed once, here. Nothing is probed for status: at the end of a planning session there is no status to probe. Then produce one recommendation, one stated reason, and one exact successor command:
   - **Yes** → recommend `/jeunr <plan path>` instead of a single-session handoff, with the one-line reason ("6 phases, 4 independent — jeunr adds real wall-clock here"). The successor command is `/jeunr <absolute plan path>`. Do not also invoke `session-handoff` — jeunr reads the plan file directly and writes its own per-phase batons.
   - **No** → invoke the `session-handoff` skill as before. Because a plan + critique exist, it runs in Plan → Implement mode and writes `<worktree>/.claude/handoff.md`. The successor command is the exact `/jeuni …` command from that handoff. **The handoff's `## Key files` must name the absolute plan path**, because that is the only way the implement session finds the ledger beside it (`references/plan-progress.md` rule 9) — without it, every later render falls back to phases-only and the plan's non-code obligations stop being tracked.
   - **Claude off-box only:** render the exact successor command as one shell-runnable paste block: `cd "<repo path>" && claude --model fable "/jeunr …"` for a `/jeunr` successor, `cd "<worktree>" && codex -m gpt-6-astra "/jeuni …"` for a `/jeuni` successor (`fable-mode` → "Who runs which stage"). Once WS-A's tab auto-open has landed, also offer to open that next tab yourself:
     ```bash
     ~/.claude/bin/jeunr-launch --adhoc <slug> "<slug> — next session" <cwd> '<the exact block above>'
     ```
     Same gate as any dispatch action — only after Bryan confirms, never before. **The block is for a FRESH tab** (same rule as every `/jeunr` starter block, `jeunr/SKILL.md` Starter block template): if this planning session is itself sitting in the directory named in the block, tell Bryan to close or leave this tab first — tree-guard is filesystem-scoped, and a still-open tab in that worktree blocks the very session being dispatched into it.
   - **Codex desktop off-box only:** do not print a Claude shell block and do not ask Bryan to copy, paste, or separately confirm opening the successor. A `/jeunp` invocation authorizes creation of exactly one successor task after the critique gate passes. Follow `session-handoff`'s host-aware successor contract and use the Codex task tools directly:
     1. If task tools are not directly visible, discover the deferred Codex task tools by name first. Prefer the repository project plus a fresh worktree for `/jeunr` or any successor that should be isolated; pass the exact successor command as the initial prompt.
     2. For `/jeuni` that must continue in the current worktree, prefer a same-directory fork when that tool is available. Otherwise create the successor from the prepared working-tree or branch state without losing the absolute baton path. Never silently start from an unrelated default branch.
     3. Wait for the new task to acknowledge the plan or baton before ending. If setup returns only a `clientThreadId`, resolve the created task with the task-list tool; never pass a client id to tools requiring a thread id.
     4. Report the created task with the app's `::created-thread{...}` directive. If task-tool discovery is unavailable, fails, or returns no usable create-task tool, fall back to the Claude paste block and state why automatic task creation was unavailable. Never emit both forms.
   Then STOP — handoff means stop. Claude ends with the one paste block; Codex ends after the created task acknowledges. Never emit both forms.

If nothing follows `/jeunp`, ask Bryan what to plan — that's the only question allowed before starting.

## Box mode (`PIPELINE_BOX=1` — the remote-pipeline box)

The bridge sets `PIPELINE_BOX=1` in every session it spawns; when the variable is unset, this
whole section is inert and off-box behavior is unchanged. On the box, seven deltas:

1. **Phase markers.** Print one echo line at each of YOUR OWN transitions — the marker ALONE on
   its own line, grammar `[[pipeline:ev=<event>]]`. Emit a completed marker only at the real
   transition — a well-formed literal anywhere else (plan docs, critique files, prose) can
   replay through the bridge's parser as a real event. Events, at these moments:
   - `plan/brainstorm` — when step 2's brainstorm starts (or, if skipped, when planning starts).
   - `plan/gauntlet` — when step 3 hands the plan to the `/jeun` gauntlet. The nested `/jeun` run
     itself emits NOTHING — this line is jeunp's own, printed around the invocation.
   - `plan/blocked` — when step 6 stops at "BLOCKED — needs Bryan's approval". It is a flag, not
     a phase; if Bryan's answer unblocks you, keep going — your next plan marker clears it.
   - `plan/done` — your TERMINAL marker: after the handoff is written and the successor is wired,
     the last thing before idling.
2. **Fork FIRST — the worktree is the only shared ground.** Before writing ANY artifact, fork:
   `bash ~/.claude/bin/claude-fork <slug>`. This ordering is load-bearing and is *not* what
   happens today: `tree-guard` blocks writes **inside** a tree, and `~/.claude/plans/` is outside
   every tree, so a box plan session can write its whole plan before it ever forks. Each run-slot
   runs as its own `pipeline-run<K>` user whose home is `0710` — a successor running as a
   DIFFERENT run-user cannot even traverse it, so anything left in `~` is invisible to whoever
   implements the plan. That stranded build `7d0f6ef3`. The worktree, by contrast, is
   `drwxrwsr-x` group `pipeline` (setgid) and every run-user is in that group. If the fork cannot
   be made, **park** (`plan/blocked`) — never fall back to `~`, which is the failure this rule
   exists to remove.

   **All four artifacts go to `<worktree>/.claude/plans/`:**
   - plan → `<worktree>/.claude/plans/<slug>.md`
   - `/jeun` critique → `<worktree>/.claude/plans/jeun-review-<slug>-plan.md`
   - ledger → `<worktree>/.claude/plans/<slug>.md.ledger.json`
   - review contract → `<worktree>/.claude/plans/<slug>.review-contract.json`

   That exact directory, because every alternative is wrong: `~/.claude/plans/` and
   `~/.claude/runs/` are behind the 0710 wall, and `<worktree>/.claude/jeun-review-*.md` is
   git-TRACKED in nobuu and would ship the verdict into the PR. Nothing under `.claude/plans/` is
   tracked, so ONE directory exclude covers all four:

   ```bash
   git check-ignore -q .claude/plans || \
     echo ".claude/plans/" >> "$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
   ```

   A **directory** entry, never per-file — per-file is exactly why `?? .claude/plans/` is dirty in
   a live box worktree right now. `--git-common-dir` is deliberate: it resolves to the main repo's
   `.git` from every worktree, so one write covers them all. Never the tracked `.gitignore`.

   **Rewire every path you hand onward** — this is the seam that makes or breaks the fix. The
   baton's "Key files", the `/jeuni …` or `/jeunr <abs plan path>` command sent to
   `spawn-successor`, and the ledger's `source` field must ALL be the worktree path. A baton that
   faithfully lists `~/.claude/plans/<slug>.md` is precisely the artifact that stranded `7d0f6ef3`.

   **A consequence, by design — do not "fix" it later:** a worktree `source` resolves inside the
   build's own repo dir, so the bridge's `verifyPlanSource` becomes a real tamper check instead of
   a permanent `unverified`. A plan edited AFTER the ledger freezes now gets registration refused
   as a fingerprint mismatch. Freeze after the gauntlet — step 4 already orders it that way — and
   don't restage.
3. **Register the obligation ledger before any successor.** The bridge is the cross-run-user
   source of truth; a path in this session's home is not. Send the validated JSON from step 4:

   ```bash
   ~/.claude/skills/bin/pipeline-sock "$(jq -c '{op:"register-plan",ledger:.}' <absolute-ledger-path>)"
   ```

   A refusal is a hard `plan/blocked`: do not spawn implementation and do not print `plan/done`.
   Registration must succeed even when every implementation phase is dispatchable—non-code work is
   exactly what the later `/jeunc` session exists to keep visible.
4. **Then author the review contract and register it too — same gate.** The ledger says what must
   be BUILT; the contract says what evidence would prove it WORKS, and it is what decides which
   surface Bryan reviews on. **Read `~/.claude/skills/jeunp/references/review-contract.md` before
   writing one** — the shape, the six methods, the two environments, the refusal rules, and two
   traps that pass validation and still mean nothing (a `rung` scale INVERTED from `/live-test`'s,
   and a pinned viewport) are all there, and none of them are guessable. Validate with `jq -e` the
   way step 4 validates the ledger, write it to
   `<worktree>/.claude/plans/<slug>.review-contract.json`, then:

   ```bash
   ~/.claude/skills/bin/pipeline-sock "$(jq -c '{op:"register-review-contract",contract:.}' <absolute-contract-path>)"
   ```

   You register it `proposed` and it stays that way — **never accept a contract, and never ask
   Bryan to accept one, in a plan session** (the reference's "Never accept early" says why, and
   names the one skills-repo exception).

   A refusal is a hard `plan/blocked`, same as the ledger; the reply names the field it refused,
   so fix and resend before parking.
5. **Gates are buttons.** Ask step 6's BLOCKED question(s) — and any Needs-Bryan decision — as an
   **AskUserQuestion** call, never prose: the bridge relays the card to Bryan's phone, where
   prose has no answer path.

   **Put the plan-progress compact line INSIDE the card's question text**, never above the card
   (`references/plan-progress.md` rule 11a). The phone's card is scraped from the pane's tab bar
   downward, and same-turn prose is not flushed to the transcript until the card is answered — so
   a line printed above a card reaches Bryan only after he has already decided.

   **And every option must leave YOU with a next action you can take yourself.** The test is not
   who decides — it is what happens *after* Bryan picks. An option he answers and you then act on
   is exactly what these cards are for ("ship it / hold it", "option A / option B"). An option
   whose **execution** needs another actor — a file only another run-user can read, a command only
   Bryan's shell can run — is a trap: picking it leaves you nothing to do but print instructions
   and end the turn, and on the box a turn that ends is a session that is gone and a build that
   strands (`7d0f6ef3` died exactly here). If the only remedy is outside your reach, do not list it
   as an option: **park** through `plan/blocked` instead and ask the question whose answer you
   *can* act on. Parking beats offering because a parked build sets `blocked` and is **retryable**;
   a stranded one is not.
6. **Approve wires a spawn.** Off-box, step 6 prints a paste block for a tab Bryan opens by hand;
   on the box nobody pastes. On approval, call `spawn-successor` over the box-local socket with
   the successor's command — jeunp is the only actor that knows the baton:

   ```bash
   ~/.claude/skills/bin/pipeline-sock '{"op":"spawn-successor","successorCommand":"<the /jeunr or /jeuni command>"}'
   ```

   - `successorCommand` is the SLASH-COMMAND ONLY (`/jeunr <abs plan path>`, or the
     session-handoff starter block's `/jeuni …` command) — never a `cd … && claude …` shell
     line. The bridge spawns it cwd'd at the repo's main checkout, so every path inside the
     command must be absolute (plan file, baton worktree). **Both emitting templates already
     write the baton path absolute** (`session-handoff/SKILL.md` Mode 2, `jeunr/SKILL.md`'s
     starter block), so dropping the `cd … &&` prefix is the whole transformation — do not
     rewrite the paths by hand, and do not accept a template that still says
     `read .claude/handoff.md`. That relative form resolves against the MAIN CHECKOUT here, and
     the stale baton it finds reads as a mission mismatch: the successor stops and asks a
     question nothing on the box can answer. Build `3096bb29` died that way.
   - The bridge spawns the successor under YOUR build (role derived from the command — never
     passed by you) and QUEUES when all run-slots are busy: a `"queued":true` reply is success —
     do not retry it.
   - Then print your terminal marker and idle. Never open tabs on the box (`jeunr-launch
     --adhoc` is the off-box path only).
7. **DATABASE_URL is the box dev DB** — same shared-backend rules as any worktree: no seeds, no
   migrations, no destructive fixtures.
