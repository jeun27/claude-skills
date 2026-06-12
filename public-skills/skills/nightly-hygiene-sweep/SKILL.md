---
name: nightly-hygiene-sweep
description: Scheduled nightly cleanup of the AgentOS repo; also trigger on 'run a hygiene sweep', 'clean up the repo tonight', 'do the nightly cleanup', or when I want the small safe tidy-ups done without me watching.
---

# nightly-hygiene-sweep

**Automation:** LOCAL ROUTINE

Every night, do the small, boring, safe cleanups so the code doesn't rot — and so a future hire isn't horrified. This is the janitor pass, not the renovation. It touches only things that can't change how the app behaves: dead imports, leftover debug logs, obviously-unused files, and formatting. Anything riskier than that gets flagged for Bryan, not done. Then it proves the app still builds and lint is clean before claiming success.

## What you produce

A short summary Bryan can read in 30 seconds, in plain words:

```
NIGHTLY SWEEP — <date>

Cleaned (safe, done):
- <plain-English thing, e.g. "Removed 4 leftover console.log debug lines in the dialer">
- <...>

Build + lint: GREEN  (ran <repo's build + lint command>) | RED — reverted, see below

Left alone on purpose (your call):
- <thing that looked deletable but isn't obviously safe> — why I didn't touch it
- <...>

Nothing to clean tonight: <only if true>
```

If the build or lint goes red after a change, revert that change, keep the rest, and say so. Never leave the repo broken overnight.

## How to do it

1. **Only do safe cleanups.** Safe means "cannot change what the app does":
   - Dead imports (imported but never used).
   - Stray debug output — `console.log`, `print`, commented-out blocks left from debugging.
   - Obviously-dead files — nothing references them anywhere in the repo. Confirm with a repo-wide search before removing.
   - Formatting via the repo's existing formatter only (don't hand-reformat).
2. **Confirm the commands, don't guess them.** Find the real build + lint commands in `package.json` scripts or the CI config before running anything. Don't invent commands.
3. **Verify green after each batch.** Run the repo's build + lint. If a change turns it red, revert just that change and note it. Done = green, always.
4. **Flag, don't delete, anything uncertain.** A file that *looks* unused but is referenced by config, a route, or a build step stays. A function only called in one weird place stays. Put it under "Left alone on purpose" with a one-line why.
5. **Write the fifth-grade summary.** Direct, plain, no exclamation points. Bryan should know exactly what changed and what he still needs to decide.

## Examples

**Example — a normal quiet night**

```
NIGHTLY SWEEP — 2026-06-05

Cleaned (safe, done):
- Removed 6 unused imports across 3 files in the registration flow.
- Deleted 2 leftover console.log lines in lead-flow/roundRobin.

Build + lint: GREEN (ran npm run build && npm run lint)

Left alone on purpose (your call):
- src/legacy/oldDialer.ts looks unused but a webhook config still points at it. Didn't touch it — tell me if that webhook is dead and I'll remove both.
```

**Example — a change broke the build**

```
NIGHTLY SWEEP — 2026-06-06

Cleaned (safe, done):
- Removed 3 unused imports in hierarchy/tree.

Build + lint: GREEN after revert (ran npm run build && npm run lint)

Left alone on purpose (your call):
- Tried removing an "unused" helper in lead-flow/intake — build went red, so I reverted it. It's used indirectly. Leaving it.
```

## Don'ts

- Don't delete or refactor anything you can't prove is unused with a repo-wide search. When in doubt, flag it.
- Don't rename, move, or restructure files — that's carving, not sweeping. Point Bryan at `carve-this-file` if something's too big.
- Don't change behavior to "improve" it. This pass is invisible to users by design.
- Don't claim success without a green build + lint run. Red means revert and report.
