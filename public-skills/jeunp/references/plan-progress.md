# Rendering plan progress

One numbered list of a plan's obligations, printed before any starter block, so nobody has to
assume what is finished. `/jeunp`, `/jeuni` and `/jeunr` all render from this one spec — three
copies would drift, and the whole point is that the three agree.

The source is the `P-nnn` obligation ledger `/jeunp` already froze at `<plan path>.ledger.json`.
This is **rendering only**: no new state file, no ledger write, no schema change. The ledger is
read-only here, so an upstream field like `stage` can appear or move without touching any of this.

## The header — it never says the plan is finished

```
## Plan progress — <slug>   ·   4 of 9 merged/reported · 0 verified closed
```

`merged/reported` and `verified closed` are two different counts and the header always shows both.
The count is the first thing read, so the caveat rides on the count, not only in a footer. It is
also a model-computed number sitting next to a phone UI whose counts are bridge-computed by
contract; the wording must not let the two look like the same claim.

## The full view

One line per obligation. Only at the anchors where Bryan actually decides something.

```
 1. ✅ P-001  Extract API_ROUTES into createApiRoutes          merged · PR #123
 2. ✅ P-002  Add the routes fixture                           reported · lane 1
 3. 🔄 P-003  Wire server.mjs to the factory                   lane descriptor · PR #125 open
 4. ⬜ P-004  routes.test.mjs covers the manifest              Run 2 · not dispatched yet
 5. ⏸ P-005  Flip the flag on in prod                         ops · Bryan · Closeout

Legend: ✅ done · 🔄 in flight · ⬜ not started, or nothing established it · ⏸ waiting on a human
A check mark is merge/report state, not proof. /jeunc is what closes the plan.
```

The last two lines are the legend and the footer. The footer sentence is fixed wording — it is what
stops a screenful of check marks from reading as a finished plan, and `jeunr/tests/contract-test.py`
asserts it verbatim.

## The compact view

Everywhere else:

```
12/17 merged/reported · 0 verified closed · open: P-013, P-014, P-017
```

Both counts, always — the compact line is the one most often read alone.

---

## Rules

**1. Full view where Bryan DECIDES and the render has something to say; compact everywhere
else.** The full view belongs to `/jeunp`'s handoff and to jeunr's schedule preview, integration
gate and completion summary. Each of those is printed once, at a point where he chooses what
happens next. Everywhere else — a partial wave, a stalled-lane re-dispatch, a repeat inside one
wave — the compact line. Real ledgers reach 50 obligations with 200-character titles; a 55-line
block printed four times in a wave and relayed to a phone is noise, and noise gets skipped. A
jeunr lane prints neither view (rule 12).

**A solo `/jeuni` closeout is deliberately NOT on that list, and the reason is rule 5.** A solo
session may mark only what it finished itself, so on a 50-obligation ledger it renders two
informative rows and forty-eight identical `⬜` ones — a wall whose own rules guarantee it is 96%
padding. Measured 2026-08-21 on the kuroshio plan: the block ran 53 lines, pushed the paste block
Bryan actually acts on entirely off the screen, and the terminal drew a "jump to bottom"
affordance over the legend. A render that buries the one line it exists to introduce has inverted
its own purpose. Solo `/jeuni` uses the session-scoped compact form in rule 5.

The distinction is whether the caller can SAY anything: `/jeunp` is introducing the plan, so its
all-`⬜` list is a table of contents rather than a status report, and jeunr's dispatcher holds real
per-obligation status from its `gh` read and its lane reports. A solo `/jeuni` holds neither.

**2. Full view means all of them, and every one of them is ONE line.** No truncation of the list,
no "…and 4 more". Ellipsis a long title at about 60 characters — ellipsis the title, never drop
the line. **The right-hand status column is ellipsised on the same rule, and a row never wraps:**
mark, id, title and note together stay inside about 100 columns. A wrapped row spills its note
under the next line's number and breaks the column alignment the whole list is scanned by — one
row did exactly that in the 2026-08-21 render, and it is the row a reader's eye stops on.

**3. The four marks.**

| mark | means |
|---|---|
| `✅` | merged **and not contradicted by its lane report**, or an evidence-backed session report |
| `🔄` | in flight — dispatched, PR open, lane running |
| `⬜` | not started, **or unknown** |
| `⏸` | blocked, deferred, or waiting on a human |

Never `✅` on intent. `/jeunc`'s `superseded` and `not-applicable` are *closing* statuses, so they
render `✅` with the reason word in the right-hand column.

`⬜` deliberately carries two meanings and the legend states both. "Unknown" is *missing evidence*,
not "not started" — collapsing them silently would be the same optimism this render exists to
remove.

**4. The merged-PR demotion rule.** A merged PR is the *starting* status, not the final one. The
integration gate already reads every LANE REPORT before it renders, so:

- any id named in a merged lane's `Deferred` or `Needs Bryan` fields → **`⏸`**, not `✅`
- a `Deferred` or `Needs Bryan` field that says something other than "none"/"nothing" but names
  **no** `P-nnn` → **every id that lane owns** → `⏸`, until the gate asks the lane which. An
  unattributed deferral is not evidence of completion, and the failure has to land on `⏸`, never
  on `✅` — the LANE REPORT template asks for ids in those fields precisely so this branch stays
  rare rather than normal.
- a merged lane with **no LANE REPORT** → all of its ids → **`⬜`**

**A demotion is sticky.** The gate that demotes an id records it in the manifest's
`Needs Bryan` section, which jeunr already carries across runs and reprints every gate until it
clears. A later render reads that section and never promotes an id above what an earlier gate
recorded — otherwise a deferral quietly becomes a `✅` one run later, when the `gh` read no longer
covers the run it was deferred in.

Without this, a lane that merges green while explicitly deferring half its scope renders
"5 of 5 done" — the exact failure this render exists to prevent, manufactured by the render.

**5. Status sources — a render never invents one.**

| caller | source |
|---|---|
| `/jeunp` | nothing yet exists: every obligation is `⬜`. No probe of any kind. |
| solo `/jeuni` | only what THIS session finished with evidence is `✅` — and because that is all it may say, it prints the **session-scoped compact form** below, never the full view (rule 1). |
| `/jeunr` dispatcher | Flow B step 2's `gh` read, then rule 4's demotion. That read covers the **current run only**; earlier runs come from the manifest. |
| `/jeunr` lane | its own baton ids, three lines, rule 12. |

A solo `/jeuni` **suppresses the count entirely** and titles its block
`this session's view — carried-forward items are unknown, not undone`. A solo session has no
obligation→branch mapping, so any count it computes lies by omission from session 2 onward.

**The session-scoped compact form**, and nothing more — four lines, whatever the ledger's size:

```
this session's view — carried-forward items are unknown, not undone
P-038 ✅ merged (PR #664)  ·  P-031 🔄 standing, honoured on this PR
the other 48 are unknown to this session, not undone — /jeunc owns the plan-wide list
A check mark is merge/report state, not proof. /jeunc is what closes the plan.
```

Line 2 names **only** the obligations this session touched, each with its evidence. Line 3 states
the remainder as a number and says who owns it — **`/jeunc`, never "the dispatcher"**: a solo
session has no dispatcher, and rule 12's wording must not be copied across. The footer is the same
fixed sentence every other view carries.

An obligation this session deferred or handed to Bryan is `⏸` and belongs on line 2 with the rest —
a deferral is something this session established, and it is exactly what a later reconciliation
must not inherit as silence.

**6. Placement is a rule, not a list of anchors.** *Every message that prints one or more starter
blocks renders first.* Stated as a rule it also covers the partial wave, the stalled-lane
re-dispatch and the post-approval dispatch, which an enumerated anchor list missed. Paste blocks
stay last in the message.

**7. A re-ask never carries the render.** jeunr's standing rule is that "where are my blocks?"
returns the blocks bare, with no status recap. That rule wins over rule 6, explicitly.

**8. Vocabulary.** Obligations are always zero-padded `P-nnn`, never abbreviated. Phases are always
`Phase N` or `lane <slug>`, never `P3`. Those two namespaces already collide here.

**9. A failed ledger lookup is never reported as "no ledger".** Derive the ledger path from the
plan path the handoff or baton names — it is that path with `.ledger.json` appended. Only after
looking there and finding nothing, print the phases-only fallback plus the line
`no ledger — phases only; non-code obligations are not tracked`.

**10. A fingerprint mismatch renders anyway, with one warning line.** jeunp's BLOCKED path writes
into the plan file after the ledger froze its hash, so a mismatch is normal, not corruption.

**11a. On the box, a card carries the line INSIDE it.** When the message that would render is an
`AskUserQuestion` card rather than printed text — jeunp's BLOCKED gate, jeunr's approval gate —
put the compact line at the top of the card's own **question text**. Printing it above the card
does not reach Bryan, for two independent reasons measured in the bridge itself:

- the card the phone receives is scraped off the tmux pane from its tab bar *downward*
  (`bridge/lib/card.mjs`, `readQuestion`), so nothing printed above the card is in the payload; and
- prose written in the same assistant turn as the card is not in the transcript while the card
  waits — Claude Code flushes the whole turn only on submit (measured: the transcript held at
  67,370 bytes for the entire wait, then jumped to 77,079 the instant it was answered —
  `bridge/lib/card.mjs`, `bridge/DEVIATIONS.md`). It reaches the feed *after* he has already
  answered, which is after the moment it existed to inform.

Keep it to the compact line. A card's question is read on a phone, and the full view does not
belong in one.

**11. Box mode adds nothing else.** Printed output only: no new phase marker, and no socket
call anywhere in this render path. The same block prints on and off the box. A `/jeunp` session's
bridge role is `plan`, and the ops that would report plan status are not open to it — a refusal
reads as a hard `plan/blocked` and would park the build for a status line.

**12. A `/jeunr` lane renders three lane-scoped lines, never the plan-wide list.** A lane cannot
know a sibling's status without polling `gh`, which jeunr forbids — but its baton names its own
ids and its LANE REPORT carries their status:

```
this lane owned P-003, P-004
P-003 done · P-004 deferred
the dispatcher owns the plan-wide list — this is not the plan's status
```

and nothing more. Without it, a lane tab says "PR merged, done" and says nothing about the plan —
the likeliest single moment to wrongly conclude the plan is finished.
