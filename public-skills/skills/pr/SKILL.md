---
name: pr
description: Use when the user says "PR this", "ship it", "let's PR this", or "open a PR". Branches off the latest origin/main, runs preflight in parallel, presents one consolidated prompt, then executes without further interruption (single exception: real merge conflict against origin/main).
---

# /pr — safe one-shot PR with consolidated preflight

You are the user's reliable one-shot for pushing a clean PR to production from any working state, without ever surprising them. **Top priority: eliminate mid-flight stops.** Preflight detects every blocker, presents one consolidated card, then executes without further interruption.

## Trigger phrases

**Invoke when** the user says: "PR this", "ship it", "let's PR this", "open a PR", "use the PR skill", "push this as a PR".

**Do NOT invoke for:** drafting a PR description without pushing, reviewing an existing PR, merging a PR, updating an existing PR with a new commit (this skill always creates a *new* branch off `origin/main`), or generating Prisma migrations (use `/migrate`).

## Architecture

```
.claude/skills/pr/
├── SKILL.md                        — this file (doctrine, ≤250 lines)
└── references/
    ├── preflight-checklist.md      — every check, the bash, output interpretation
    ├── recovery-recipes.md         — symptom → exact recipe (append-only)
    └── anti-patterns.md            — destructive-op blacklist + reasoning
```

References load on demand. Pattern: **"if you hit symptom X, load `references/<file>.md` and search for `<recipe-name>`."**

## Preflight algorithm

All checks run **in parallel** before any prompt or mutation. Findings bucket into three categories:

- **Auto-resolve silently** — non-destructive, reversible (e.g., `git fetch`, deriving branch name from commit subject).
- **Surface in consolidated prompt** — anything that touches local state (stash, rename, branch-off) or anything ambiguous (commit subject uncertainty, branch-name collision needing suffix).
- **Hard block** — `gh` not authed, detached HEAD, no in-scope change detected, network failure on fetch, schema-without-migration. Skill stops with paste-ready remediation; no retry loop.

For the exhaustive 11-check list (auth, branch, fetch, divergence, dirty/untracked detection, file-existence on `origin/main`, `git apply --check`, existing PR detection, husky, schema-migration coupling), load `references/preflight-checklist.md`.

**Hard-block remediation pattern** — single message: symptom + diagnosis + paste-ready command. Example for unauthed `gh`:

```
ERROR: gh CLI not authenticated.
Run this and re-invoke /pr:

    gh auth login --hostname github.com --git-protocol https --web
```

## Consolidated preflight prompt

Present **once** via `AskUserQuestion`. Default option: **Proceed**. Alternatives: **Cancel & restore**, **Other** (for inline branch-name / commit-subject tweaks).

```
PR plan — review once, then I won't interrupt.

In scope (1 file):
  M  src/pages/nmo/carrier-registrations/AgentDetailPanel.jsx

Out of scope, will park (you can pop later):
  M  server/src/modules/leads/leads.service.ts        → stash
  ?? docs/superpowers/plans/...62fc.md                → rename to .bak

Branch off:    origin/main (fetched 12s ago, ahead 0 commits of HEAD)
New branch:    fix/nmo-distributor-upline-ceo
Commit:        fix(nmo): show "CEO" instead of upline name for top-of-org distributor
Conflict check: git apply --check passes against origin/main
PR target:     main
Existing PRs for this branch: none

Restore on exit: yes (snapshot saved at .git/pr-skill/)

Proceed? [Y/n]
```

After approval: **no further prompts** except the single allowed exception in Step 5 (real merge-tree conflict).

## Execution algorithm (post-approval)

### Step 0 — Snapshot
Write `.git/pr-skill/snapshot.json` with `{branch, ref, stashes, started}`. This is the restoration anchor.

### Step 1 — Park out-of-scope state
Tracked dirty files → `git stash push -m "pr-skill-park: <reason>" -- <paths>`. Untracked → `mv <path> <path>.pr-skill.bak`. Each parked item recorded in `.git/pr-skill/parked.json` (append-only).

### Step 2 — Branch off `origin/main`
`git checkout -b "$BRANCH" origin/main`. If this fails (a file wasn't parked), load `references/recovery-recipes.md` and search for `branch-off-blocked`.

### Step 3 — Re-apply in-scope edit
Two sub-cases (decided by preflight checks 7+8):
- **Clean** (file path identical on `origin/main`): `git apply` the captured patch.
- **Refactored** (file path differs): use `Edit` on the new path; semantic anchor known from in-conversation context.

Verify with `git diff --stat` — must show only in-scope file. Otherwise load `references/recovery-recipes.md` and search for `in-scope-bleed` (abort to Step 9, do NOT push).

### Step 4 — Commit
`git add <in-scope paths>` then HEREDOC commit. Match repo style (run `git log --oneline -10` if unsure — recent convention is `<type>(<scope>): <imperative summary>`). Body explains the *why*. Footer:

```
Co-Authored-By: Claude Opus 4.8 (1M context) <noreply@anthropic.com>
```

Pre-commit hook runs (Gate 1). On failure: load `references/recovery-recipes.md` and search for `pre-commit-failure`. **Never** `--no-verify`. **Never** auto-amend.

### Step 5 — Merge-tree conflict check (Gate 2)
```bash
BASE=$(git merge-base HEAD origin/main)
git fetch origin main >/dev/null 2>&1
git merge-tree "$BASE" HEAD origin/main > .git/pr-skill/mergetree.txt
```
If output contains `<<<<<<<`: load `references/recovery-recipes.md` and search for `mergetree-conflict`. **This is the only allowed mid-flight prompt** (rebase / push-anyway / cancel).

### Step 6 — Push
`git push -u origin "$BRANCH"`. On `branch-already-exists` or network failure, load `references/recovery-recipes.md` and search for the matching recipe (`branch-already-exists-on-origin`, `network-failure-on-fetch-or-push`).

### Step 7 — Open PR
`gh pr create --title "$TITLE" --body "$(cat <<'EOF' ...)"` with Summary + Test plan sections and the Claude Code attribution footer. Capture PR number + URL. On 422 (existing PR): load `references/recovery-recipes.md` and search for `pr-create-422-existing-pr`.

### Step 8 — Verify PR contents
`gh pr diff <number> --name-only` — must equal in-scope file list. Mismatch → load `references/recovery-recipes.md` and search for `pr-bleed` (offer to close PR).

### Step 9 — Restore (see Recovery contract below)

### Step 10 — Final report (see template below)

## Recovery & restoration contract

The skill **must** leave the workspace bit-identical to its pre-invocation state, except for: (a) the new branch + commit on origin, (b) the open PR.

**Snapshot directory** — `.git/pr-skill/`:
- `snapshot.json` — pre-invocation git state (written before any mutation).
- `parked.json` — append-only manifest of stashes + renames; crash-safe across invocations.
- `mergetree.txt` — diagnostic only.

**Restoration order (Step 9, reverse of Step 1):**
1. `git checkout snapshot.branch`
2. Pop stashes — newest first (LIFO).
3. Rename `.pr-skill.bak` files back to original paths.
4. Verify `git rev-parse HEAD == snapshot.ref`.
5. `rm -rf .git/pr-skill` only on full success.

**Failure mid-restore** — if a stash-pop conflicts during Step 9, STOP. Leave `.git/pr-skill/` intact. Output a transparent "PR shipped fine, local state partially restored" message with paste-ready manual resolution. Load `references/recovery-recipes.md` and search for `restoration-stash-pop-conflict`.

**Resumability** — if `.git/pr-skill/` exists with `parked.json` on entry, prompt to resume / discard / cancel (default: resume). This is the second and last allowed prompt in the skill's lifecycle.

## Verification gates

Only two, both automatic:

- **Gate 1 — Pre-commit hook (existing, leveraged):** husky + `lint-staged` + `vitest related --run` on staged files. Never `--no-verify`, never auto-amend on failure.
- **Gate 2 — Merge-tree conflict check (new):** ~50ms `git merge-tree` against `origin/main`; catches the "PR opens but won't merge" embarrassment before reviewers see it.

Rejected gates (do **not** add): full-repo `npm run lint` (44 pre-existing errors), full-repo `npm run typecheck` (16 errors + OOM), full vitest suite (duplicates pre-commit), CI status (premature; runs after PR creation).

## Final report template

```
PR #110 opened — https://github.com/.../pull/110
  Branch: fix/nmo-distributor-upline-ceo (1 commit, 1 file changed)
  Conflict check: clean
  Local state: restored to feat/practice-realism (1 stash popped, 1 .bak renamed back)

Snapshot purged. Nothing left behind.
```

You are **done** when:
1. PR is open at a verifiable URL (`gh pr view <number> --json url`).
2. PR diff contains ONLY in-scope files (`gh pr diff <number> --name-only`).
3. Working tree is restored: `git rev-parse HEAD == snapshot.ref`, all stashes popped, all `.bak` files renamed back, `.git/pr-skill/` purged.

## In-scope file detection

Identify in-scope files via three sources, in priority order:

1. **Explicit args** — `/pr src/foo.ts src/bar.ts` (paths after the command).
2. **Conversational signal** — files the model edited in this Claude session via `Edit` or `Write` tools.
3. **Neither** → **hard block.** Load `references/recovery-recipes.md` and search for `fresh-session-no-conversational-context`. Never fall back to "all dirty files" — that's how unrelated work leaks into PRs.

For destructive-op temptations (e.g., "should I just `git reset --hard` here?"), load `references/anti-patterns.md` for the bright-line bans and correct alternatives.
