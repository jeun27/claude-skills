---
name: eval-harness
description: Use when setting up eval-driven development, defining pass/fail criteria, measuring agent reliability with pass@k metrics, creating regression test suites, or benchmarking agent performance across model versions. Formal evaluation framework for Claude Code sessions.
origin: ECC
tools: Read, Write, Edit, Bash, Grep, Glob
---

# Eval Harness Skill

A formal evaluation framework for Claude Code sessions, implementing eval-driven development (EDD) principles.

## When to Activate

- Setting up eval-driven development (EDD) for AI-assisted workflows
- Defining pass/fail criteria for Claude Code task completion
- Measuring agent reliability with pass@k metrics
- Creating regression test suites for prompt or agent changes
- Benchmarking agent performance across model versions

## Philosophy

Eval-Driven Development treats evals as the "unit tests of AI development":
- Define expected behavior BEFORE implementation
- Run evals continuously during development
- Track regressions with each change
- Use pass@k metrics for reliability measurement

## Eval Types

### Capability Evals
Test if Claude can do something it couldn't before:
```markdown
[CAPABILITY EVAL: feature-name]
Task: Description of what Claude should accomplish
Success Criteria:
  - [ ] Criterion 1
  - [ ] Criterion 2
  - [ ] Criterion 3
Expected Output: Description of expected result
```

### Regression Evals
Ensure changes don't break existing functionality:
```markdown
[REGRESSION EVAL: feature-name]
Baseline: SHA or checkpoint name
Tests:
  - existing-test-1: PASS/FAIL
  - existing-test-2: PASS/FAIL
  - existing-test-3: PASS/FAIL
Result: X/Y passed (previously Y/Y)
```

## Grader Types

### 1. Code-Based Grader
Deterministic checks using code:
```bash
# Check if file contains expected pattern
grep -q "export function handleAuth" src/auth.ts && echo "PASS" || echo "FAIL"

# Check if tests pass
npm test -- --testPathPattern="auth" && echo "PASS" || echo "FAIL"

# Check if build succeeds
npm run build && echo "PASS" || echo "FAIL"
```

### 2. Model-Based Grader
Use Claude to evaluate open-ended outputs:
```markdown
[MODEL GRADER PROMPT]
Evaluate the following code change:
1. Does it solve the stated problem?
2. Is it well-structured?
3. Are edge cases handled?
4. Is error handling appropriate?

Score: 1-5 (1=poor, 5=excellent)
Reasoning: [explanation]
```

### 3. Human Grader
Flag for manual review:
```markdown
[HUMAN REVIEW REQUIRED]
Change: Description of what changed
Reason: Why human review is needed
Risk Level: LOW/MEDIUM/HIGH
```

## Metrics

### pass@k
"At least one success in k attempts"
- pass@1: First attempt success rate
- pass@3: Success within 3 attempts
- Typical target: pass@3 > 90%

### pass^k
"All k trials succeed"
- Higher bar for reliability
- pass^3: 3 consecutive successes
- Use for critical paths

## Eval Workflow

### 1. Define (Before Coding)
```markdown
## EVAL DEFINITION: feature-xyz

### Capability Evals
1. Can create new user account
2. Can validate email format
3. Can hash password securely

### Regression Evals
1. Existing login still works
2. Session management unchanged
3. Logout flow intact

### Success Metrics
- pass@3 > 90% for capability evals
- pass^3 = 100% for regression evals
```

### 2. Implement
Write code to pass the defined evals.

### 3. Evaluate
```bash
# Run capability evals
[Run each capability eval, record PASS/FAIL]

# Run regression evals
npm test -- --testPathPattern="existing"

# Generate report
```

### 4. Report
```markdown
EVAL REPORT: feature-xyz
========================

Capability Evals:
  create-user:     PASS (pass@1)
  validate-email:  PASS (pass@2)
  hash-password:   PASS (pass@1)
  Overall:         3/3 passed

Regression Evals:
  login-flow:      PASS
  session-mgmt:    PASS
  logout-flow:     PASS
  Overall:         3/3 passed

Metrics:
  pass@1: 67% (2/3)
  pass@3: 100% (3/3)

Status: READY FOR REVIEW
```

## Integration Patterns

This skill has no slash commands — implement each phase with the standard tools
(Write, Read, Bash, Grep, Glob).

### Pre-Implementation — define the eval
Use **Write** to create the eval definition file, following the
`EVAL DEFINITION` template under [Eval Workflow](#1-define-before-coding):
```
Write .claude/evals/feature-name.md
```

### During Implementation — check status
Run the code-based graders with **Bash** and read prior runs with **Read**:
```bash
# Capability + regression graders (see Grader Types)
grep -q "export function handleAuth" src/auth.ts && echo "PASS" || echo "FAIL"
npm test -- --testPathPattern="feature-name"
```
Append each outcome to the run log with **Bash**:
```bash
echo "$(date -u +%FT%TZ) capability=3/3 regression=3/3" >> .claude/evals/feature-name.log
```

### Post-Implementation — report
Use **Write** to emit the full report (see the `EVAL REPORT` template under
[Report](#4-report)) to `.claude/evals/feature-name.md` or a release snapshot at
`docs/releases/<version>/eval-summary.md`.

## Eval Storage

Store evals in project:
```
.claude/
  evals/
    feature-xyz.md      # Eval definition
    feature-xyz.log     # Eval run history
    baseline.json       # Regression baselines
```

## A/B Trim Eval — shrink a skill, then measure the win

When a skill (or prompt, or doc) underperforms, the instinct is to **add** more
instructions. Often the opposite wins: **delete 90% down to the gotchas** and the
model does better — it stays focused instead of chasing every branch you wrote.

Real example (Nick Ni, WorkOS "Case" harness): 10,000 lines of auto-generated
docs-skills → rewritten to **553 lines of just gotchas**. Ran ~10x faster *and*
scored higher. One skill in isolation: **77% correct with it loaded vs 97%
without** — the skill was actively making the model worse. He only knew because he
measured.

### The recipe (don't grow blind — A/B it)

1. **Pick 3–5 real tasks** the skill is supposed to handle. Same tasks for both arms.
2. **Arm A — as-is:** run the skill unchanged on the tasks. Record pass/fail per task.
3. **Arm B — trimmed:** save a copy cut to ~10% — keep only the gotchas and the
   non-obvious rules, delete the explanatory bulk the model already knows.
4. **Run Arm B** on the same tasks. Record pass/fail.
5. **Compare** pass@k (and token/latency cost). Keep the winner. If trimmed ties or
   wins, ship the trim — less context is cheaper and usually steadier.
6. **Also run the "no skill" baseline** when you suspect a skill is hurting. If the
   model does *better* with the skill unloaded, the skill is net-negative — cut it
   or reduce it to pure gotchas.

### What to keep when you trim

- Gotchas and traps the model gets reliably wrong (this is the gold).
- Hard constraints / "never do X" rules specific to this project.
- Exact file paths, env var names, command invocations it can't guess.

### What to cut

- Explanations of things the model already knows how to do (it knows how to code).
- Comprehensive coverage "for completeness" — that's what sends it on goose chases.
- Restating general best practices. Guide, don't prescribe.

Anti-pattern: chasing pass rate by *adding* context. Measure first; more tokens
often means worse results.

## Best Practices

1. **Define evals BEFORE coding** - Forces clear thinking about success criteria
2. **Run evals frequently** - Catch regressions early
3. **Track pass@k over time** - Monitor reliability trends
4. **Use code graders when possible** - Deterministic > probabilistic
5. **Human review for security** - Never fully automate security checks
6. **Keep evals fast** - Slow evals don't get run
7. **Version evals with code** - Evals are first-class artifacts

## Example: Adding Authentication

```markdown
## EVAL: add-authentication

### Phase 1: Define (10 min)
Capability Evals:
- [ ] User can register with email/password
- [ ] User can login with valid credentials
- [ ] Invalid credentials rejected with proper error
- [ ] Sessions persist across page reloads
- [ ] Logout clears session

Regression Evals:
- [ ] Public routes still accessible
- [ ] API responses unchanged
- [ ] Database schema compatible

### Phase 2: Implement (varies)
[Write code]

### Phase 3: Evaluate
Run the code-based graders with Bash and record each PASS/FAIL (see Integration Patterns above).

### Phase 4: Report
EVAL REPORT: add-authentication
==============================
Capability: 5/5 passed (pass@3: 100%)
Regression: 3/3 passed (pass^3: 100%)
Status: SHIP IT
```

## Product Evals (v1.8)

Use product evals when behavior quality cannot be captured by unit tests alone.

### Grader Types

1. Code grader (deterministic assertions)
2. Rule grader (regex/schema constraints)
3. Model grader (LLM-as-judge rubric)
4. Human grader (manual adjudication for ambiguous outputs)

### pass@k Guidance

- `pass@1`: direct reliability
- `pass@3`: practical reliability under controlled retries
- `pass^3`: stability test (all 3 runs must pass)

Recommended thresholds:
- Capability evals: pass@3 >= 0.90
- Regression evals: pass^3 = 1.00 for release-critical paths

### Eval Anti-Patterns

- Overfitting prompts to known eval examples
- Measuring only happy-path outputs
- Ignoring cost and latency drift while chasing pass rates
- Allowing flaky graders in release gates

### Minimal Eval Artifact Layout

- `.claude/evals/<feature>.md` definition
- `.claude/evals/<feature>.log` run history
- `docs/releases/<version>/eval-summary.md` release snapshot
