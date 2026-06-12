---
name: explain-this-pr
description: Use before merging a PR I haven't read; trigger on 'explain this PR', 'is this safe to merge', 'what does this change', 'should I merge this', or when I paste a PR link / diff and want a plain-English read before clicking merge.
---

# explain-this-pr

**Automation:** ON-DEMAND

Bryan isn't an engineer and shouldn't have to read a diff to decide whether to merge. Given a PR or a diff, explain in plain words what it changes, whether it's safe, what could break, and the one or two things to spot-check in prod. The whole point is a clear merge call — yes, no, or with-caution — so he can act in a minute instead of squinting at code.

## What you produce

```
PR: <title or one-line restatement of what it's trying to do>

In plain English:
<2-4 sentences — what this changes from the user's point of view>

Touches: registration | lead-flow | hierarchy | money/comms infra | internal only
Files changed: <count> (<the load-bearing ones, named>)

Safe to merge:  YES | WITH CAUTION | NO
Why: <one or two sentences — the real reason for the call>

Could break:
- <plain-English risk, or "nothing obvious">

Spot-check after merge (1-2 things):
- <exact thing to click/look at in prod to confirm it's fine>
```

## How to do it

1. **Read the actual diff, not just the title.** Use `gh pr view <n> --json ...` / `gh pr diff <n>`, or read the diff Bryan pasted. Find the real change, not the description's promise.
2. **Translate, don't transcribe.** Say what changes for a real agent using the app, not which function moved.
3. **Make the merge call obvious.** Default to the order of Bryan's north stars and the truth rules:
   - **NO** — touches money (Stripe), comms infra (Telnyx), or could block registration / break lead flow, and the safety isn't clearly proven. Anything that could let Telnyx-affecting or charge-affecting code ship without a check is NO until verified.
   - **WITH CAUTION** — looks fine but touches a north star (registration, lead flow, hierarchy) or has no tests. Mergeable, but spot-check right after.
   - **YES** — internal-only, low blast radius, behavior preserved, or well-covered by tests.
4. **Check it's green before blessing it.** If CI exists, say whether checks pass. If you can't tell, say "couldn't confirm CI — don't merge until checks are green." Never call something safe on a red or unknown build.
5. **Give a real spot-check.** Name the exact screen or action in prod (his "live-test in prod" model), not a vague "test it."

## Examples

**Example — safe internal cleanup**

```
PR: Split the big dialer file into smaller pieces

In plain English:
Moves dialer code into a few smaller files. No new features, nothing changes for agents — same buttons, same behavior.

Touches: internal only
Files changed: 5 (dialer.ts split into dialer/call.ts, dialer/state.ts, ...)

Safe to merge: YES
Why: Pure reorganization, behavior preserved, CI checks are green.

Could break:
- Nothing obvious if the build passes.

Spot-check after merge:
- Open the dialer and place one test call to confirm it still connects.
```

**Example — touches the moat, hold up**

```
PR: Change how leads get assigned in round-robin

In plain English:
Rewrites the rule that decides which agent gets the next lead. Affects who gets paid for what.

Touches: lead-flow (the moat)
Files changed: 2 (lead-flow/roundRobin.ts, plus a config)

Safe to merge: WITH CAUTION
Why: It works in tests, but lead flow is the moat and this changes money-affecting logic. Merge, then watch it immediately.

Could break:
- Leads could double-assign or skip an agent if the new rule has an edge case.

Spot-check after merge:
- Send 2-3 test leads and confirm they round-robin to different agents in order.
```

## Don'ts

- Don't bury the verdict. The YES/WITH CAUTION/NO line is the answer — lead with clarity.
- Don't call something safe on a red or unknown CI. Say so and tell him to wait.
- Don't rewrite the PR or fix the code here — this is a read, not a change. If it's NO, say what would make it a YES.
- Don't drown him in file-by-file detail. Name only the files that carry the risk.
