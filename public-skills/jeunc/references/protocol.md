# Bridge plan-closure protocol

The socket derives `buildId` and `dirKey` from the caller. Never include or trust
either in a request body.

## Context reply

`{"op":"get-plan-context"}` returns `context.planLedger`, the original build goal,
PR URLs, and the prior closure state. The ledger contains 1–50 obligations:

```json
{
  "version": 1,
  "source": "/absolute/plan.md",
  "fingerprint": "sha256:<full 64-character hexadecimal digest>",
  "obligations": [{
    "id": "P-001",
    "title": "Enforce tenant scope",
    "kind": "code",
    "stage": "closeout",
    "acceptance": "A cross-tenant request is refused by an automated test.",
    "dependencies": [],
    "autoEligible": true
  }]
}
```

Allowed kinds: `code`, `test`, `manual`, `ops`, `decision`, `rollout`,
`validation`, `future`, `deferred`.

## `stage` — WHERE an obligation is satisfied

`closeout` (the default, and what a ledger frozen before stages existed reads as),
`live-test`, `owner-review`. Earliest first; the order is the whole meaning.

- **`closeout`** — yours. You are the closure session; you close it.
- **`live-test`** — the official tester's. It is what the tester exists to do, and
  the tester can close it once it runs.
- **`owner-review`** — a person's. No pipeline stage may stand in for one.

🛑 **You cannot close a `live-test` or `owner-review` obligation yourself, and
leaving one `open` PARKS THE BUILD.** Defer it — see below. A note saying "belongs
to the tester" is prose; the bridge reads `deferTo`.

## Closure submission

Every ledger ID must appear exactly once. Evidence strings are compact and factual.

```json
{
  "op": "submit-plan-closure",
  "results": [{
    "id": "P-001",
    "status": "done",
    "evidence": ["src/auth.ts:42", "npm test -- auth — PASS"],
    "note": "optional"
  }, {
    "id": "P-006",
    "status": "deferred",
    "deferTo": "live-test",
    "evidence": ["autoEligible:false live-test-stage"],
    "note": "Belongs to the tester."
  }],
  "nextAction": "Run the independent intentional second pass.",
  "reportPath": "/absolute/plan-closure.md",
  "nextCommand": "/jeuni PLAN_CONTINUATION: retrieve plan context from the bridge and finish P-004"
}
```

### `status`

`done`, `open`, `blocked`, `deferred`, `superseded`, `not-applicable`, `unknown`.

Only `done`, `superseded` and `not-applicable` count as CLOSED. Anything else
**blocks the build** unless it carries a `deferTo`.

### `deferTo` — hand it to a later stage

```
blocking = status is not (done | superseded | not-applicable)  AND  no deferTo
```

One blocking obligation parks the build at `attention` and it goes no further —
no second pass, no live-test. That is the whole cost of writing "the tester will
do it" in `note` and leaving `status: "open"`.

Rules the bridge enforces, and the error you get for each:

| Rule | Refusal |
|---|---|
| `deferTo` requires `status: "deferred"` | `only a deferred result may name a later stage` |
| Target is `live-test` or `owner-review` — never `closeout` | `must be deferred to one of: live-test, owner-review` |
| A `closeout`-stage obligation cannot be deferred at all — close it | `is a closeout-stage obligation — it must be closed, not deferred` |
| Never deferred backwards to an earlier stage | `cannot be deferred backwards, from <x> to <y>` |

So: **an obligation whose `stage` is `live-test` or `owner-review` and which you
cannot close is `status: "deferred"` with `deferTo` set to that same stage.**

Omit `nextCommand` unless every open item is marked `autoEligible` in the immutable
ledger and the work remains inside the approved plan. Only one single-line `/jeuni`
or `/jeunr` command is accepted. The bridge rejects other commands and stops
automatic continuation after three passes.

The bridge computes `closed`, `remaining`, and `fulfilled`; the model never supplies
those truth values.

## The review contract — refine it before anyone accepts it

The ledger says what must be BUILT. The review contract says what evidence would
prove it works. A plan session registered one `proposed`; it was written before a
line had merged, so its paths and its sha are **drafts**. Rewriting them is yours, and
it is the last pass the pipeline makes on its own — after you, only Bryan editing the
contract on the build screen can change it, and only until he accepts.

`jeunp/references/review-contract.md` is the authoring guide — the object's shape
and every rule the bridge enforces. Read it before you rewrite anything. Two ops, both
box-only, both to be sent before `submit-plan-closure` while this session is certainly
still alive:

```
{"op":"get-review-contract"}                       → {"ok":true,"contract":<record>|null}
{"op":"register-review-contract","contract":{…}}   → {"ok":true,"contract":<record>}
```

Send the WHOLE contract, never a patch — and **strip the five fields the bridge mints
before you send it back**: `rev`, `status`, `acceptedBy`, `supersedes`, `authoredBy`.
The record `get-review-contract` hands you carries all five, so editing that object and
returning it verbatim is refused on the first one it sees (`rev is the bridge's to mint
— a registered contract may not carry it`). The refusal is a typo report, not a verdict:
drop the five and send it again. `digest`, `weakens` and `sourceCheck` may ride along.

### What comes back, and what you do with each

| `contract` | Do |
|---|---|
| `null` | Nothing to refine. Record that in the report and carry on — this build runs the legacy tester path. Do **not** author one; that is the plan session's job. |
| `status: "proposed"` | Refine it. A proposal is replaced in place with no revision minted, so this costs nothing. |
| `status: "accepted"` | **Hands off.** Accepted is immutable and the executed argv is inside its digest, so any rewrite is refused. Still compare `argv[1]` against the merged sha: if they differ the build is stranded with no revision path — say exactly that in `nextAction` and leave it to Bryan. Do not attempt a repair. |

### The sha

Wherever a `command` check's argv carries a sha, it is **the merge commit of the
build's LAST merged PR**, written out to the full 40 hex. Not the branch tip, not the
first PR.

**Which argument that is belongs to the script, not to the bridge.** `argv[1]` is the
sha for `tools/livetest-run.sh`, whose contract is `["tools/livetest-run.sh", "<sha>",
"<test path>", …]`. Another `argv[0]` may take no sha at all, or take it elsewhere —
read that script at the merged commit before you edit its arguments. Substituting a sha
into position 1 of a script that means something else there does not refine the check,
it breaks it.

That commit is what the bridge itself will later pin as the build's frozen revision,
and the live-test record binds its evidence to that sha at both ends — so any other
commit mints a `command_run` about code the record does not claim to be about.
Derive it the way the bridge does, from the PR urls `get-plan-context` returned:

```bash
gh pr view <n> --repo <owner/repo> --json number,state,mergedAt,mergeCommit
```

Every PR must read `MERGED`; take the `mergeCommit.oid` of the one with the latest
`mergedAt`. Do not shorten it: an abbreviation passes every check here and is then
shadowed by any tag of the same name at run time, where the runner refuses rather
than guessing.

**Nothing validates this argument.** The bridge checks the shape of `argv[0]`; every
later argument gets only a length and credential screen, and nothing that could tell a
stale sha from a fresh one. So the plan session's placeholder re-registers perfectly
clean and fails when the tester runs it — long after you are gone. You are the check.

### The rest of the rewrite

- **`steps`** — for a `command` check these are argv arrays, and `argv[0]` must exist
  **in that merged commit**, so check where the implementer actually put the script or
  test rather than where the plan guessed. For a `prompt_fixture` check the executed
  thing is `fixtures`, not `steps`.
- **`fixtures`** — plain repo-relative paths, no globs, no `..`, no leading `/`.
- **`paths`** — globs allowed. Orientation only: the tester is shown them, nothing
  resolves or executes them.
- **Everything else** — `acceptance`, `rung`, `method`, `approver` — is the bar. Refine
  a draft; never lower a bar because the implementation came out thinner than planned.

⚠️ **Changing methods changes what Bryan sees.** The surface word is derived from the
contract's own methods: any `visual_compare` makes it "Before / after"; failing that, a
`fixture` environment makes it "Proved by test"; otherwise "Localhost". So adding a
visual check overrides whichever word the build would have shown — and means Bryan has
to tap. Method choice is a product decision at refinement time exactly as at authoring.

### The ordering that strands a build

🛑 **A `dirKey: "skills"` build needs an ACCEPTED contract whose `environment` is
`fixture` before the second pass returns clean.** That is the moment the bridge rolls it
onward, and a repo with no app to run goes straight to `complete` unless such a contract
is already there — accepted-but-`preview` skips too. There is no later door.
nobuu builds are unaffected.

**On such a build, `nextAction` is too late to say it.** A `fulfilled` submission starts
the second pass inside the same call, so a note Bryan reads afterwards can lose the race
to a verdict that completes the build unverified. Ask him **before you submit**, with
`AskUserQuestion` (step 5's tool — the bridge relays the card to his phone): the
contract is refined and waiting, accepting it now is what gets this build a live-test,
and not accepting it completes the build with no verdict.

**His answer is not the accept.** He accepts over the phone's write-token route, which
is a separate act from tapping your card — so read it back with `get-review-contract`
and submit `fulfilled` only once it says `status: "accepted"`. If he declines, or it
never flips, submit the state that is actually true instead. An intention is not an
external action performed; this is that rule, on the one build where getting it wrong
costs the whole verdict.

The authoring guide's "Never accept early" states the deadline at the other end — an
accept has to precede the tester run that reads it — which is the window your
`nextAction` is asking Bryan to hit.

### Before you sign off on argv

Re-read the authoring guide's "What a `command` check can actually prove today". Two of
its four limits decide whether the argv you just refined can produce a result at all: a
`dirKey: "nobuu"` build refuses today, and **`exitCode: 2` is the runner refusing rather
than a test verdict**. Refining an argv that cannot run yet is still correct; expecting
it to pass is not.
