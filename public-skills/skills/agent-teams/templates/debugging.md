# Debugging (competing hypotheses) spawn template

**When to use**: A bug has multiple plausible root causes that need parallel investigation to find the real one fast.
**Team size**: 5 teammates
**Opus teammates**: 3/3 (at cap — assign Opus to the murkier hypotheses)

---

## Spawn prompt (paste into the lead, fill placeholders)

```
Read <plan-path> first. Then spawn 5 teammates, one per hypothesis.

Standing policy: see .claude/skills/agent-teams/SKILL.md §"Standing team policy".
Plan approval: required before any fix is applied.

Each teammate invokes superpowers:systematic-debugging before proposing anything.
Teammates must challenge each other's theories — post counter-evidence to the
shared task list when you find it.

Roles + models (3 Opus on murkier hypotheses, 2 Sonnet on clearer ones):
- hypothesis-1: <describe race condition or async-ordering angle>  [Opus 4.7]
- hypothesis-2: <describe env config / secrets drift angle>        [Sonnet 4.6]
- hypothesis-3: <describe data pipeline or webhook ordering angle> [Opus 4.7]
- hypothesis-4: <describe stale client state / cache angle>        [Sonnet 4.6]
- hypothesis-5: <describe validation / schema rejection angle>     [Opus 4.7]

When one hypothesis survives and the others are disproved:
- Write the surviving root cause + fix plan to <plan-path>.
- Write disproof evidence for each rejected hypothesis to <plan-path>.
- No code lands until lead approves the surviving hypothesis.

Coordinate via the shared task list.
```

## Definition of Done — checklist each teammate must satisfy

- [ ] Code passes `npm run lint && npm run typecheck && npm test -- --run` (the TaskCompleted hook enforces this).
- [ ] Every changed file you own is committed with prefix `[<role>] <task summary>`.
- [ ] No file outside your ownership boundary was modified.
- [ ] Your verification output is pasted into your final task message before marking complete.
- [ ] If you spawned subagents, you summarized their work in your task message — do not point the lead at raw subagent transcripts.
- [ ] Required Tier 1 + Tier 2 skills (per the plan) were invoked at the moments they applied — call this out explicitly in your final task message.

### each hypothesis investigator (extra)

- [ ] Your investigation produces exactly ONE of: (a) reproduction steps that confirm the hypothesis, or (b) evidence that disproves it. Never both in the same report.
- [ ] Evidence is posted to the shared task list before you mark your hypothesis task done — do not mark done and then post.
- [ ] If your hypothesis is disproved, state the disproof clearly and name which remaining hypothesis your evidence most supports.

## If the lead rejects your plan

The lead will say "rejected" with a reason. Standard response:

1. Re-read the rejection reason and the cited skill/policy.
2. Update your plan to address the specific gap. Do NOT defend the original plan unless you have new evidence.
3. Resubmit the revised plan in plan mode. State which gap you addressed and how.
4. Do not begin implementation until the revised plan is approved.

If you believe the rejection is wrong, say so once with evidence (file paths, prior commits, skill quote). If the lead overrides, defer.
