<!-- Copy this file when starting a new agent-teams run. Replace placeholders. Keep heading names exact — RECOVERY.md and the digest-enforcement hook depend on them. -->

# <Plan title> — implementation plan

**Status**: in progress | ✅ done | ⚠️ partial | ❌ blocked | ⚠️ rate-limited
**Owner**: lead session (<model>) + N teammates
**Plan written**: YYYY-MM-DD
**Source**: <user request, ticket, or critique pass>

## Result + success criteria

<one paragraph in the user's words; bullet success criteria>

## Chosen approach + alternatives rejected

**Chosen**: <approach + why>

**Rejected**:
- <alt 1> — reason
- <alt 2> — reason

## File-level scope (file ownership — no overlap)

| Owner       | Files / directory                                           |
| ----------- | ----------------------------------------------------------- |
| Lead        |                                                             |
| Teammate A  |                                                             |
| Teammate B  |                                                             |
| Teammate C  |                                                             |

## Task graph

**Parallel block:**
- [ ] T-A1: <task>
- [ ] T-B1: <task>
- [ ] T-C1: <task>

**Sequential after parallel:**
- [ ] L-1: <integration / verification>
- [ ] L-2: <progress digest>

## Per-role verification command

- **Lead**: <exact command>
- **Teammate A**: <exact command>
- **Teammate B**: <exact command>
- **Teammate C**: <exact command>

## Roster + model assignment

| Role        | Model       | Why |
| ----------- | ----------- | --- |
| Lead        |             |     |
| Teammate A  |             |     |
| Teammate B  |             |     |
| Teammate C  |             |     |

**Opus teammates: N/3** (within cap).
**Total teammates: N** (within 3-5 range).

## Required skills (this run)

- Tier 1 (every teammate): `superpowers:using-superpowers`, `superpowers:verification-before-completion`, `superpowers:requesting-code-review` (if non-trivial).
- Tier 2: <list which apply for this run; cite the SKILL.md table>

## Cost + kill check

- Plan tasks: ≤ 12 ✓
- Opus teammates: ≤ 3 ✓
- No `**/migrations/**` touch ✓
- Phase 1 surfaced no "needs-a-human" question ✓
- Estimated wall-clock: <H:MM>; estimated cost band: <$range — note if unvalidated>

**Cleared to proceed** | **BLOCKED — surface to user**

## Permissions pre-flight

Operations needed: <list>. Default-allowed: <yes/no>. Missing from `.claude/settings.local.json`: <list — if any, STOP and tell user>.

## Progress digest

_(filled in at end of run by lead)_

**Status**: <flag>
**Completed**: <date>
**Run by**: lead (<model>) + N teammates

### What shipped

| File | Status | Notes |
| ---- | ------ | ----- |

### Verification

- [ ] <verification cmd 1>
- [ ] <verification cmd 2>

### Open questions for the user

1. <question>

### What was deferred / not done

- <item>

### Followups to consider

- <item>
