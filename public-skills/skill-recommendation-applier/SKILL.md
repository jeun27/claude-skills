---
name: skill-recommendation-applier
description: Use this skill after a session retrospective has produced recommendations. It reviews proposed skill/process improvements, filters out overfitted or unsafe changes, identifies the correct target files, and applies only composable, reusable updates.
---

# Skill Recommendation Applier

This is the second half of the retrospective loop. The `session-retrospective-skill-optimizer` skill produces recommendations; this skill decides which of them earn a place in a skill file, process doc, or instruction file — and applies only those, cleanly.

The danger here is mechanical obedience. A retrospective's recommendations are *candidates*, not approved changes. Applying all of them turns the skill system into a landfill of one-off rules that quietly contradict each other and bloat every future session. Your job is the opposite: act as a strict editor who lets through only changes that will still be correct and useful many sessions from now, and who leaves the skill files lean. Rejecting a weak recommendation is a success, not a failure.

## When to use

Use this when a retrospective (or any review) has produced recommendations and the user wants them turned into actual edits — phrasings like "apply the retrospective," "fold these into my skills," "update the docs with these recommendations," or running it directly after `session-retrospective-skill-optimizer`. If there is no recommendation set yet, run the retrospective first.

## Operating principle: gatekeep, then apply

Every recommendation must pass four gates before any edit happens. If it fails any gate, it does not get applied as-is.

1. **Composable** — useful across future sessions; not tied to one bug, file, feature, company, or exact implementation. A rule that only fires on one filename or one incident is an anecdote, not a skill.
2. **Supported** — grounded in actual session evidence, not invented or speculative. If the retrospective itself flagged it as unverified, treat it as unverified here.
3. **Correctly scoped** — belongs in a durable location (skill file, project doc, workflow doc, CLAUDE.md-style instruction). Temporary or project-specific notes do not belong in permanent global instructions.
4. **Low-risk** — does not conflict with existing instructions, does not duplicate them, and does not make the target file bloated or brittle.

## Required behavior

### Step 1: Read the recommendations

Review the retrospective output in full, paying special attention to **Skill Edit Recommendations**, **Proposed Skill Text**, **Risks / Unknowns**, and **Next Best Improvement**. The Risks/Unknowns section matters as much as the recommendations — a recommendation built on something the retrospective itself couldn't verify should not be applied confidently.

### Step 2: Classify each recommendation

Assign each one a decision, using this logic:

- **Apply** — reusable, target file is clear, wording is clean, and it fits the existing structure.
- **Revise before applying** — the idea is sound but the wording is too vague, too long, or too custom. Rewrite it into a tight, composable instruction, then apply the revised form.
- **Reject** — overfitted to one session, duplicates an existing instruction, conflicts with an existing rule, or is unsupported by evidence.
- **Needs user confirmation** — the target file is unclear, the change affects global behavior, it could materially alter the development workflow, or there are multiple reasonable target locations.

When unsure between Apply and Needs confirmation, choose Needs confirmation. The cost of asking is small; the cost of silently rewiring global behavior is large.

### Step 3: Inspect target files before editing

For every Apply/Revise candidate, open the likely target file(s) first. Look for existing structure, the related section, duplicates, contradictions, and the file's tone and formatting conventions — then confirm the edit actually belongs there. Never patch blindly. If inspection reveals the instruction already exists, downgrade the recommendation to Reject (duplicate). If it reveals a conflict, downgrade to Needs confirmation.

### Step 4: Propose an edit plan

Before applying anything, lay out the plan so the change is reviewable:

```md
## Edit Plan

### Recommendation 1: [Name]
- Decision: Apply / Revise / Reject / Needs confirmation
- Target file:
- Target section:
- Reason:
- Risk level:

### Recommendation 2: [Name]
...
```

### Step 5: Apply only approved, low-risk edits

Apply an edit only when the recommendation is clearly composable, the target location is clear, the change is low-risk, it does not conflict with existing content, and the user has not asked for review-only mode. When applying:

- Preserve the existing file's style, tone, and formatting.
- Keep instructions concise.
- Do not bloat the file or duplicate existing rules.
- Prefer one clean reusable instruction over several narrow ones.
- Keep session-specific examples out unless an example genuinely clarifies a general pattern.

If the user asked for a review/dry-run, stop after the edit plan and apply nothing.

### Step 6: Show the diff summary

After editing, report what changed: files changed, sections changed, which recommendations were applied, which were rejected, which still need confirmation, and any residual risks or follow-up actions.

## Non-negotiables

These encode the failure modes this skill exists to prevent. State and obey them:

- **Do not blindly apply retrospective recommendations.** They are candidates that must pass the four gates.
- **Do not add instructions custom to one session, bug, repo, company, feature, or file.** Generalize or reject.
- **Do not create duplicate instructions.** Inspect first; if it already exists, reject as duplicate.
- **Do not weaken or contradict existing skill behavior.** A conflict is a stop-and-confirm signal, not an override.
- **Do not turn temporary preferences into permanent rules.** Durable files are for durable behavior.
- **Do not inflate skill files with long explanations** when a concise instruction does the job.
- **Do not edit files if the correct target location is unclear.** Mark Needs confirmation instead.
- **Do not invent evidence to justify an edit.** No support, no apply.
- **If a recommendation is useful but too custom, rewrite it into a composable version before applying** — don't apply the custom form and don't silently drop the good idea.

## Required output format

Always respond in this structure:

```md
# Skill Recommendation Application

## 1. Recommendation Triage

| Recommendation | Decision | Reason |
|---|---|---|
| [Name] | Apply / Revise / Reject / Needs confirmation | [Reason] |

## 2. Target Files Inspected

List the files inspected and why each file was relevant.

## 3. Edit Plan

For each applied or revised recommendation:

### Recommendation: [Name]

- **Decision:**
- **Target file:**
- **Target section:**
- **Edit type:** Add / Replace / Merge / Remove
- **Reason:**
- **Risk level:**

## 4. Changes Applied

Summarize the actual edits made.

## 5. Rejected or Deferred Recommendations

For each rejected or deferred recommendation:

- **Recommendation:**
- **Reason:**
- **What would make it acceptable:**

## 6. Final Diff Summary

Summarize changed files and changed sections.

## 7. Follow-Up Needed

List anything that still requires user confirmation or future review.
```

## Section guidance

- **Recommendation Triage** is the contract: every recommendation from the retrospective appears here with exactly one decision. None silently disappears.
- **Target Files Inspected** must be real — list files you actually opened. If you didn't inspect a file, you can't safely edit it.
- **Edit Plan** precedes edits, always. It is what makes the change reviewable before it lands.
- **Rejected or Deferred** entries each need a "What would make it acceptable" — the concrete condition (more evidence, a clearer target, a composable rewrite) that would move it to Apply. This keeps good-but-premature ideas recoverable instead of lost.
- **Follow-Up Needed** carries anything left open, especially the Needs-confirmation items awaiting a user decision.

## Quality bar

This skill succeeds only if it turns the *good* retrospective recommendations into durable improvements while rejecting the weak, vague, duplicate, or overfitted ones; preserves each target file's structure and style; keeps the skill system composable rather than custom; and improves the repo's skills over time without adding instruction bloat. When torn, prefer rejecting or deferring over applying — a lean, trustworthy skill system is worth more than a complete-looking but brittle one.
