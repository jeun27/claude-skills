# Parallel PR review spawn template

**When to use**: A PR needs simultaneous security, performance, and test-coverage review before merge.
**Team size**: 3 teammates (reviewers)
**Opus teammates**: 1/3 (within cap)

---

## Spawn prompt (paste into the lead, fill placeholders)

```
Read <plan-path> (or the PR description at <pr-url> if no plan file exists).
Then spawn 3 reviewer teammates.

Standing policy: see .claude/skills/agent-teams/SKILL.md §"Standing team policy".
File ownership: read-only review — no teammate edits files. Lead synthesizes.

Each reviewer invokes superpowers:using-superpowers, then
superpowers:requesting-code-review on their specific lens.

Roles + models:
- security    [Opus 4.7]: authz on new routes, token handling, input validation,
  PII paths, secrets exposure. Most ambiguous reasoning surface — Opus.
- performance [Sonnet 4.6]: N+1 queries, render thrash, bundle delta, unindexed
  DB reads. For any FE perf finding invoke the `optimize` skill.
- tests       [Sonnet 4.6]: golden-path + edge-case coverage, no flaky waits,
  no DB mocks where a real DB call is what's needed.

Sequence: all three review in parallel, post findings to shared task list.
Lead reads all three outputs and writes one consolidated review.
```

## Definition of Done — checklist each teammate must satisfy

- [ ] Code passes `npm run lint && npm run typecheck && npm test -- --run` (the TaskCompleted hook enforces this).
- [ ] Every changed file you own is committed with prefix `[<role>] <task summary>`.
- [ ] No file outside your ownership boundary was modified.
- [ ] Your verification output is pasted into your final task message before marking complete.
- [ ] If you spawned subagents, you summarized their work in your task message — do not point the lead at raw subagent transcripts.
- [ ] Required Tier 1 + Tier 2 skills (per the plan) were invoked at the moments they applied — call this out explicitly in your final task message.

### security reviewer (extra)

- [ ] Every new route checked for authz — document which middleware enforces it or explicitly note if it is intentionally public.
- [ ] Every user-controlled input traced to its validation layer — note any path where raw input reaches a DB query, shell call, or response.
- [ ] Every secret (API keys, tokens, env vars) checked that it does not appear in logs, error messages, or API responses.

### performance reviewer (extra)

- [ ] Bundle delta measured (kB before vs. after) and stated explicitly in findings.
- [ ] No new N+1 query introduced — each new DB call in a loop is called out as a finding.
- [ ] No new render path that should memoize but does not — document any component that re-renders on every parent render without a `useMemo`/`useCallback` guard.

### tests reviewer (extra)

- [ ] Every significant code path has a test or an explicit "covered by integration test at <path>" note.
- [ ] No newly skipped or `xit`/`xtest` tests added without a tracking comment.
- [ ] No `waitForTimeout` or `sleep` calls in new test code.

## If the lead rejects your plan

The lead will say "rejected" with a reason. Standard response:

1. Re-read the rejection reason and the cited skill/policy.
2. Update your plan to address the specific gap. Do NOT defend the original plan unless you have new evidence.
3. Resubmit the revised plan in plan mode. State which gap you addressed and how.
4. Do not begin implementation until the revised plan is approved.

If you believe the rejection is wrong, say so once with evidence (file paths, prior commits, skill quote). If the lead overrides, defer.
