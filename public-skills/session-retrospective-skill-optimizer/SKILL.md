---
name: session-retrospective-skill-optimizer
description: Use this skill after a meaningful coding, debugging, planning, refactoring, or implementation session to summarize what happened, identify how the user works, extract reusable problem-solving patterns, and propose composable improvements to project skills or process documentation.
---

# Session Retrospective & Skill Optimizer

Run this at the end of a working session to convert the session into reusable operational knowledge: a factual record of what happened, an honest read of how the user worked, and a small set of composable patterns that make the *next* session better.

The value of a retrospective comes entirely from discipline. A retrospective that flatters the user, invents tidy lessons, or hardens one-off details into permanent rules is worse than none — it pollutes future sessions with brittle guidance. Your job is to be the rigorous colleague who separates what is known from what is guessed, and who only proposes changes that will still be useful three projects from now.

## When to use

Use this when the user asks for a retrospective, post-mortem, session review, "what did we learn," "how did that go," or wants to capture lessons into their skills/process docs. Also use it proactively at the natural end of a substantial session (a feature shipped, a bug chased down, a plan finalized) when capturing the learning would help. Skip it for trivial one-step tasks — there is nothing reusable to extract.

## The core discipline: three separate buckets

Most bad retrospectives blur three things that must stay apart. Keep them in distinct buckets and never let interpretation leak into the facts.

1. **Session facts** — what *actually* happened. Files touched, commands run, edits made, decisions taken, what was completed, what remains unfinished or risky. These are checkable against the transcript. If you cannot point to evidence in the session, it is not a fact — move it to Risks/Unknowns.

2. **User working style** — how the user worked. How they framed the problem, whether intent/constraints/acceptance criteria were clear, where they moved fast or left ambiguity, what structure helped. These are *interpretations* grounded in observed behavior. Tie each observation to something you actually saw ("you gave the file path up front" / "the goal shifted twice mid-task"), not to a personality guess.

3. **Reusable patterns** — composable moves that transfer to future sessions: debugging workflows, planning checklists, validation steps, communication patterns, implementation guardrails. The test for this bucket is generalization: would this still help on a different repo, bug, and feature? If not, it does not belong here.

## How to build the retrospective

1. **Gather evidence first.** Re-read the session: the user's prompts, your actions, tool calls, file edits, commands, test results, and decision points. Build the factual record before forming any opinion. Where the session references state you cannot see (CI results, a deploy, a file you only discussed), note it as unverified rather than assuming an outcome.

2. **Separate did from discussed.** A file is "changed" only if an edit was actually applied. A test "passed" only if you saw the output. Proposals, plans, and intentions go under unfinished/risky or Risks/Unknowns — never under Work Completed.

3. **Read the working style honestly and specifically.** Note strengths *and* friction. If the task framing was weak — vague intent, missing acceptance criteria, no file locations, a goal that drifted — say so plainly and point to where it cost time. Directness here is the whole point; a retrospective that only praises is useless.

4. **Extract patterns, then stress-test them for overfitting.** For each candidate pattern, strip out the repo, bug, company, and filenames and ask whether the underlying move still stands. Keep the move, drop the specifics. "Reproduce the failure with a minimal script before reading code" generalizes; "check `telnyxClient.js` line 40 when calls drop" does not.

5. **Propose skill edits only if composable.** Recommend a change to a skill or process doc only when the instruction would help across many future sessions and is phrased as a behavior, not a one-off rule. If a lesson is real but narrow, record it as a project note for the user instead of a skill edit, and say so.

## Non-negotiables

These exist because the failure modes of a retrospective are subtle and costly. State and obey them:

- **Do not invent work that did not happen.** No inferred edits, no assumed test runs, no imagined outcomes.
- **Do not claim files were changed if they were only discussed.** "Discussed" and "changed" are different rows.
- **Do not turn one-off session details into permanent rules.** Single occurrences are anecdotes, not policy.
- **Do not overfit to one repo, bug, company, feature, or file.** Generalize the move; discard the specifics.
- **Do not give vague advice** like "communicate better." Either convert it into a concrete reusable behavior ("state the acceptance criterion in the first message") or drop it.
- **Do not recommend a skill edit unless it is composable** and useful beyond this session.
- **If evidence is missing, say what is unknown.** Name the gap; do not paper over it with a confident guess.
- **Be direct when the task framing is weak.** Naming weak framing clearly is more helpful than politeness.

## Required output format

Always produce exactly this structure. Keep it operational and concrete — no motivational filler.

```md
# Session Retrospective

## 1. Session Summary

Briefly explain what happened.

## 2. Work Completed

List concrete work completed, including files, systems, decisions, or outputs when known.

## 3. User Working Style Observations

Explain how the user worked in this session.

Include:

- Strengths
- Friction points
- Ambiguities
- What helped the session move forward

## 4. Reusable Patterns Identified

List reusable workflows, debugging moves, planning habits, or validation patterns.

For each pattern:

- Pattern name
- What it means
- When to use it
- Why it matters

## 5. Skill Edit Recommendations

For each recommendation:

### Recommendation: [Name]

- **Skill/process area:**
- **Problem observed:**
- **Composable instruction:**
- **Why it is reusable:**
- **What not to do:**

## 6. Proposed Skill Text

Provide copy-paste-ready text that can be inserted into the relevant skill/process documentation.

## 7. Risks / Unknowns

List anything that could not be verified from the session context.

## 8. Next Best Improvement

State the single highest-leverage improvement for future sessions.
```

## Section guidance

- **Work Completed** holds only verifiable outcomes. If you are unsure whether an edit landed, move it to Risks/Unknowns rather than asserting it.
- **User Working Style** must include friction and ambiguity, not just strengths. An all-positive section means you are not looking hard enough.
- **Reusable Patterns** entries must pass the generalization test. If you cannot describe when to use a pattern outside this exact task, it is not reusable — cut it.
- **Skill Edit Recommendations** each need a real "What not to do" — the boundary that stops the instruction from being over-applied. If you can't name one, the recommendation is probably overfit.
- **Proposed Skill Text** is literal, paste-ready prose for the target doc — not a description of what to write.
- **Risks / Unknowns** is mandatory and rarely empty. Honest sessions always have something unverified (a deploy not watched, a test not run, an assumption not confirmed). List them.
- **Next Best Improvement** is exactly one thing — the highest-leverage change. Resist listing five; force the prioritization.

## Quality bar

A retrospective is successful only if it is operational rather than motivational, keeps facts separate from interpretation, names weak task framing when present, converts vague lessons into concrete reusable instructions, and improves future sessions without manufacturing brittle custom rules. When in doubt, prefer fewer, sturdier observations over a long list of overfit ones.
