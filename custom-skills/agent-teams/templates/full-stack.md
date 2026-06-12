# Full-stack feature spawn template

**When to use**: A feature spans the Express backend, the React portal, and Playwright e2e — all three surfaces ship together.
**Team size**: 3 teammates
**Opus teammates**: 2/3 (within cap)

---

## Spawn prompt (paste into the lead, fill placeholders)

```
Read <plan-path> first. Then spawn 3 teammates.

Standing policy: see .claude/skills/agent-teams/SKILL.md §"Standing team policy".
Plan approval: required for any task touching >1 file or any public surface.

Roles + models:
- backend [Opus 4.7]: owns server/src/modules/<feature>/. Ships service + routes
  + Jest tests. Defines the API contract; portal mocks against it until it ships.
- portal  [Opus 4.7]: owns src/pages/<area> + src/components/<area> + src/api/.
  Light-mode hero, navy #1B2A4A + ocean blue #2E6BC6, JetBrains Mono for numeric
  columns, no exclamation points, WCAG AA tap targets ≥ 44px. Verify dark mode.
  Before marking UI done: invoke `audit` skill (a11y + perf) + `polish` skill.
- e2e     [Sonnet 4.6]: owns e2e/ Playwright spec + any DB migration script.
  Runs: npm run lint && npm run typecheck && npm test.

Sequence: backend ships API contract → portal builds against it → e2e runs last.
Coordinate via the shared task list.
```

## Definition of Done — checklist each teammate must satisfy

- [ ] Code passes `npm run lint && npm run typecheck && npm test -- --run` (the TaskCompleted hook enforces this).
- [ ] Every changed file you own is committed with prefix `[<role>] <task summary>`.
- [ ] No file outside your ownership boundary was modified.
- [ ] Your verification output is pasted into your final task message before marking complete.
- [ ] If you spawned subagents, you summarized their work in your task message — do not point the lead at raw subagent transcripts.
- [ ] Required Tier 1 + Tier 2 skills (per the plan) were invoked at the moments they applied — call this out explicitly in your final task message.

### backend role (extra)

- [ ] API contract documented in PR description (endpoints, request/response shape, auth requirements).
- [ ] Every new route has authz middleware — no unauthenticated paths unless explicitly required.
- [ ] Service has Jest tests for the happy path and at least 1 edge case.
- [ ] No DB query inside a tight loop (paginate, batch, or use a join instead).

### portal role (extra)

- [ ] Light-mode and dark-mode both verified by screenshot before marking done.
- [ ] All interactive tap targets are ≥ 44px on touch breakpoints.
- [ ] Numeric and financial columns use tabular numerals and JetBrains Mono.
- [ ] All copy contains zero exclamation points.
- [ ] `audit` skill report shows no P0/P1 a11y findings; `polish` skill ran before marking done.

### e2e role (extra)

- [ ] Spec covers the golden path and at least 1 edge case (e.g. validation failure or empty state).
- [ ] No `waitForTimeout` calls anywhere in the spec.
- [ ] Uses `page.getByRole` over CSS selectors wherever the role query is unambiguous.

## If the lead rejects your plan

The lead will say "rejected" with a reason. Standard response:

1. Re-read the rejection reason and the cited skill/policy.
2. Update your plan to address the specific gap. Do NOT defend the original plan unless you have new evidence.
3. Resubmit the revised plan in plan mode. State which gap you addressed and how.
4. Do not begin implementation until the revised plan is approved.

If you believe the rejection is wrong, say so once with evidence (file paths, prior commits, skill quote). If the lead overrides, defer.
