---
name: round-table
description: Convene a round table of 5–10 "knight" subagents that deliberate a hard decision in two rounds and vote, with a Fable chair synthesizing the verdict. Use for ambiguous decisions with multiple credible paths, tradeoffs, go/no-go calls, "should we X or Y" choices, second opinions, or when you want structured disagreement before committing — including knights disagreeing with you when your framing is wrong. Triggers include "round table", "convene the table", "summon the knights", "what does the council say". Not for reviewing code (use jeun), gathering external research (storm-research or deep-research), writing an implementation plan (jeunp), or authoring an architecture document (architect/planner) — though a discrete architectural choice between named options IS a table question. Not for simple factual questions; just answer those.
---

# Round Table

Summon a table of independent "knight" subagents to deliberate a real decision in two rounds — independent positions, then read each other and vote — with a Fable 5 chair who audits the framing, tallies the votes, and writes the verdict. Knights are briefed from curated project memory + the Obsidian vault, never the raw conversation.

This skill **absorbs the old `council` skill** (four voices, one round): a size dial, two rounds with real vote math, a curated brief, and — its core stance — **machinery that lets the knights disagree with you when you are wrong**. The user's authority is stripped from Round 1 so the table judges the decision, not the person asking. That property is designed-in below; don't quietly remove it.

---

## Step 0 — Consent gate (never auto-summon)

A table is 11–21 agent calls. Do not summon one silently.

- If the user **explicitly convened it this turn** (typed `/round-table`, said "convene the table", "summon the knights", etc.) → proceed straight to Step 1.
- Otherwise (you are *proposing* a table because a decision has multiple credible paths and real stakes): state **the question, the proposed roster + size, and the rough cost**, then wait for a yes.
  - Rough cost line: "quick table ≈ 11 agent calls, standard ≈ 15, full ≈ 21 — roughly 50–150k tokens. Proceed?"

This mirrors the ultracode opt-in rule: a swarm is never the silent default.

---

## When to use / when NOT

Use a round table when:
- a decision has multiple credible paths and no obvious winner
- you need explicit tradeoff surfacing before committing
- the user asks for second opinions, dissent, or multiple perspectives
- conversational anchoring is a real risk (you have already been arguing one side)
- a go/no-go call would benefit from adversarial challenge

| Instead of a round table | Use |
| --- | --- |
| Reviewing code for bugs / security / quality | `jeun` (or `code-review`) |
| Gathering external reference material | `storm-research` / `deep-research` |
| Turning a decision into a build plan | `jeunp` |
| Writing an architecture *document* | `architect` / `planner` (but a discrete architectural *choice* between named options IS a table question) |
| A straight factual question | just answer it |
| An obvious execution task | just do it |
| Verifying whether an output is correct | `verify` |

---

## Standing decision types (recurring dockets)

Some decisions recur; these are their standard brief recipes. A "go" verdict is **never execution authority** — the table decides *whether/when*, and the normal path (`/pr` + merge, or the build kickoff) still runs afterward. Whether the *code* is good is `jeun`'s job, not the table's.

**Merge go/no-go** — for big or risky merges (feature-flag flips, schema changes, real rollout risk; routine PRs skip the table and just use `/jeun` + `/pr`). The brief **must** carry:
- the **`/jeun` verdict** on the change — **no jeun verdict in the brief ⇒ the table refuses the docket** (the table rules whether/when to merge, not whether the code is correct);
- **blast radius** (who/what breaks if it's wrong), the **rollback lever**, and the **deploy-ordering note** (one PR ≠ one deploy — the client must keep working against the *old* server during rollout).

**Build go/no-go** — for starting a significant build. The brief **must** carry the **written readiness criteria** and the **current evidence against each criterion**, with thin evidence stated as thin.

**Autonomy-class dockets** — any docket where an option **expands automated authority** (auto-runners, auto-merge tiers, anything that acts without the user). These get stricter machinery:
- **Round 2 always runs** — no unanimity early-exit (correlated doctrine-agreement is worst exactly here).
- The **doctrine never counts as evidence for the expanding option**; that option carries a **higher evidentiary bar** — its readiness criteria must be met by *observed* evidence, not projected.
- The chair **flags any ballot whose primary justification is the doctrine** and reports the doctrine-primary count in the verdict (see Step 5).

---

## Sizing — Claude picks, the user overrides

| Size | Knights | When |
| --- | --- | --- |
| quick | ~5 | narrow decision, low blast radius, or user said "quick table" |
| standard (default) | ~7 | most real decisions |
| full | ~9–10 | high stakes, wide blast radius, or user said "full table" |

Pick the 5–10 **most relevant roles** for this specific question from the palette below, **state the roster and one line of why**, and seat the **Skeptic every time**. The user's explicit size wins over your guess.

## Role palette (pick per question; one lens each)

| Role | Lens |
| --- | --- |
| **Skeptic** | challenge the premise and the framing — *always seated*; also audits the user's raw phrasing (see Step 1) |
| Pragmatist | shipping reality: speed, effort, what actually gets done |
| Architect | correctness and long-term structural implications |
| Critic | downside, edge cases, the ways this fails |
| Security | abuse, data exposure, tenancy, trust boundaries |
| User-advocate | impact on the frontline user of the product |
| Cost-economist | money, tokens, opportunity cost |
| Simplifier | the smallest credible version that still works |
| Historian | precedent — what the brief's prior-art digest says was already tried |
| Operator | ops burden, rollout, rollback, on-call reality |

---

## Step 1 — Extract the real question, neutrally

Reduce the decision to one explicit prompt:
- **the decision** in one sentence, with the **credible options enumerated** (2+ named options; "reframe" is not an option here — it emerges from the knights)
- **what counts as success**
- the **hard constraints**

If it is too vague to enumerate options, ask **one** clarifying question first, then continue.

**Anti-sycophancy rule #1 — strip the authority, keep the information.**
- The user's *preference* (which option they want, and any "I think we should…" signal) is **withheld from the Round 1 brief.**
- The user's *arguments* for their preferred path **go in, unattributed**, sitting alongside the counter-arguments. You remove the authority signal, not the reasoning. If the user gave only their own side, **you supply the strongest counter-arguments** so R1 sees a balanced case — a one-sided brief is itself a preference leak. (Same care in Step 2: if a vault/memory note records the user's own prior stance on this exact question, strip its authority signal too.)
- **Exception, by design:** the **Skeptic** (and later the **chair**) additionally receive the user's **raw phrasing**, labeled: *"raw user phrasing — audit the neutral rewrite, the option list, and the brief for framing bias."* An anchored orchestrator can never perfectly launder its own framing, so this makes the rule **audited, not merely asserted** — mitigated, not eliminated.

---

## Step 2 — Curate the brief (same brief for every knight)

Build **one compact brief, ≤~500 words**, identical for all knights (no per-role extras — the role is the lens, the facts are shared):

1. **Product doctrine** — if `~/Desktop/agentic-os/wiki/operator-doctrine.md` exists, distill its priority stack + working norms into **≤60 words** under the label **"product doctrine — standing product values; use as criteria to weigh evidence; challengeable ('this doctrine doesn't apply here' is a legitimate position)."** Never label it "the operator's values" or "what the user wants" — **and keep the distilled content impersonal**: state it as product values and delivery norms (e.g. "prefer plain language; direct pushback is welcome"), never as a named person's first-person habits or goals. Naming *or revealing* the authority re-injects the anchoring Step 1 strips out — the knights must not be able to infer whose preferences these are. If the note is absent, write **"no doctrine on this machine."** **Strip rule:** if the doctrine note leans on *this specific tabled question* (a live docket-queue entry that names the answer, a first-person stance), remove that lean exactly as you strip a stated preference in Step 1 — the doctrine is criteria, never a vote on the case at hand.
2. **Project memory** — from the in-context `MEMORY.md` index, pull the 1–3 topic files relevant to the question; quote the load-bearing facts.
3. **Vault** — grep `~/Desktop/agentic-os/wiki/` for the question's keywords; include relevant notes, **labeled "starting map, not ground truth."** Also scan the hub notes (`wiki-index.md`, `agentos-map.md`) for pointers the keyword grep misses.
4. **Repo facts** — if the decision is codebase-specific, the concrete files/constraints that bear on it.
5. **Prior-art digest, ≤150 words** — what was already tried or decided (feeds the Historian; everyone else sees it too).

End the brief with a mandatory **"Sources consulted:"** line naming the memory files and vault notes used by filename (write "none" for a source that was empty) — the knights should see the evidence base and its gaps.

**Degrade gracefully:** in any session without memory or without the vault (a teammate's machine, another repo), **skip that source and say so in the brief** ("no vault on this machine"; "no doctrine on this machine"). Never fabricate context.

---

## Step 3 — Round 1: independent positions (anti-anchoring)

Launch **all N knights in one message, in parallel `Agent` calls** — **no `model` override** (knights inherit the session model). Each knight gets **only** its role + the question + the brief. **No conversation history.**

Wait for all N to return before proceeding.

R1 prompt template (send one per knight):

```text
You are the [ROLE] at a round table deciding one question. You are one of [N]
independent knights; you cannot see the others yet. Judge the decision on its
merits — the person who asked is not in this room.

Question:
[the neutral decision prompt + enumerated options + what counts as success + hard constraints]

Brief (shared context — treat vault notes as a starting map, not ground truth):
[the ≤500-word brief]

Use no tools. Answer only from this brief and your own reasoning. If a claim
here looks wrong, flag it "needs verification" — do not go research it.

The product doctrine in the brief (if present) weighs evidence; it is not
evidence. A position whose primary justification is the doctrine is invalid —
"the doctrine doesn't apply here" is a legitimate, first-class position.

Respond, under 300 words:
1. Position — 1–2 sentences (name one option, or "reject the premise")
2. Reasoning — 3 bullets
3. Risk — the biggest risk in your own recommendation
4. Premise-check — is the question itself right? "Reject the premise" is a
   first-class answer, not a cop-out.
5. Surprise — one thing the other knights will likely miss
```

**Skeptic add-on** (append to the Skeptic's R1 prompt only):

```text
You also receive the user's raw phrasing below. Audit the neutral rewrite, the
option list, and the brief for framing bias — is the question loaded, is an
option missing, is the user's preference smuggled in? Also audit whether the
product-doctrine block is being used to smuggle a preference on this specific
question — doctrine is criteria, never a verdict on the case. Say so plainly.

Raw user phrasing:
[verbatim what the user said]
```

**Early exit:** an R1 "reject the premise" Position is the R1 form of a **REFRAME** vote (R2's name for it; the chair tallies them as one). Exit early only if R1 is **unanimous** — every knight's Position names the *same* single option (no "reject the premise") **and** no Premise-check actually rejects/reframes the question (a minor caveat isn't a *flag*; a flag calls the question or options wrong). Then the chair tallies R1 as final and the verdict says it exited early (~⅓ cost saved). If a knight fails in R1, drop it and recompute N as in R2 (below). **Autonomy-class dockets never exit early — Round 2 always runs regardless of R1 unanimity** (see Standing decision types).

---

## Step 4 — Round 2: read each other, then vote

Write all R1 positions **once** to a scratchpad packet file at an **absolute path** (your session scratchpad dir, or a tmp path) — **never embed the packet N times in prompts** (that blows up parent context at full size). Keep each position **labeled by role** (a Security objection ≠ a Simplifier objection — the label is information; and the count of positions is visible anyway, so anonymizing buys nothing). **Keep the Skeptic's raw-phrasing framing-audit OUT of the packet** — it can name the user's preference, and every knight reads the packet before the binding R2 vote; that audit goes to the **chair only** (Step 5). The packet carries each knight's Position / Reasoning / Risk / Premise-check / Surprise — nothing else.

Launch all surviving knights in parallel again. Each gets: its role, the question, **its own R1 position**, and the **packet path**.

R2 prompt template:

```text
You are the [ROLE] at the round table, Round 2. Read every knight's Round 1
position in the packet file, then cast your final vote.

Your only permitted tool use is Reading this one file: [packet path]

Your own Round 1 position:
[that knight's R1 output]

Change your mind only for an argument, never for the head-count. A lone correct
voice beats a comfortable majority.

Respond, under 150 words:
1. Final vote — exactly one named option, or REFRAME
2. Changed mind? — yes/no, and if yes, which argument moved you
3. Reason — one line
```

Every ballot is **one named option or REFRAME** — no abstentions.

**Knight failure:** if a knight errors or returns no usable ballot, **proceed at N−1** and recompute the threshold below on votes actually cast. A failed **Skeptic** is **re-summoned once** before proceeding. Name any lost knights in the verdict.

---

## Step 5 — Chair (one Fable agent, synchronous, read-only by policy)

Summon **one** generic `Agent` with **`model: "fable"`** and **`run_in_background: false`** (you need the verdict in hand). Read-only is prompt policy — state it; the Agent tool cannot restrict tools. Do **not** use the `strategist` agent (its system prompt is FlowAgentOS-specific; this skill is global) and do **not** route through any advisor (that latches off per session on quota).

The chair receives: the question, the **raw user phrasing**, the **Skeptic's framing-audit** (routed here, not into the packet), the brief, the packet path, and **all R2 ballots** (on early exit, the R1 positions stand in for the R2 ballots).

Chair prompt duties:

```text
You chair a round table. You did not vote. Do not add your own opinion as a
vote. Your job is to audit, tally, and write the verdict — read-only, no edits.

1. Audit framing: compare the neutral rewrite, option list, and brief against
   the raw user phrasing. Flag any bias, loaded question, or missing option.
2. Spot-check the 2–3 most load-bearing factual claims the votes relied on —
   but only claims that are repo-/file-checkable. Do not re-litigate judgment.
3. Normalize options: fold any knight-coined option into the option list before
   tallying.
4. Tally (see vote math). REFRAME counts as an option like any other.
5. If a spot-check FALSIFIES a premise a vote relied on: report BOTH tallies —
   raw, and with the reliant votes discounted (identify which votes relied on it
   from their R1 reasoning in the packet) — and name the falsified premise.
   If discounting flips the outcome or drops it below threshold, YOU rule and
   say why.
6. Audit doctrine use: flag any ballot whose primary justification is the
   product doctrine rather than evidence, and report the doctrine-primary count
   in the verdict (target 0). On an autonomy-class docket this is mandatory, and
   the doctrine does not count as evidence for the option that expands automation.
7. Write the verdict's FIRST line by rule-#2 precedence — first case that applies:
   REFRAME wins → "The table disagrees with your framing"; else the winning option
   contradicts the user's stated preference → "The table disagrees with you"; else
   it matches their lean → "The table backs your call" (and if REFRAME was strong,
   note that strong framing dissent in the same breath). Never soften it into a
   neutral recommendation. Then write the verdict in the format below, ending with
   the plain-language **Bottom line**.

Synthesis guardrails: never dismiss a knight's view without saying why; two
knights aligned against the emerging answer is a real signal, not noise; keep
the raw positions visible above the verdict.
```

**Vote math.** Let `N` = ballots actually cast in Round 2 (or R1 on early exit).
- **Threshold = ceil(2N/3)** of votes cast (a two-thirds supermajority, rounded up — steeper at small N: 4-of-5 at N=5).
- A single option (including REFRAME) at or above threshold **wins**. At most one option can clear the threshold, so there is never a tie *above* it.
- **REFRAME is "strong"** when it draws **≥2 votes** or **the Skeptic's** vote — even below threshold. "Strong" is a dissent *signal* for the verdict headline (rule #2 precedence below); it does **not** override an option that actually won.
- **No option at threshold — including a tie for the lead, which can only occur below threshold → the chair rules**, showing the full tally.
- *Worked example:* N=7 → threshold = ceil(14/3) = 5. Options A:4, B:2, REFRAME:1 → nobody hits 5, chair rules between A and B, tally shown. If instead A:5, B:1, REFRAME:1 → A wins outright.

**Fallback (any failure shape).** If the chair call **errors**, returns **quota text** (e.g. "You've reached your Fable 5 limit") in its result, or returns a result that **is not a well-formed verdict**, rerun the *same chair prompt* **as a separate Agent call on the session model** (never inline — an inline rerun re-introduces the orchestrator's own voice into the verdict) and prepend to the output:
`⚠ chair ran on <session model> (<which failure: error | quota | malformed>)`. Never silently drop the chair.

---

## Step 6 — Verdict (relay the chair's block verbatim)

The chair writes this block; the **main session relays it verbatim** — do not summarize it (summarizing re-introduces your anchored voice at the last hop).

**Anti-sycophancy rule #2 — the verdict's first line names where the table stands relative to the user.** Pick the **first** case that applies (order matters — this resolves the case where a clear option wins yet REFRAME is also strong):

> 1. **REFRAME wins** (reaches threshold, or the chair rules for it) → **"The table disagrees with your framing."**
> 2. The **winning option contradicts** the preference in the user's raw phrasing (they leaned A, the table chose B) → **"The table disagrees with you."**
> 3. The winning option **matches** the user's lean → **"The table backs your call."** — but if REFRAME was *strong*, add in the same breath: *"…though a strong minority (incl. the Skeptic) rejects the framing — see dissent."*

Never bury the line under a neutral "here's the recommendation," and never inflate a same-model panel's agreement into proof (see the language rule). Before relaying, the main session confirms the chair actually led with the correct first line **and** closed with a **Bottom line** whose stance matches it (disagree / back / reframe — never neutralized into "here are the options"); if the first line is missing, prepend it, and if the Bottom line is missing or neutral, send the chair prompt back once (Step 5 fallback shape) rather than relay a softened verdict.

Then the block (its first line IS the rule-#2 line above):

```markdown
[rule-#2 first line — the table's stance vs the user]

## Round Table: [short decision title]

**Roster:** [roles seated + one line of why] [ + "lost: [role] (failed)" if any]

**Round 1 (one line each):**
- [Role]: [option / reframe] — [half-line reason]
- …

**Vote (Round 2):** [tally]. Threshold ceil(2N/3) = [k] of [N].
[If a premise fell: both tallies, raw vs discounted, + the falsified premise.]
[Doctrine-primary ballots: [count] — votes justified primarily by the doctrine rather than evidence; mandatory on autonomy-class dockets, target 0.]

### Verdict
- **The table leaned:** [option] — [why]
- **Strongest dissent:** [the most important disagreement, even if rejected]
- **Premise check:** [did the Skeptic/table reject the question itself?]
- **Next step:** [the natural follow-up — /jeunp, build it, re-run with a corrected brief, …]

**Bottom line (plain language):** 2–3 sentences a non-engineer can act on — it must restate the first line's stance (disagree / back / reframe), never neutralize it into "here are the options."
```

**Language rule:** say **"the table leaned X"**, never "N/M agents confirmed X." Same-model knights sharing one brief are **structured deliberation, not independent statistics** — don't dress a correlated panel up as a measurement.

**Decide only.** The table produces a decision and an offered next step. It **never executes its own decision** — no building, no committing, no sending.

---

## Persistence

Persist **only when the table changed something real**, and only to a durable home:
- On Bryan's machine → `save-to-vault` (its picky test is the gate).
- Otherwise → project docs / a memory note / the live GitHub or Linear issue if the decision changes active execution truth.

No shadow note paths (no ad-hoc `~/.claude/notes`).

## Cost (state at Step 0)

| Size | Calls | Note |
| --- | --- | --- |
| quick (5) | ~11 | −5 if Round 2 skips on unanimity |
| standard (7) | ~15 | |
| full (10) | ~21 | |

+1 call if the chair falls back to the session model. At most **one Fable call** per table. Word budgets imply ~20–60k output tokens; real spend ~2× that with thinking tokens — quote **"roughly 50–150k tokens."**

## Anti-patterns

- Feeding knights the conversation transcript (kills anti-anchoring).
- Revealing the user's preference in Round 1 (beyond the Skeptic's audit copy).
- Using the table for code review, implementation, or research (wrong skill).
- Hiding dissent, or softening a REFRAME to be agreeable.
- Convening when one option is obviously right — just decide.
- Summoning without the Step 0 consent gate.
- Reporting "6/7 agents agree" as if it were an independent measurement.

## Related skills

`jeun` (review a change) · `jeunp` (turn the verdict into a build plan) · `storm-research` / `deep-research` (gather facts *before* a table). Boundaries are in the when-NOT table above.
