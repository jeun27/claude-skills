# Authoring a review contract

The ledger says what must be BUILT. The review contract says **what evidence would prove it
works** — the bar the live-test session is judged against, and the thing that decides which
surface Bryan sees when the build reaches him. Read this before writing one: every rule here except
the surface table is enforced by the bridge today, and a contract that breaks one is refused at the
socket, not repaired.

You register it **`proposed`**. Nobody accepts it in a plan session — see "Never accept early".

## The shape

One object. A whole worked contract for a backend change:

```json
{
  "environment": "fixture",
  "source": "<worktree>/.claude/plans/<slug>.md",
  "fingerprint": "sha256:50d858e0985ecc7f60418aaf0cc5ab587f42c2570a884095a9e8ccacd0f6545c",
  "changeSurface": {
    "changes": [
      "The plan session registers a review contract for every pipeline build",
      "protocol/manifest.json declares the op the plan role now calls"
    ],
    "risks": ["A malformed contract refuses at the socket and parks the build"]
  },
  "checks": [
    {
      "id": "C-001",
      "title": "The contract round-trips through the socket",
      "method": "command",
      "steps": [["tools/livetest-run.sh", "<merged sha>", "bridge/test/review-contract.test.mjs"]],
      "acceptance": "The runner exits 0 - a proposed contract registers and reads back at rev 1.",
      "rung": 3,
      "evidenceRequired": [{ "kind": "command_run", "min": 1 }],
      "approver": "ai",
      "risk": []
    }
  ]
}
```

- `checks[].id` is `C-001`, `C-002`, … — that exact spelling, unique, positional (the order is
  what Bryan reads on his phone).
- `title`, `acceptance`, `steps`, `rung`, `evidenceRequired`, `method` are all required on every
  check. `fixtures`, `paths`, `secretRefs`, `risk`, `approver` are optional.
- `changeSurface.changes` may not be empty — a contract that names no change is a contract about
  nothing. `risks` may be.
- `source` + `fingerprint` go together or not at all. Both name the plan file. Copy the
  fingerprint straight out of the ledger you just wrote — `jq -r '.fingerprint'
  <worktree>/.claude/plans/<slug>.md.ledger.json` — rather than re-hashing it. Then **do not edit
  the plan afterwards**: the bridge re-hashes the file and refuses a mismatch, exactly as it does
  for the ledger.
- ⚠️ **`source` is the ABSOLUTE worktree path — the same value the ledger's `source` carries.** The
  bridge resolves it against the repo's MAIN CHECKOUT, not against your worktree, and your
  worktree lives inside that checkout: an absolute worktree path resolves and comes back
  `verified`, while the natural-looking relative spelling resolves to a file in the main checkout
  that does not exist and comes back `unverified`. Measured, not assumed. `unverified` is not a
  refusal — it just silently costs you the tamper check the fingerprint exists for.
- `secretRefs` are `secret://name` REFERENCES. A literal credential anywhere in authored text is
  refused, not scrubbed.

## Picking the method

Six, and the set is closed. Each one forces the evidence in the right-hand column whatever
`evidenceRequired` says; naming a method is supposed to cost something.

| Method | Proves | Forced evidence | Needs the app running |
|---|---|---|---|
| `command` | a test, a script, a build gate | `command_run` ×1 | no — the bridge runs it |
| `prompt_fixture` | model/prompt behaviour against pinned inputs | `fixture_run` ×1 | no — the bridge runs it |
| `http_contract` | an endpoint's request/response shape | `http_exchange` ×1 | **yes** |
| `browser_journey` | a real user path through the UI | `http_exchange` ×1 + `screenshot` ×1 | **yes** |
| `visual_compare` | a visual change, before ↔ after | `screenshot` ×2 **+ a viewport** | no |
| `inspection` | a judgement nothing can execute | `note` ×1 | no |

Rules of thumb: a backend or tooling change is a `command`; a behavioural change a user hits is a
`browser_journey`; a look-and-feel change is a `visual_compare`; `inspection` is the last resort
and costs you the AI approver.

**`command` steps are argv arrays, never shell strings.** `steps` for a `command` check is a list
of argv lists — `[["tools/livetest-run.sh", "<sha>", "<test path>"]]`, not
`["tools/livetest-run.sh <sha> <test path>"]`. `argv[0]` must be a plain repo-local path (no
leading `/`, no `..`, no shell punctuation) that exists **in the build's own commit** — the bridge
resolves it with `git cat-file blob <frozen sha>:<path>`. Exit status IS the check's result.
For the other five methods `steps` are prose, one sentence per step.

**The sha in argv is a draft.** A plan session does not know the merged sha, so write a
placeholder; the closure session (`/jeunc`) rewrites `steps`, `paths` and `fixtures` against what
actually merged before Bryan accepts. Refining a `proposed` contract is free — it is replaced in
place with no revision minted.

## What a `command` check can actually prove today

The bridge runs the argv itself, at the build's frozen sha, and its exit status is the whole
result. Four measured limits, none of them guessable from the shape:

- **`exitCode: 2` is the runner refusing, never a test verdict.** It means no result exists —
  a missing interpreter, a path that is not in that commit, a tree it could not read. Never
  read a 2 as "the tests failed".
- 🛑 **A `command` check on a `dirKey: "nobuu"` build refuses with exit 2 today, every time** —
  448 of 467 live build records. The bridge's uid cannot even read that tree (`fatal: detected
  dubious ownership`), so the runner fails closed. Cloned-repo dirKeys work end to end. A fix
  that resolves the directory differently is in flight; **until it lands, a contract whose proof
  rests on `command` checks cannot be proved on the dominant dirKey.** An author who does not
  know this will read a refusal as a failing test.
- **The dependencies are NOT pinned at the frozen sha.** The source is the commit's; the
  `node_modules` are the box's, as they stand at run time. A green `command_run` says the named
  tests passed against today's installed packages, not against what the commit declares.
- **Name test files that need no port.** Dependencies live at depth 3 — `app/server/node_modules`
  has `pg` and `jose`, `app/node_modules` is frontend-only — and everything at depth ≤3 is
  linked, so `app/server/*.test.mjs` and `bridge/test/*.test.mjs` both run. But CI runs on the
  same box on fixed ports, so a suite that binds one can collide with a live CI job.

## Picking the environment

`preview` (the build's app is started) or `fixture` (nothing is started). There is no `none`.

- A **`fixture` contract may not hold `http_contract` or `browser_journey`** — those need a
  running app, and a fixture build never starts one. Refused at authoring time, deliberately: a
  bar nobody can clear is not a bar.
- A **`fixture` contract MAY hold a `visual_compare`** — neither it nor `inspection` asks for a
  server. This is legal and is not a mistake.
- A skills-repo or tooling build is a `fixture` contract. A product change a person has to see is
  `preview`.

## The surface word follows from your methods

This ships: `reviewContractSurface` derives the word and `reviewContractSummary` carries it to the
phone. It reads `null` — today's surface, unchanged — for any contract that is not yet **accepted**,
which is most of a build's life.

There is no `surface` field to author — the accepted contract computes it. That is the honest
answer to "how is the mode chosen": **the plan session chooses, by picking methods.**

Surface is **Before / after** if any check's method is `visual_compare`; else **Proved by test** if
`environment === "fixture"`; else **Localhost**. In that order — the visual test comes first, so a
legal `fixture` + `visual_compare` contract shows the screenshots it asked for rather than the
command ledger.

**It is "Proved by test", never "Proved in CI".** The bridge re-runs the test itself at the
build's frozen sha and witnesses it. No GitHub Actions result is consulted and none can be — the
child process gets `env: { PATH }` and no token. Never write copy that claims CI.

**One `visual_compare` check per contract, viewport `390x844`.** Quick Live captures three fixed
routes at a hard-coded 390px dark; a check has no route key, so two visual checks cannot be told
apart. Any other viewport validates and then means nothing.

## `rung` — required evidence weight, 0 to 3

⚠️ **Higher is MORE demanding here.** This inverts the `/live-test` skill's ladder, where Rung 0
(real, fenced effects) is the strongest. Different product, opposite direction.

The bridge only ever COMPARES the number: if the tester reports a `rungAchieved` below the
contract's `rung`, the check earns a caveat. It attaches no meaning to the value, so this is the
authoring convention — anchored to what the bridge can actually vouch for:

| `rung` | Meaning | Typical evidence |
|---|---|---|
| 3 | witnessed — the bridge produced it | `command_run`, `fixture_run` |
| 2 | corroborated — checkable against the preview's own log | `http_exchange` |
| 1 | uncorroborated artifacts | `screenshot` |
| 0 | narration | `note` |

**Set `rung` to the weight the method can actually deliver.** A `visual_compare` at rung 3 can
never be met by any honest tester, so every run of it earns a caveat forever.

## `approver` — and when Bryan has to tap

Absent means `human`. `ai` is a thing a contract SAYS, and two rules constrain it:

- An `inspection` check can never be `ai`. Narration is a method with a name, and naming it costs
  you the delegation.
- A check whose required evidence is ALL uncorroborated (screenshots, notes, diffs) can never be
  `ai` — the bridge may not auto-approve on evidence it cannot check.

So **adding a visual check means Bryan taps.** There is no per-check approve — only a global
approve plus a per-check waiver. Add one when the change genuinely needs eyes, not by default.

## Keep it small

The socket frame caps the whole wrapped request at 64 KiB, and the request wrapper plus JSON
escaping both count — so a contract registered this way has an effective ceiling around half that.
Twenty checks of long prose will not fit, and the failure arrives as an opaque socket refusal.

Aim for **3–6 checks** with tight `acceptance` text. The hard bounds are 1–20 checks, 12 steps per
check, 12 argv arguments per step.

## Never accept early

The contract stays `proposed` through implementation. Bryan accepts at live-test entry, and only
Bryan — no agent may accept a contract, and there is no socket op for one to find.

This is not ceremony. **Supersede does not exist**: an accepted contract is immutable, and the
executed argv is inside its digest. A contract accepted at plan time that names a path the
implementer then moves strands the build with no revision path. Proposed is refinable in place;
accepted is forever.

**But not arbitrarily late either: the accept must land before a tester run is requested.** A run
pins `mode` from the accepted contract when its record is created and never revisits it, so a run
already in flight stays legacy however late the accept arrives.

⚠️ **One exception, and it cuts the other way: a skills-repo build must be accepted BEFORE closeout
rolls it.** A `liveTestSkipped` build goes straight to `complete` — the moment the second pass
returns clean — unless a contract that is both accepted AND `fixture` is already there. An accepted
`preview` one skips too, and there is no later door. nobuu is not `liveTestSkipped`, so pipeline
builds are unaffected.

## What the bridge mints — never send these

`rev`, `status`, `acceptedBy`, `supersedes`, `authoredBy`. A payload carrying any of them is
refused outright (not stripped). `authoredBy` is stamped `plan-session` by the door you came in
through.

## When it refuses

The reply names the field. Fix the contract and send it again — a refusal is a typo report, not a
verdict. If it cannot be fixed, that is a hard `plan/blocked`: park rather than spawning
implementation, because a build without a registered contract falls back to the legacy path where
the tester submits the word `WORKS`.
