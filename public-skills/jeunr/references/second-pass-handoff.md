# Second-pass handoff — evidence contract, compatibility, templates

Read this at an **integration gate**, not at dispatch. `SKILL.md` carries ownership, timing and
stopping rules; the detail lives here.

The dispatcher collects evidence and establishes the final revision. It never audits claims. The
audit is `/jeunsp`, run once by Bryan, after this.

---

## 1. Epistemic status — the one rule everything else serves

Every fact folded into the source keeps the status it arrived with:

| Source | Status |
|---|---|
| A lane says "shipped" / "works" / "secure" / "private" | `Claimed` |
| A command ran and passed | `Test-run` |
| A person actually observed the behavior | `Human-observed` |
| Nothing established it | `Unknown` |
| Excluded by a scope decision | `Deferred` |

**Never upgrade a lane self-report into a confirmed guarantee.** A lane reviewing its own diff with
`/jeun` is exactly the self-report the second pass exists to challenge. "All lanes green" means
every lane believed itself correct; it is not evidence the feature's claims hold.

**This is the *capture* vocabulary — the only one the dispatcher may use.** The audit vocabulary
(`Confirmed` · `Partially enforced` · `Contradicted` · `Not evidenced` · `Not applicable`) belongs
to `/jeunsp` alone. Never write `Confirmed` in a source file; that word is a
conclusion the dispatcher has not earned and is not permitted to draw.

**Give each claim a stable ID** — `C-01`, `C-02`, … — assigned once in the source and never
renumbered. The dossier, audit, improvement plan, acceptance tests, and implementation report all
refer to the same ID, so three artifacts cannot describe "the tenant thing" and leave nobody able to
prove they meant the same claim.

Missing CI is `Unknown`, never green. Zero checks configured is `Unknown`, never green. A skipped
check, a manual validation nobody performed, and a live/provider test nobody ran are all open items,
never satisfied ones.

---

## 2. LANE REPORT v2 — evidence fields

v2 = every v1 field, unchanged and still mandatory, plus these. The verbatim block lives in
`SKILL.md`'s baton Completion contract; lanes copy it from their baton.

| Field | Holds |
|---|---|
| `Evidence head` | `<branch>@<exact SHA>` — the revision the lane's claims describe |
| `Verification actually run` | exact commands → PASS \| FAIL \| NOT RUN, with a factual note |
| `Claims introduced or changed` | precise product / security / privacy / cost / operational claims, each tagged `[Claimed]` with where it is stated |
| `Trust boundaries touched` | auth, tenant, persistence, credential, provider, filesystem, process, external action |
| `Human-observed` | only what a person actually saw |
| `Unverified or manual` | needs independent, device, provider, or production validation |
| `Incidents during implementation` | races, failed assumptions, broken baselines, workarounds, recoveries |
| `Deferred` | excluded work and the reason |

Rules the lane is bound by (also stated in `jeuni/SKILL.md` — "Step 6 detail"):

- **"Tests pass" is insufficient.** Exact commands, exact outcomes.
- A passing command is `Test-run`; it proves the command passed, not any product claim.
- **Do not invent enforcement paths or line numbers at closeout.** Unread is `Unknown`.
- **Never describe another lane's work as verified.**
- Keep the dispatcher block concise; long-form detail goes below it in the same notes file.

`Evidence head` matters because a lane's branch moves after its report — a freshen, a rebase, a
merge commit. The SHA is what makes its claims locatable later.

---

## 3. Compatibility — reading older reports

140+ lane reports already exist across 9 active runs, in four header spellings, all unversioned.
They must keep working.

**Detection is two-part, and the second part is what you act on.** The heading tells you what the
lane intended (`## LANE REPORT` with `v2` = v2; any other spelling — unversioned, v1, variant — is
legacy). **What the dispatcher does keys on whether the evidence fields are actually present**, not
on the heading string. Heading spellings already drift — four exist in the wild — so never let the
string alone decide.

**You may only fail a lane for evidence it was actually asked for.** A lane dispatched with a v2
baton was asked; a legacy lane never was. That, plus reachability, decides everything.

**When you cannot tell which baton a lane got, treat it as NOT asked.** Batons live in worktrees
that get cleaned up, and the manifest has no baton-version column — so at a final gate the deciding
fact is often unrecoverable. Default to accept-and-record-`Unknown`. Failing a lane on a guess
punishes exactly the lane that adopted the new format, which teaches lanes not to adopt it.

Gate failure requires **all three**: the lane was asked (v2 baton) **and** evidence fields are
absent **and** the lane is reachable. Any one unproven → accept, `Unknown`, record the gap.

| Report | Lane | Continue mode does |
|---|---|---|
| complete v2 | either | fold normally |
| partial v2 | **reachable** | **ask the lane to finish it** — gate failure until it does |
| partial v2 | **unreachable** | accept; absent fields → `Unknown`; **record an evidence-loss incident** |
| **entirely missing** | **reachable** | **ask the lane to write it** — gate failure until it does |
| **entirely missing** | **unreachable** | create an **`Unknown` placeholder** at `recovered/unknown-<lane>.md` (never in `notes-<lane>.md`); **record a missing-report incident** |
| legacy / v1 baton | either | accept; absent fields → `Unknown`. **Never a gate failure** — never asked |

**No unreachable lane deadlocks the gate forever.** A merged lane whose session is gone cannot be
asked for anything. The honest outcome is `Unknown` plus a recorded incident — never a gate that can
never close. Both incident types belong in the source's `## Incidents` section; an evidence gap that
nobody wrote down is indistinguishable from an evidence gap that never existed.

### Where a placeholder goes

**Never into `notes-<lane>.md`.** That file has exactly one writer — that lane's session — and the
no-races property depends on it. A dispatcher writing there also disguises reconstruction as the
lane's own testimony, which is the one thing this evidence chain exists to prevent.

Dispatcher-created placeholders live under a clearly dispatcher-owned path:

```
~/.claude/runs/<slug>/recovered/unknown-<lane>.md
```

The placeholder states: the lane, its PR and merged SHA if known, that no report was ever written,
why the lane was unreachable, and every v2 field as `Unknown`. **Link it from
`second-pass-source.md`** — in the `## Canonical source files` list beside the real notes files, and
from the `## Incidents` entry that records the loss. An unlinked placeholder is a file nobody finds.

Anything under `recovered/` is dispatcher reconstruction, never lane testimony. Keep that visible in
the filename so a later reader cannot mistake one for the other.

**The one hard stop:** if the missing contract or scope information **affects a downstream phase**,
stop that dispatch gate and ask a human. **Never guess a frozen contract** — a wrong guess is
propagated into every downstream baton verbatim and discovered three lanes later. Unknown evidence
about finished work is tolerable; an invented contract for unstarted work is not.

At the **final** gate, missing historical evidence may remain `Unknown`. Required final integration
checks must still actually pass for `Boundary status: READY` — historical gaps are recorded, not
waived.

**Per field, not per report.** A report with some evidence fields filled and others absent or blank
is handled field by field: what is there folds, what is missing follows the row above. Partial is
the common case; it is not a special one.

**Never deadlock a gate on an unreachable lane.** A merged lane whose session is gone cannot be
asked for anything; the honest outcome is `Unknown` plus a note, not a gate that can never close.
And identical content must not be treated differently because of its heading — a report that adopted
the v2 heading and stopped short is in exactly the same evidentiary position as a v1 report, so it
gets the same handling once the lane is out of reach. Punishing the lane that upgraded its format
would teach lanes not to upgrade.

For legacy reports:

- **Do not reconstruct optimistic evidence from prose — anywhere in the file.** "Tests all green",
  "fully tested", "this is secure" is `Claimed` wherever it appears: the `Shipped` line, a trailing
  paragraph, the long-form notes below the block. Only the `Verification actually run` field, with
  its exact command and outcome, produces `Test-run`. Absent that field, it stays `Unknown` no
  matter how confident the surrounding prose is.
- **Do not rewrite the old report.** Notes files have exactly one writer — that lane's session.
- **Do not break an active run** because it began before v2. Note honestly what actually happens:
  batons are written per run at each gate and are never pre-written, so a run in flight when v2
  landed becomes **mixed-format** — its earlier lanes are legacy, its later lanes are v2. That is
  expected and fine. Both are accepted, the gate never fails a lane for having started early, and
  the source records the gap.

An all-`Unknown` source is a legitimate outcome for an older run. It tells the second pass to verify
everything from source, which is what it would do anyway — it just removes the false comfort.

---

## 4. Manifest section — two orthogonal states

The section's exact shape is in `SKILL.md`'s manifest template. What matters here is why it is two
fields and who may write which.

**Readiness and capture are independent facts.** A boundary can be `NOT_READY` while capture has
already run (`NOT_READY` + `CAPTURED` — legal, and exactly what happens when Bryan audits a blocked
run), and a `READY` boundary can sit `NOT_CAPTURED` forever. A single enum could represent neither.

| Field | Values | Written by |
|---|---|---|
| `Boundary status` | `NOT_READY` · `READY` | `/jeunr` only |
| `Capture status` | `NOT_CAPTURED` · `CAPTURED` · `SKIPPED` | `/jeunsp capture` only |

**Legal transitions.** Boundary: `NOT_READY ⇄ READY` — it may go back, because a later discovery
(an undispatched phase, a check that never ran) un-establishes a boundary that was wrongly
certified. Capture: `NOT_CAPTURED → CAPTURED` and `NOT_CAPTURED → SKIPPED`, both one-way; re-capture
overwrites `Dossier path` and `Captured at` but the status does not travel backwards.

**Cross-field rules:**

- `READY` requires **all** of: every dispatchable phase merged · no active lane · no undispatched
  phase · the final combined gate passed **in every participating repository**. A required check
  that failed, is missing, was skipped, or never ran keeps it `NOT_READY` with the reason recorded.
- **`Unknown` evidence does not block `READY`; an unasked question does.** Evidence accepted as
  `Unknown` from a legacy or unreachable lane is a recorded gap, not a blocker — an all-`Unknown`
  source can still be `READY`. `incomplete lane evidence` means something narrower: a **reachable**
  v2 lane that was asked and has not answered. Ask it, then decide.
- `CAPTURED` requires **an existing completion dossier** at `Dossier path`. Printing the capture
  line is not capture.
- `SKIPPED` requires an explicit user instruction recorded in `Skip reason`. **The dispatcher never
  chooses it.**
- Capture **must compare `Source fingerprint`** against the file it actually read before writing
  anything. Mismatch → do not write; report that the source changed under it.
- Capture writes **only** its four fields. It must not touch schedules, lanes, PR state, watch
  items, the Revisions table, or any other dispatcher-owned field. All writes atomic.

**Backward compatibility.** Absence → Boundary `NOT_READY`, Capture `NOT_CAPTURED`; every
pre-existing manifest reads correctly with no edit. **Never sweep active manifests.** The temporary
single-`Status:` form maps **conservatively**, never inferring readiness from capture:
`NOT_READY`→(NOT_READY, NOT_CAPTURED) · `READY`→(READY, NOT_CAPTURED) ·
`CAPTURED`→(**NOT_READY**, CAPTURED) · `SKIPPED`→(NOT_READY, SKIPPED) — read it that way, and only
rewrite it when already writing that manifest at a gate. A legacy `CAPTURED` proves a dossier
exists, not that a gate passed; promoting it to `READY` would fabricate a certification.

**Capture attempted and refused is its own state.** When capture aborts on a fingerprint mismatch it
writes nothing, so `Capture status` stays `NOT_CAPTURED` — indistinguishable from never-attempted.
Record the refusal in `Skip reason` (`capture refused <date>: source fingerprint mismatch`) while
leaving the status alone, so a reader can tell "nobody tried" from "it tried and would not proceed."

## 4b. Preparation identity — what "once" actually buys

`Preparation id` = first 12 chars of sha256 over: the **plan fingerprint** + the **repository /
revision set** + the **final merged revision set**.

- **One source artifact per identity.** An identical, already-**validated** source for this identity
  → reuse it; do not rewrite.
- **A changed final revision set is a new identity.** **Never silently overwrite evidence describing
  a different final revision** — that destroys the only record of what the earlier boundary looked
  like. So the path is identity-scoped, not fixed:

  ```
  ~/.claude/runs/<slug>/second-pass-source-<preparation-id>.md   ← the artifact, one per identity
  ~/.claude/runs/<slug>/second-pass-source.md                    ← points at the current one
  ```

  Write the identity-scoped file first, then repoint `second-pass-source.md` at it (a copy, or a
  symlink where supported), and add a `Superseded by: <new preparation id>` line to the previous
  identity-scoped file. Never delete a superseded source.
- Record the source's SHA-256 as `Source fingerprint`.
- **The dispatcher re-validates too.** "An identical *validated* source already exists" means you
  checked: recompute the file's SHA-256 and compare it to `Source fingerprint` before reusing it.
  Mismatch → the file changed under the manifest; do not reuse it, say so, and re-derive.

**Be honest about what this guarantees.** One artifact per identity is enforceable, and re-running
after a crash is safe — it finds the validated source, reuses it, and prints again. **Terminal
output is not transactional**: a crash between writing and printing, or a lost scrollback, can drop
or repeat the line. The command is **replay-safe and idempotent**. It is not exactly-once, and
saying so would be a false guarantee.

---

## 5. The final combined integration gate

Runs once, after all PRs merge, before readiness. It establishes the final revision and whether
evidence is complete. **It does not perform the claim audit.**

**Per participating repository** — the plan may include a sibling-repo lane, so the boundary is the
**complete revision set across every repository involved**, not one `origin/main`:

1. Fetch that repository.
2. Resolve its exact final SHA.
3. Verify **its own** expected PRs are in **its own** history. **Never check a sibling repository's
   PR against the primary repository's history** — it is not there, and both possible readings of
   that absence (failure, or wave-through) are wrong.
4. Verify required CI **for that repository** against its final revision, and record the actual
   outcome.
5. Record local verification performed, and every unresolved or unknown check.

**Then once across the plan:**

6. Confirm no undispatched phase remains.
7. Confirm no lane ownership claim remains live — the **tri-state** probe (§8).

   **`UNKNOWN` at the final gate does not block `READY`; it is recorded.** A repository tree-guard
   never touched has no registry at all, and on the box the filesystem registry is not authoritative
   — so treating `UNKNOWN` as "a live lane cannot be ruled out" would make `READY` unreachable in
   normal setups, forever. That is a deadlock, not a safety property.

   Instead: if the lane's PR is **merged**, `UNKNOWN` liveness is a recorded gap
   (`liveness unverified for <lane>`) and the gate proceeds. If the lane's PR is **not merged**,
   `UNKNOWN` blocks — an unmerged lane that might still be running is exactly the case worth
   stopping for. Where the bridge/tmux registry is reachable, query it first; its answer is
   authoritative and usually resolves `UNKNOWN` outright.

   This is deliberately laxer than the two places `UNKNOWN` must block — writing a baton into a
   tree (Flow B step 5) and solo `final-feature` closeout. Those write into a tree or certify a
   boundary; this one only reads finished work.
8. Read every lane report.
9. Reconcile contract changes and scope deviations across lanes.
10. Run only **existing, approved, safe, local** combined checks. Introduce nothing new here; a gate
    is not the place to invent a test.
11. Record exact commands and outcomes.
12. Record missing CI, skipped checks, manual validation, and live/provider tests as `Unknown` or
    open — **not green**.

`Boundary status: READY` requires the gate to pass in **every** participating repository. One
sibling repo short is `NOT_READY`.

**A required integration check that fails, is missing, was skipped, or never ran → do not set
`READY`.** "Failing" and "never ran" are the same answer here: not passing. Missing is `Unknown`,
and `Unknown` is not readiness.

**Still write the source.** A blocked gate produces `second-pass-source.md` exactly as a passing one
does — the evidence is what makes the blockage legible — then records the reason and leaves the
status `NOT_READY`. Only the `READY` status is conditional. Never skip the source because the gate
failed; that discards the very material the next step needs.

---

## 6. `second-pass-source.md`

Write atomically to `~/.claude/runs/<slug>/second-pass-source.md`: temp file in the same directory,
then `mv`. Private permissions where supported (`chmod 600`). No secrets, no environment values, no
tokens — paths, SHAs, PR numbers, commands and outcomes only.

This is **source material**, not the completion dossier and not the audit. Do not duplicate
`/jeunsp`'s templates here; that skill owns them.

```markdown
# Intentional second-pass source — <feature>

## Identity
Feature · plan path · manifest path · **Preparation id** · generated timestamp.
Boundary status at preparation · reason if NOT_READY.

## Revisions — one row per participating repository
| Repository | Feature base SHA | Final merged SHA | Expected PRs | All PRs in its own history? | Required CI + actual outcome | Local verification | Unresolved/Unknown |

Five distinct revision kinds; never collapse them:
**feature base** (recorded at first dispatch) · **run/lane fork base** (per lane, at its dispatch) ·
**evidence-head** (what the lane's claims describe) · **merged PR revision** · **final repository
revision**. `unknown` is allowed for a legacy run. **Never invent a base.**

## Merged work
| Repository | Lane | Phase | PR | Merged SHA | Fork base SHA | Evidence-head SHA | Shipped self-report |

## Canonical source files
Plan · manifest · lane notes (one path per lane) · merged PRs by number ·
**any `recovered/unknown-<lane>.md` placeholders**, labelled as dispatcher reconstruction, not lane testimony.

## Claims introduced or changed
Every lane claim, retained as `Claimed`, with its lane and where it is stated.

## Verification actually observed
Exact commands/checks and outcomes, by lane and by the final gate. NOT RUN stays NOT RUN.

## Trust boundaries touched
Union across lane reports, retaining which lane touched each.

## Contract and scope changes
Frozen-shape changes, deviations, and how the gate reconciled them.

## Incidents
Implementation, orchestration, merge, test, and recovery incidents.

## Human-observed
Only actual manual observations. Empty is a normal and honest answer.

## Unknown/manual evidence
Everything not independently established — including every legacy report's missing fields.

## Deferred
Excluded work and reasons.

## Watch list
Every uncleared item and what "wrong" looks like.

## Needs Bryan
Every unresolved action or decision.

## Release state
Merged · deployed | not deployed | unknown · flags · next intended audience.

## In-flight state
Must be `none` before readiness.
```

**Watch-list and Needs-Bryan items must survive into this file.** They are the reason the manifest's
watch list outlives its lanes; a second pass that never sees them re-derives them from scratch or
misses them.

---

## 8. Lane liveness is tri-state

The claim probe has three answers. **A missing, malformed, or unreadable claim file means
`UNKNOWN`, never `FREE`** — it is equally consistent with a mistyped path, a moved worktree, or a
registry that was never written. Treating "I found nothing" as "nothing is there" is how a gate
declares a lane unreachable while its session is still running.

| Result | Meaning | Gate treats the lane as |
|---|---|---|
| `CLAIMED` | a live PID holds the tree | **reachable** — ask it |
| `FREE` | registry readable, no live claim for this tree | unreachable |
| `UNKNOWN` | registry absent/unreadable, malformed entry, or path unresolved | **reachable** — ask, or record why you could not |

```bash
W=<worktree>
GITDIR=$(git -C "$W" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo UNKNOWN; exit; }
REG="$GITDIR/claude-tree-claims"
[ -d "$REG" ] || { echo UNKNOWN; exit; }          # no registry at all — not proof of absence
KEY=$(printf '%s' "$W" | shasum | cut -c1-12); F="$REG/$KEY.json"
[ -f "$F" ] || { echo FREE; exit; }               # registry exists, this tree unclaimed
PID=$(jq -r '.pid // empty' "$F" 2>/dev/null) || { echo UNKNOWN; exit; }
case "$PID" in ''|*[!0-9]*) echo UNKNOWN; exit ;; esac
[ "$PID" -gt 1 ] && kill -0 "$PID" 2>/dev/null && echo CLAIMED || echo FREE
```

A readable registry with no entry for this tree is `FREE`. An absent or unreadable registry is
`UNKNOWN`. **In box mode the bridge/tmux registry is authoritative** when reachable — query it
rather than inferring from the filesystem. Never infer session absence from worktree existence.

## 7. What the dispatcher must never do

- Declare the intentional audit passed.
- Predict what defects it should find.
- Copy sample verdicts from `/jeunsp`'s examples.
- Select findings for automatic implementation.
- Produce the improvement plan.
- Implement intentional findings.
- Mark a product claim `Confirmed`.
- Invoke `/jeunsp` — it is `disable-model-invocation: true`. Print the line only.
- Start a nested Claude Code process, or fabricate a shell launcher for the capture step.

Collect evidence, establish the boundary, print one line, stop.
