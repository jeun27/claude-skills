# Refactor (architect-led) spawn template

**When to use**: A cross-cutting refactor needs careful planning and controlled execution across multiple files or modules.
**Team size**: 1 architect teammate
**Opus teammates**: 1/3 (within cap)

---

## Spawn prompt (paste into the lead, fill placeholders)

```
Read <plan-path> first. Then spawn 1 architect teammate.

Standing policy: see .claude/skills/agent-teams/SKILL.md §"Standing team policy".
Plan approval: required before any code change. The architect submits a plan;
the lead approves or rejects with specific feedback before implementation starts.

Approval criteria — only approve plans that:
- Include test coverage for every changed surface (npm run test must stay green).
- Do not change any public API contract without an explicit migration note
  describing how callers are updated.
- Do not touch server/src/modules/invites/invites.service.ts::claim() without
  explicitly calling out the FLOW-tag invariant and confirming it is preserved.

Role + model:
- architect [Opus 4.7]: owns <module-or-directory>. Invokes
  superpowers:writing-plans before submitting any plan. May use
  superpowers:subagent-driven-development to spawn implementer subagents for
  mechanical execution, but does NOT spawn teammates of its own.

Verification: npm run lint && npm run typecheck && npm test must pass clean
before the architect marks any task done. Invoke
superpowers:verification-before-completion to confirm.
```

## Definition of Done — checklist each teammate must satisfy

- [ ] Code passes `npm run lint && npm run typecheck && npm test -- --run` (the TaskCompleted hook enforces this).
- [ ] Every changed file you own is committed with prefix `[<role>] <task summary>`.
- [ ] No file outside your ownership boundary was modified.
- [ ] Your verification output is pasted into your final task message before marking complete.
- [ ] If you spawned subagents, you summarized their work in your task message — do not point the lead at raw subagent transcripts.
- [ ] Required Tier 1 + Tier 2 skills (per the plan) were invoked at the moments they applied — call this out explicitly in your final task message.

### architect role (extra)

- [ ] Written plan produced via `superpowers:writing-plans` before any implementation begins — approved by lead before work starts.
- [ ] Plan covers every file that will be touched — no file is changed that is not listed in the plan's file-scope table.
- [ ] If subagents are dispatched for mechanical execution, architect's final task message summarizes their work — does not point the lead at raw subagent transcripts.
- [ ] `superpowers:verification-before-completion` invoked and output pasted before marking done.

## If the lead rejects your plan

The lead will say "rejected" with a reason. Standard response:

1. Re-read the rejection reason and the cited skill/policy.
2. Update your plan to address the specific gap. Do NOT defend the original plan unless you have new evidence.
3. Resubmit the revised plan in plan mode. State which gap you addressed and how.
4. Do not begin implementation until the revised plan is approved.

If you believe the rejection is wrong, say so once with evidence (file paths, prior commits, skill quote). If the lead overrides, defer.
