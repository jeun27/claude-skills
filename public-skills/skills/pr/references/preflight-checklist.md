# Preflight checklist

This file is the detection knowledge for `/pr`. The skill loads it BEFORE running any check. All 11 checks fan out in parallel; categorization rules are uniform.

## In-scope detection (input to all checks)

Every check below assumes the skill has already determined the **in-scope file set** — the files that will end up in the PR. Resolve in this strict priority order:

1. **Explicit args** — paths after the command, e.g. `/pr src/foo.ts src/bar.ts`. Highest priority; overrides everything else.
2. **Conversational signal** — files the model edited in this Claude session via the `Edit` or `Write` tools. Use the in-conversation tool history; never `git status`.
3. **Neither present** — hard block via the [`fresh-session-no-conversational-context`](./recovery-recipes.md#fresh-session-no-conversational-context) recipe. The skill never falls back to "all dirty files."

The resolved in-scope set is referred to as `<files>` in the checks below.

---

## Check #1 — gh CLI authenticated

**Method:**
```bash
gh auth status
```

**Output interpretation:**
- Exit 0 + `Logged in to github.com` → authenticated, proceed
- Exit non-zero or `You are not logged into any GitHub hosts` → not authenticated
- `Token: ********` line present → token has scopes (good)

**Finding category:** hard block

**On fail:** Invoke recipe [`gh-not-authed`](./recovery-recipes.md#gh-not-authed). Skill emits paste-ready `gh auth login` command and stops.

---

## Check #2 — On a real branch (not detached HEAD)

**Method:**
```bash
git symbolic-ref --short HEAD
```

**Output interpretation:**
- Branch name (e.g. `feat/practice-realism`) → on a branch, proceed
- Exit non-zero with `fatal: ref HEAD is not a symbolic ref` → detached HEAD

**Finding category:** hard block

**On fail:** Hard block. Surface the detached-HEAD state with paste-ready `git switch -c <name>` command. The skill never auto-creates a branch from a detached HEAD because the user's intent is unclear.

---

## Check #3 — Latest origin/main known

**Method:**
```bash
git fetch origin main
```

**Output interpretation:**
- Exit 0 (silent or summary line) → fetch succeeded, `origin/main` is current
- Exit non-zero with `Could not resolve host` / `Connection refused` → network failure
- Exit non-zero with auth-related error → likely token issue

**Finding category:** auto-resolve silently (if it succeeds); hard block on network failure

**On fail:** Invoke recipe [`network-failure-on-fetch-or-push`](./recovery-recipes.md#network-failure-on-fetch-or-push) — retry once after 2s, then hard block.

---

## Check #4 — Working branch divergence from origin/main

**Method:**
```bash
git log origin/main..HEAD --oneline
```

**Output interpretation:**
- Empty output → HEAD is at or behind `origin/main` (fast-forward base; clean)
- 1+ commit lines → branch is ahead of `origin/main`; those commits are NOT in scope for the new PR (the skill branches off `origin/main` directly, not off HEAD)
- Many commits + dirty in-scope files → typical case; skill will branch off `origin/main` and re-apply only in-scope edits

**Finding category:** auto-resolve silently (informational; surfaced in the consolidated card)

**On fail:** N/A — this check informs the plan but never blocks. The "ahead 0 / 3 / 17 commits" line in the preflight prompt comes from this check.

---

## Check #5 — Dirty tracked files

**Method:**
```bash
git status -s -uno
```

**Output interpretation:**
- Empty → no tracked-file changes; skip parking step
- Lines starting with ` M`, `M `, `MM`, ` D`, `D `, `A `, etc. → tracked file modifications
- Cross-reference each line's path against the in-scope set:
  - In-scope dirty file → will be committed
  - Out-of-scope dirty file → will be parked via `git stash push -m "pr-skill-park: …" -- <path>`

**Finding category:** surface in prompt (any out-of-scope dirty file appears in the "will park" section of the consolidated card)

**On fail:** N/A — informational. Parking is the action, executed in Step 1 of the execution algorithm.

---

## Check #6 — Untracked files

**Method:**
```bash
git status -s --porcelain | grep '^??'
```

**Output interpretation:**
- Empty → no untracked files
- `?? <path>` lines → untracked files present
- Cross-reference each line's path against the in-scope set:
  - In-scope untracked file → will be `git add`-ed and committed
  - Out-of-scope untracked file → will be renamed to `<path>.pr-skill.bak` (NOT deleted)

**Finding category:** surface in prompt (any out-of-scope untracked file appears in the "will rename to .bak" section)

**On fail:** N/A — informational. Renames are recorded in `parked.json` for restoration.

---

## Check #7 — In-scope files exist on origin/main

**Method:**
```bash
git ls-tree origin/main -- <files>
```

**Output interpretation:**
- One line per file, each starting with mode + SHA + path → file exists on `origin/main` at that path (clean case)
- Missing path in output → file was renamed/deleted on `origin/main`; the local edit targets a refactored path
- Empty output for all paths → entire in-scope set is detached from current `origin/main`

**Finding category:** surface in prompt (the "Conflict check" / re-apply strategy in the consolidated card depends on this — clean apply vs Edit-tool re-apply)

**On fail:** Not a fail — drives Step 3 sub-case selection. If a file is missing, the skill uses the `Edit` tool on the new path during re-apply, anchored on the in-conversation semantic context. If re-apply can't be anchored, fall back to recipe [`stash-pop-conflict-on-refactored-target`](./recovery-recipes.md#stash-pop-conflict-on-refactored-target).

---

## Check #8 — In-scope edit applies cleanly to origin/main

**Method:**
```bash
# Generate a patch of the in-scope edit and dry-run apply it to origin/main
git diff HEAD -- <files> > .git/pr-skill/inscope.patch
git checkout origin/main -- <files> 2>/dev/null  # peek only — restored after
git apply --check .git/pr-skill/inscope.patch
git checkout HEAD -- <files>                     # restore working copy
```

**Output interpretation:**
- `git apply --check` exits 0 → patch applies cleanly to `origin/main` (clean re-apply path)
- `git apply --check` exits non-zero with `patch does not apply` → in-scope edit conflicts with `origin/main` content (refactored target)
- `error: <path>: No such file or directory` → file does not exist on `origin/main` (handled by check #7)

**Finding category:** surface in prompt (the "Conflict check: git apply --check passes" line in the consolidated card; failure changes the re-apply strategy to Edit-tool)

**On fail:** Switch Step 3 sub-case to refactored path. If even Edit-tool re-apply can't anchor, hard block with [`stash-pop-conflict-on-refactored-target`](./recovery-recipes.md#stash-pop-conflict-on-refactored-target) and let the user resolve manually.

---

## Check #9 — Existing open PR for current branch

**Method:**
```bash
gh pr list --head "$(git symbolic-ref --short HEAD)" --json number,url,title --state open
```

**Output interpretation:**
- `[]` → no existing PR; safe to derive a fresh branch name
- `[{ "number": 123, "url": "...", "title": "..." }]` → an open PR already exists for this branch
- Note: this check looks at the **current working branch**, not the new branch the skill is about to create. The new branch will collide on origin only if the derived name matches an existing remote branch (handled at push time).

**Finding category:** auto-resolve silently when `[]`; surface in prompt when an existing PR is found (informational — the skill will still create a NEW PR off `origin/main` per spec scope)

**On fail:** If a PR exists, derive a unique new branch name (e.g. append a suffix). At push time, if `gh pr create` returns 422 due to duplicate, invoke recipe [`pr-create-422-existing-pr`](./recovery-recipes.md#pr-create-422-existing-pr).

---

## Check #10 — Required env (husky pre-commit installed)

**Method:**
```bash
test -x .husky/pre-commit
```

**Output interpretation:**
- Exit 0 → pre-commit hook is present and executable; pre-commit gate will run
- Exit non-zero → `.husky/pre-commit` missing or not executable; pre-commit gate is bypassed

**Finding category:** surface in prompt (the user should know if their pre-commit gate is silently disabled)

**On fail:** Surface a one-line warning in the consolidated card (e.g. `⚠️  husky pre-commit not executable — lint-staged + tests will NOT run before commit`). Do NOT auto-install or modify hook config; that's a user-initiated repo concern.

---

## Check #11 — Schema changed without migration

**Method:**
```bash
# 1. Did schema change vs origin/main?
git diff origin/main -- server/prisma/schema.prisma
# 2. Are there any new migration directories vs origin/main?
git diff origin/main --name-only --diff-filter=A -- 'server/prisma/migrations/*'
```

**Output interpretation:**
- Schema diff empty → no schema change; pass
- Schema diff non-empty AND new migration files present → migration accompanies the schema change; pass
- Schema diff non-empty AND no new migration files → schema-without-migration violation

**Finding category:** hard block

**On fail:** Invoke recipe [`schema-without-migration`](./recovery-recipes.md#schema-without-migration). Skill stops with paste-ready pointer to `/migrate`.

---

When the model invokes /pr, load this file BEFORE running any check. The order doesn't matter (all parallel), but the categorization rules — auto-resolve silently vs surface in prompt vs hard block — must be applied uniformly so the consolidated preflight card stays predictable for the user.
