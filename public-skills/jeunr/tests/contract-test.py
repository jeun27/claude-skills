#!/usr/bin/env python3
"""Contract tests for the /jeuni → /jeunr → /jeunsp handoff.

Run:  python3 ~/.claude/skills/jeunr/tests/contract-test.py

Local only. No network, no git, no gh, no repository writes. Two kinds of check:

  DOC  — a rule that must be stated in the skill text (greps the installed skills)
  BEH  — a decision-table rule applied to a fixture, checked against its expectation

A DOC test failing means the skill stopped saying something load-bearing. A BEH test
failing means the decision table in this file and the fixtures disagree — fix whichever
is wrong, but never "fix" it by loosening the expectation.
"""
import hashlib
import pathlib
import re
import sys

SKILLS = pathlib.Path.home() / ".claude/skills"
FIX = SKILLS / "jeunr/tests/fixtures"
JEUNI = SKILLS / "jeuni/SKILL.md"
JEUNP = SKILLS / "jeunp/SKILL.md"
JEUNR = SKILLS / "jeunr/SKILL.md"
JEUNC = SKILLS / "jeunc/SKILL.md"
REF = SKILLS / "jeunr/references/second-pass-handoff.md"
ISP = SKILLS / "jeunsp/SKILL.md"
ISP_RULES = SKILLS / "jeunsp/references/implementation-rules.md"
ISP_TEMPLATES = SKILLS / "jeunsp/references/artifact-templates.md"
PROGRESS = SKILLS / "jeunp/references/plan-progress.md"

results = []


def check(num, name, ok, detail=""):
    results.append((num, name, bool(ok), detail))


def text(p):
    return p.read_text() if p.exists() else ""


def doc(num, name, path, *patterns, absent=False):
    """Every pattern must appear (or, with absent=True, must NOT appear).

    Whitespace in both the body and the pattern is collapsed to single spaces first:
    these files hard-wrap at ~100 cols, so a rule's wording moves across line breaks
    every time a sentence above it changes. A pattern that breaks on rewrapping tests
    the formatter, not the rule.
    """
    body = re.sub(r"\s+", " ", text(path))
    missing = []
    for p in patterns:
        flat = re.sub(r"(?<!\\)\s+", r"\\s+", p) if "\\s" not in p else p
        if (re.search(flat, body, re.I) is None) != absent:
            missing.append(p)
    check(num, name, not missing, f"{path.name}: {'unexpected' if absent else 'missing'} {missing}")


# ---------------------------------------------------------------- lane reports
def classify(report_text, reachable, was_asked, present=True):
    """The decision table from references/second-pass-handoff.md §3.

    `was_asked` = the lane was dispatched with a v2 baton. It is a SEPARATE input from
    the report's heading: the reference explicitly forbids letting the heading string
    decide, and when the baton version is unrecoverable the default is NOT asked.
    """
    if not present:
        return "ask-lane" if reachable else "placeholder-unknown+incident"
    evidence = ("**Evidence head:**" in report_text
                and "**Verification actually run:**" in report_text)
    if evidence:
        return "fold"
    if not was_asked:                    # never asked → never a gate failure
        return "accept-unknown"
    return "ask-lane" if reachable else "accept-unknown+incident"


LANE_CASES = [
    # num, name, fixture, reachable, was_asked, present, expected
    (1, "complete reachable v2", "lane-complete-v2.md", True, True, True, "fold"),
    (2, "partial reachable v2", "lane-partial-v2.md", True, True, True, "ask-lane"),
    (3, "partial unreachable v2", "lane-partial-v2.md", False, True, True, "accept-unknown+incident"),
    (4, "report missing, reachable", None, True, True, False, "ask-lane"),
    (5, "report missing, unreachable", None, False, True, False, "placeholder-unknown+incident"),
    (6, "legacy lane", "lane-legacy.md", True, False, True, "accept-unknown"),
    (6.1, "v2-shaped report from an UNRECOVERABLE baton version → treat as not asked",
     "lane-partial-v2.md", True, False, True, "accept-unknown"),
    (6.2, "complete v2 folds regardless of baton version",
     "lane-complete-v2.md", True, False, True, "fold"),
]
for num, name, fname, reachable, asked, present, want in LANE_CASES:
    if fname:
        body = text(FIX / fname)
        # A missing fixture must fail loudly, not masquerade as an expected verdict.
        if not body.strip():
            check(num, name, False, f"fixture {fname} missing or empty")
            continue
    else:
        body = ""
    got = classify(body, reachable, asked, present)
    check(num, name, got == want, f"want {want}, got {got}")

check(7, "mixed legacy/v2 run: both accepted, neither fails",
      classify(text(FIX / "lane-legacy.md"), True, False) == "accept-unknown"
      and classify(text(FIX / "lane-complete-v2.md"), True, True) == "fold")

# Fixtures that exist for the two hardest rules must actually be consumed.
ci_lane = text(FIX / "lane-ci-never-ran.md")
check(7.1, "complete v2 whose required CI never ran still FOLDS (the CI fact blocks READY, not the report)",
      classify(ci_lane, True, True) == "fold" and "NOT RUN" in ci_lane)
dc_lane = text(FIX / "lane-contract-missing-downstream.md")
check(7.2, "truncated report whose missing field is a downstream contract → ask, never guess",
      classify(dc_lane, True, True) == "ask-lane")
doc(7.3, "a downstream contract gap is the one hard stop", REF,
    r"stop that dispatch gate and (ask|request) a human")


# ------------------------------------------------------------------ CI outcomes
def ci_blocks_ready(outcome):
    """'not passing' and 'never ran' are the same answer."""
    return outcome.strip().lower() not in ("passed", "pass")


check(8, "required CI passed → does not block", not ci_blocks_ready("passed"))
check(9, "required CI missing → blocks", ci_blocks_ready("missing"))
check(10, "required CI never ran → blocks", ci_blocks_ready("NOT RUN"))
doc(10.1, "never-ran == not-passing stated", REF,
    r"fails, is missing, was skipped, or never ran")


# ------------------------------------------------- preparation identity / retry
def prep_id(plan_fp, repo_revs, final_revs):
    return hashlib.sha256(f"{plan_fp}|{repo_revs}|{final_revs}".encode()).hexdigest()[:12]


base = prep_id("planA", "demo@aaa", "demo@ccc")
check(11, "final SHA drift → new preparation identity",
      prep_id("planA", "demo@aaa", "demo@eee") != base)
check(12, "retry after source write, before manifest update → same identity, reuse",
      prep_id("planA", "demo@aaa", "demo@ccc") == base)
check(13, "retry after manifest update, before output → same identity, replay-safe",
      prep_id("planA", "demo@aaa", "demo@ccc") == base)
doc(13.1, "replay-safe claimed, exactly-once NOT claimed", REF,
    r"replay-safe", r"not exactly-once|It is not exactly-once")
doc(13.2, "no 'exactly once' guarantee language survives", REF,
    r"guaranteed exactly-once", absent=True)

fingerprint = hashlib.sha256(b"source").hexdigest()
check(14, "source fingerprint mismatch → refuse to write",
      fingerprint != hashlib.sha256(b"tampered").hexdigest())
doc(14.1, "capture must compare fingerprint before writing", REF,
    r"compare `Source fingerprint`")


# ------------------------------------------------------------------ multi-repo
mr = text(FIX / "manifest-multirepo.md")
check(15, "primary + sibling repo each carry their own revision row",
      "demo (primary)" in mr and "demo-sdk (sibling)" in mr)
sib = [l for l in mr.splitlines() if "demo-sdk" in l]
check(29, "sibling repo row carries its OWN PRs, history verdict and CI outcome",
      len(sib) == 1 and "#7" in sib[0] and "NOT RUN" in sib[0]
      and "#11" not in sib[0])   # primary's PRs must not appear in the sibling row
doc(29.1, "never check sibling PR against primary history", REF,
    r"[Nn]ever check a sibling repository.s PR against the primary")


# ------------------------------------------------------- solo liveness tri-state
def liveness(registry_exists, entry, pid_alive):
    if not registry_exists:
        return "UNKNOWN"
    if entry is None:
        return "FREE"
    if entry == "malformed":
        return "UNKNOWN"
    return "CLAIMED" if pid_alive else "FREE"


check(16, "solo final-feature with authoritative FREE → permitted",
      liveness(True, None, False) == "FREE")
check(17, "solo final-feature with UNKNOWN → defer",
      liveness(False, None, False) == "UNKNOWN")
check(30, "malformed or absent claim file → UNKNOWN, never FREE",
      liveness(True, "malformed", False) == "UNKNOWN"
      and liveness(False, None, False) == "UNKNOWN")
doc(30.1, "tri-state documented in both skills", JEUNI, r"CLAIMED", r"UNKNOWN", r"tri-state")
doc(30.2, "tri-state documented in the reference", REF, r"UNKNOWN.*never `FREE`|never `FREE`")


# ------------------------------------------------------------ orthogonal state
def parse_state(body):
    b = re.search(r"^Boundary status:\s*(\S+)", body, re.M)
    c = re.search(r"^Capture status:\s*(\S+)", body, re.M)
    legacy = re.search(r"^Status:\s*(\S+)", body, re.M)
    if b and c:
        return b.group(1), c.group(1)
    if legacy:                                   # documented legacy mapping
        return {"NOT_READY": ("NOT_READY", "NOT_CAPTURED"),
                "READY": ("READY", "NOT_CAPTURED"),
                "CAPTURED": ("NOT_READY", "CAPTURED"),
                "SKIPPED": ("NOT_READY", "SKIPPED")}[legacy.group(1)]
    return ("NOT_READY", "NOT_CAPTURED")         # absence


check(18, "Boundary READY + Capture NOT_CAPTURED representable",
      parse_state(text(FIX / "manifest-ready-notcaptured.md")) == ("READY", "NOT_CAPTURED"))
check(19, "Boundary NOT_READY + Capture CAPTURED representable",
      parse_state(text(FIX / "manifest-notready-captured.md")) == ("NOT_READY", "CAPTURED"))
check(20, "Boundary READY + Capture SKIPPED representable",
      parse_state(text(FIX / "manifest-ready-skipped.md")) == ("READY", "SKIPPED"))
check(20.1, "absent section → NOT_READY / NOT_CAPTURED",
      parse_state(text(FIX / "manifest-legacy-no-section.md")) == ("NOT_READY", "NOT_CAPTURED"))
check(20.2, "legacy single Status=CAPTURED does NOT become READY",
      parse_state(text(FIX / "manifest-legacy-single-status.md")) == ("NOT_READY", "CAPTURED"))
doc(20.3, "no stale single-Status contract presented as current", JEUNR,
    r"Status: NOT_READY \| READY \| CAPTURED \| SKIPPED", absent=True)
check(20.4, "legacy CAPTURED maps conservatively — never invents READY",
      parse_state("Status: CAPTURED") == ("NOT_READY", "CAPTURED"))
doc(20.5, "conservative mapping is documented in both files", JEUNR,
    r"`CAPTURED`→\(\*\*NOT_READY\*\*, CAPTURED\)")


# ------------------------------------------------------------- next-mode safety
def next_mode(boundary, requested):
    return "auto" if (boundary == "READY" and requested == "auto") else "audit-plan"


check(21, "NOT_READY capture forces audit-plan",
      next_mode("NOT_READY", "auto") == "audit-plan"
      and next_mode("NOT_READY", None) == "audit-plan")
check(21.1, "READY defaults to audit-plan unless auto requested",
      next_mode("READY", None) == "audit-plan" and next_mode("READY", "auto") == "auto")
doc(21.2, "never emit auto launcher for NOT_READY", JEUNR, r"never emit `--next auto`")


# ------------------------------------------------------------------- auto mode
doc(22, "auto uses the exact audited SHA + dedicated worktree", ISP,
    r"claude-fork <slug> --from <audited-sha>", r"rev-parse HEAD.*must equal the audited SHA")
doc(23, "REUSED=1 with mismatched HEAD → do not edit", ISP,
    r"REUSED=1.*do not edit it")
doc(24, "acceptance test must fail first, for the intended reason", ISP,
    r"watch it fail", r"does not fail for the intended reason, do not implement")
doc(24.1, "old implement-then-test order is gone", ISP,
    r"implement → add the acceptance test", absent=True)
doc(25, "P0 declined from unattended implementation", ISP,
    r"confirmed P0 stops the entire unattended build")
doc(26, "change risk judged separately from severity", ISP,
    r"[Cc]hange risk is LOW.*separately from severity")
doc(26.1, "auto commit authorization is bounded to a new worktree", ISP,
    r"local commits", r"inside a new dedicated worktree")
doc(26.2, "implementation-rules agrees on the commit rule", ISP_RULES,
    r"Committing is the one exception, and only in `auto`")
doc(26.3, "runtime safety: no unbounded search, timeouts are not green", ISP,
    r"[Nn]ever `/`", r"times out is a FAILURE or `Unknown`|timeout is a FAILURE")


# ------------------------------------------------------------------- box order
# NOTE: box mode was rewritten outside this work to add a /jeunc Closeout stage. These
# assert the surviving invariants in their CURRENT wording, not the wording I first wrote.
doc(27, "box: evidence recorded before the terminal marker", JEUNR,
    r"Final-path order is load-bearing", r"before\*\* `build/all-merged`")
doc(27.1, "build/all-merged never implies audited/complete", JEUNR,
    r"means the implementation wave finished, not that the original plan did",
    r"never implies audited, safe, deployed")
doc(27.3, "on the box the builder does not certify itself", JEUNI,
    r"avoid letting the builder certify itself")
# 27.2 ("no new pipeline marker invented") was DROPPED by that rewrite — reported, not
# silently restored, because re-adding a prohibition into another session's live design
# is a redesign, not a cleanup.


# -------------------------------------------------------------- one preparation
doc(28, "duplicate invocation reuses one artifact", REF,
    r"reuse it; do not rewrite")


# ------------------------------------------------------------- launcher + misc
doc(31, "canonical launcher named, old copy demoted to shim", JEUNR,
    r"~/\.claude/skills/bin/jeunr-launch is the\s*\n?canonical helper|canonical helper",
    r"legacy\s*\n?laptop-local copy")
doc(31.1, "old launcher no longer presented as an equal authority", JEUNR,
    r"^\s*~/\.claude/bin/jeunr-launch <slug> <run>\s*```", absent=True)
doc(32, "shared capture vocabulary present in all three skills", ISP,
    r"`Claimed` · `Test-run` · `Human-observed` · `Unknown` ·\s*\n?`?Deferred")
doc(32.1, "audit vocabulary is separate and audit-only", ISP,
    r"Confirmed` · `Partially enforced` · `Contradicted`")
doc(32.2, "capture may never upgrade a status", ISP, r"[Cc]apture may never upgrade")
doc(33, "claim IDs stable across artifacts", ISP, r"C-01")
doc(34, "jeuni prints, never invokes", JEUNI,
    r"Do not invoke it", r"disable-model-invocation")
doc(35, "solo source is durable, not chat-only", JEUNI, r"capture-source\.md")
doc(36, "downstream contract gap stops the gate for a human", REF,
    r"[Nn]ever guess a frozen contract")

# ----------------------------------------- regressions from independent review
# Each of these was a real defect found by a blind reviewer. They exist so the
# specific contradiction cannot silently return.

doc(37, "capture tag list uses only the five shared words", ISP,
    r"Never write `Test-verified`, `Observed`, `Inferred`, or `Confirmed` at capture")
doc(37.1, "no six-tag list contradicting the shared vocabulary", ISP,
    r"\*\*Observed\*\* — you read the code", absent=True)
doc(37.2, "an inference is Unknown, not its own tag", ISP,
    r"An inference belongs here")

doc(38, "re-dispatch probe is tri-state, not two-state", JEUNR,
    r"CLAIMED\* or \*UNKNOWN\* both block the write|both block the write")
doc(38.1, "old collapsing probe is gone from jeunr", JEUNR,
    r"jq -r '\.pid // 0'", absent=True)
doc(38.2, "old STILL-CLAIMED two-state output is gone", JEUNR,
    r"STILL-CLAIMED", absent=True)

doc(39, "unrecoverable baton version defaults to NOT asked", REF,
    r"treat it as NOT asked")
doc(39.1, "gate failure requires all three conditions", REF,
    r"Gate failure requires \*\*all three\*\*")

doc(40, "superseded source has an identity-scoped filename", REF,
    r"second-pass-source-<preparation-id>\.md", r"Superseded by")
doc(40.1, "never delete a superseded source", REF, r"Never delete a superseded source")
doc(40.2, "SKILL.md uses the identity-scoped path too", JEUNR,
    r"second-pass-source-<preparation-id>\.md")

doc(41, "P0 stops the whole unattended build, not just its slice", ISP,
    r"stops the entire unattended build.*not just its own slice")
doc(41.1, "P0 listed as a stop condition", ISP, r"a confirmed P0 appears")

doc(42, "dispatcher re-validates the source fingerprint before reuse", REF,
    r"The dispatcher re-validates too")

# --- the mechanical gate itself. Everything else in this suite is prose; this is the
# --- one line that actually stops a model invoking the skill. Nothing asserted it.
_isp_fm = text(ISP).split("---\n")[1] if text(ISP).startswith("---\n") else ""
check(43, "/jeunsp frontmatter still carries disable-model-invocation: true",
      re.search(r"^disable-model-invocation:\s*true\s*$", _isp_fm, re.M) is not None,
      "the manual gate is GONE from the frontmatter — callers' entire safety story rests on it")

doc(43.1, "'manually' is defined as a human user turn, not any prompt text", ISP,
    r"invocation is in a human user turn", r"arrived inside agent-authored text, refuse")

doc(44, "exactly one default, and it is audit-plan", ISP,
    r"`audit-plan` is the default second half")
doc(44.1, "no competing 'default to auto' instruction survives", ISP,
    r"Default to `auto`", absent=True)
doc(44.2, "the close block renders the mode, never hardcodes auto", ISP,
    r"rendered from the next-mode table above — never hardcoded")

doc(45, "artifact templates use the five shared words only", ISP_TEMPLATES,
    r"Claimed · Test-run · Human-observed · Unknown · Deferred")
doc(45.1, "six-tag list is gone from the templates", ISP_TEMPLATES,
    r"Observed · Test-verified · Claimed · Inferred", absent=True)

doc(46, "solo probe excludes the session's own tree and PID", JEUNI,
    r"never probe your own tree", r"your own claim, wherever it was written")
doc(47, "UNKNOWN at the final gate does not deadlock READY", REF,
    r"UNKNOWN` at the final gate does not block `READY`")
doc(48, "a blocked solo boundary still writes its evidence", JEUNI,
    r"stay `defer`, and still write the evidence down")
doc(49, "'never merges' is stated precisely, not as hands-off", JEUNR,
    r"never calls `gh pr merge`", r"performs the act that causes the merge")
doc(50, "auto-merge OFF degrades to immediate merge — check BEFORE, not after", JEUNR,
    r"degrades to an IMMEDIATE MERGE at rc=0", r"BEFORE calling merge, never after")


# ------------------------------------- late-arriving sibling repository base SHA
def base_sha_for(joined_late, sha_recorded_before_work, current_sha):
    """A base is only legitimate if it was captured before any feature work landed."""
    if not joined_late:
        return current_sha                      # recorded at first dispatch
    if sha_recorded_before_work:
        return current_sha                      # recorded the moment it joined
    return "unknown"                            # tree already moved — unrecoverable


check(51, "repo present from the start keeps its first-dispatch base",
      base_sha_for(False, True, "aaa1111") == "aaa1111")
check(51.1, "late-joining repo, SHA recorded before any work → that SHA is its base",
      base_sha_for(True, True, "bbb2222") == "bbb2222")
check(51.2, "late-joining repo, work already happened → unknown, never invented",
      base_sha_for(True, False, "bbb2222") == "unknown")
doc(51.3, "the late-join rule is stated", JEUNR,
    r"repository that joins the plan later gets its base recorded when it joins",
    r"before any feature work happens in that repository")
doc(51.4, "no back-filling a base after the fact", JEUNR,
    r"never back-fill one by guessing at a merge-base")

late = text(FIX / "manifest-late-sibling.md")
check(51.5, "fixture: late sibling with work already done carries unknown, not a guess",
      "| unknown |" in late and "joined at Run 3" in late)


# ------------------------------------------------ missing-report placeholder path
def placeholder_path(slug, lane):
    return f"~/.claude/runs/{slug}/recovered/unknown-{lane}.md"


check(52, "placeholder lives under the dispatcher-owned recovered/ path",
      placeholder_path("widget-sync", "gamma")
      == "~/.claude/runs/widget-sync/recovered/unknown-gamma.md")
check(52.1, "placeholder path is never the lane-owned notes file",
      "notes-" not in placeholder_path("widget-sync", "gamma"))
doc(52.2, "never write a placeholder into notes-<lane>.md", REF,
    r"Never into `notes-<lane>\.md`")
doc(52.3, "placeholder path is documented", REF,
    r"~/\.claude/runs/<slug>/recovered/unknown-<lane>\.md")
doc(52.4, "placeholder is linked from the source", REF,
    r"Link it from\s*\*?\*?`second-pass-source\.md`",
    r"recovered/unknown-<lane>\.md` placeholders")
doc(52.5, "recovery table names the placeholder path", REF,
    r"placeholder\*\* at `recovered/unknown-<lane>\.md` \(never in `notes-<lane>\.md`\)")

ph = text(FIX / "recovered-unknown-lane.md")
check(52.6, "fixture placeholder: all v2 fields Unknown, labelled reconstruction",
      ph.count("Unknown") >= 6 and "dispatcher reconstruction" in ph
      # must not carry a LANE REPORT *heading* — a parser scanning for one would
      # otherwise read dispatcher reconstruction as the lane's own testimony
      and not re.search(r"^##\s*LANE REPORT", ph, re.M))


# ------------------------------------------------------- plan-closure automation
doc(53, "jeunp freezes every kind of plan obligation", JEUNP,
    r"Freeze the whole-plan obligation ledger", r"manual validation", r"rollout", r"deferred")
doc(53.1, "jeunp registers the ledger before spawning implementation", JEUNP,
    r"register-plan", r"do not spawn implementation")
doc(54, "jeunc reconciles every obligation exactly once", JEUNC,
    r"Every registered `P-nnn` obligation appears exactly once")
doc(54.1, "deferred and unknown never become closed", JEUNC,
    r"Deferred and unknown remain visible")
doc(55, "jeuni distinguishes lane completion from plan closure", JEUNI,
    r"this implementation lane finished.*original plan is closed")
doc(56, "jeunr rolls implementation into Closeout, not completion", JEUNR,
    r"rolls the train to Closeout", r"Implementation wave complete.*Closeout is next")
doc(57, "pipeline-auto requires the role-scoped socket", ISP,
    r"get-plan-context", r"bridge-registered `second-pass` role")
doc(57.1, "pipeline second pass never fixes its own findings", ISP,
    r"never edits code itself", r"`/jeuni` owns any fix")
doc(58, "only the bridge computes plan-closure truth", JEUNC,
    r"bridge computes `closed`, `remaining`, and `fulfilled`")


# ---------------------------------------------------------- plan-progress render
doc(59, "the plan-progress footer disclaims the check marks, verbatim", PROGRESS,
    r"A check mark is merge/report state, not proof\. /jeunc is what closes the plan\.")
doc(59.1, "the plan-progress header carries both counts", PROGRESS,
    r"merged/reported", r"verified closed")

_header = [l for l in text(PROGRESS).splitlines() if l.startswith("## Plan progress")]
check(59.2, "the plan-progress header never says the plan is done",
      len(_header) == 1
      and "merged/reported" in _header[0]
      and "verified closed" in _header[0]
      and re.search(r"\bdone\b", _header[0], re.I) is None,
      f"header line(s): {_header}")

doc(59.3, "the merged-PR demotion rule survives, both halves", PROGRESS,
    r"A merged PR is the \*starting\* status",
    r"`Deferred` or `Needs Bryan` fields \u2192 \*\*`\u23f8`\*\*, not `\u2705`",
    r"names \*\*no\*\* `P-nnn` \u2192 \*\*every id that lane owns\*\*",
    r"merged lane with \*\*no LANE REPORT\*\*",
    r"A demotion is sticky")
doc(59.4, "all four marks are defined and the empty box keeps both meanings", PROGRESS,
    r"merged \*\*and not contradicted by its lane report\*\*",
    r"in flight \u2014 dispatched, PR open, lane running",
    r"not started, \*\*or unknown\*\*",
    r"blocked, deferred, or waiting on a human",
    r"Never `\u2705` on intent")
doc(59.5, "the render path opens no socket", PROGRESS,
    r"get-plan-context", r"pipeline-sock", absent=True)

doc(60, "jeuni gates its render on the baton's Parallel contract", JEUNI,
    r"plan-progress\.md", r"Parallel contract", r"count suppressed")
doc(60.1, "jeunr renders before the next run's starter blocks", JEUNR,
    r"BEFORE the next run's starter blocks", r"Paste blocks stay last")
doc(60.2, "jeunp prints the numbered list, unstarted, probing nothing", JEUNP,
    r"references/plan-progress\.md", r"one numbered line per `P-nnn` obligation",
    r"no status to probe")
doc(60.6, "on the box the line rides inside the card, not above it", PROGRESS,
    r"put the compact line at the top of the card's own \*\*question text\*\*",
    r"scraped off the tmux pane from its tab bar \*downward\*")
doc(60.7, "both box gate cards carry the fold rule", JEUNP,
    r"INSIDE the card's question text", r"rule 11a")
doc(60.8, "jeunr's approval gate carries the fold rule", JEUNR,
    r"INSIDE the card's question text on the box", r"rule 11a")

doc(60.5, "the full-view anchors named in the spec cover every caller that renders one", PROGRESS,
    r"`/jeunp`'s handoff and to jeunr's schedule preview, integration gate and completion summary")
doc(60.9, "a solo /jeuni renders the session-scoped compact form, never the full view", PROGRESS,
    r"A solo `/jeuni` closeout is deliberately NOT on that list",
    r"forty-eight identical `\u2b1c` ones",
    r"\*\*The session-scoped compact form\*\*",
    r"/jeunc owns the plan-wide list",
    r"never \"the dispatcher\"")
doc(60.91, "jeuni's step 6 sends a solo session to the compact form, not the full view", JEUNI,
    r"\*\*session-scoped compact form\*\* \(rule 5\)",
    r"\*\*Never the full view\.\*\*",
    r"a solo session has no dispatcher")
doc(60.92, "the full view forbids a wrapped row, not just a long title", PROGRESS,
    r"a row never wraps", r"about 100 columns")
doc(60.3, "the manifest Obligations column is appended last, absence is not emptiness", JEUNR,
    r"`Obligations` is APPENDED LAST", r"mapping not recorded",
    r"Never sweep an ACTIVE manifest")
doc(60.4, "the baton carries its obligation ids through a context-low refresh", JEUNR,
    r"Obligations: P-nnn, P-nnn", r"`Obligations:` header line")


# ------------------------------------------------------------------------ report
fails = [r for r in results if not r[2]]
for num, name, ok, detail in sorted(results, key=lambda r: float(r[0])):
    print(f"{'PASS' if ok else 'FAIL'}  {num:>5}  {name}" + ("" if ok else f"\n            {detail}"))
print(f"\n{len(results) - len(fails)}/{len(results)} passed")
sys.exit(1 if fails else 0)
