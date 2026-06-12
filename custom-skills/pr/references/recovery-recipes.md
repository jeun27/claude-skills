# Recovery recipes

This file is **append-only knowledge**. Add new recipes as novel failure modes are encountered. Never delete an entry; if a recipe becomes obsolete, mark with `> [obsolete: <reason>]` but keep the entry. The skill greps these symptom strings to find the right recipe fast.

## Symptom index

| Symptom string | One-line description |
| --- | --- |
| [`stash-pop-conflict-on-refactored-target`](#stash-pop-conflict-on-refactored-target) | Stashed change can't reapply because the target file moved/renamed on origin/main |
| [`pre-commit-failure`](#pre-commit-failure) | Husky pre-commit hook (lint-staged + vitest) failed during Step 4 commit |
| [`mergetree-conflict`](#mergetree-conflict) | `git merge-tree` shows conflict markers — branch won't fast-forward into main |
| [`gh-not-authed`](#gh-not-authed) | `gh auth status` failed; PR cannot be created |
| [`branch-off-blocked`](#branch-off-blocked) | `git checkout -b` failed at Step 2; usually a file wasn't stashed in Step 1 |
| [`branch-already-exists-on-origin`](#branch-already-exists-on-origin) | Push failed because remote branch with that name already exists |
| [`pr-create-422-existing-pr`](#pr-create-422-existing-pr) | `gh pr create` returned 422 — an open PR exists for this branch already |
| [`schema-without-migration`](#schema-without-migration) | `server/prisma/schema.prisma` changed but no new migration directory exists |
| [`in-scope-bleed`](#in-scope-bleed) | Re-applied diff touches files outside the in-scope set; abort before push |
| [`restoration-stash-pop-conflict`](#restoration-stash-pop-conflict) | Step 9 restoration: a stash-pop conflicted; PR is shipped, local state is partial |
| [`network-failure-on-fetch-or-push`](#network-failure-on-fetch-or-push) | `git fetch` or `git push` failed with network error |
| [`fresh-session-no-conversational-context`](#fresh-session-no-conversational-context) | No explicit args + no in-session edits — skill cannot infer in-scope set |

---

## `stash-pop-conflict-on-refactored-target`

**Symptom:** During Step 9 restoration (or during Step 3 re-apply when the in-scope file itself was previously stashed), `git stash pop` aborts with `CONFLICT (content): Merge conflict in <path>`. The conflict happens because the file's structure on `origin/main` no longer matches the structure the stash was built against (target was refactored/renamed/moved between the time the user edited it and the time the skill ran).

**Diagnosis:** A stash records a 3-way merge base. When that base no longer exists in a recognizable form (because the file was rewritten upstream), stash-pop has nothing clean to merge against. This is the exact failure that originally motivated `/pr` v2.

**Recipe:**
```bash
# 1. Identify the stash entry by its skill-prefixed message
STASH_REF=$(git stash list | grep 'pr-skill-park:' | head -1 | cut -d: -f1)

# 2. Show the stashed change so the user (and the model) can see what to re-apply
git stash show -p "$STASH_REF"

# 3. Hard-reset the conflicted file from origin/main (its current source-of-truth state)
git checkout origin/main -- <path>

# 4. Re-apply by hand using the Edit tool — anchor on the semantic intent recorded
#    in the in-conversation context, not on the line numbers from the stash patch.

# 5. Once the user-visible re-apply matches intent, drop the stash (it's been
#    superseded by the manual re-apply)
git stash drop "$STASH_REF"
```

**If recipe fails:** Surface to user with paste-ready manual command:
```
git stash show -p stash@{0}    # inspect what we tried to re-apply
git stash drop stash@{0}       # discard if you've reapplied by hand, or
git stash branch <name> stash@{0}   # spin off a branch from the stash to resolve there
```
Leave `.git/pr-skill/` intact and stop.

---

## `pre-commit-failure`

**Symptom:** `git commit -m ...` in Step 4 exits non-zero. Output contains husky / lint-staged / vitest failure text. The commit was NOT created.

**Diagnosis:** The pre-commit gate caught a real defect: a lint error, a failing test, or a type error in the staged files. Bypassing this gate is one of the bright-line bans (see `anti-patterns.md`).

**Recipe:**
```bash
# 1. Surface the verbatim hook output to the user — do not summarize, do not paraphrase

# 2. Re-run the failing command in isolation so the user can iterate quickly.
#    The command will be in the husky output; common forms:
npx lint-staged
# or
npx vitest related --run <staged file paths>

# 3. After the user fixes the issue and re-stages, create a NEW commit (do NOT --amend
#    — the original commit was never created, so --amend would clobber the previous
#    commit on the new branch).
git add <in-scope paths>
git commit -m "$(cat <<'EOF'
<same subject>

<same body>

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

**If recipe fails:** If the failure is a pre-existing repo issue (e.g. lint error in an unrelated file caught by lint-staged scope), surface paste-ready instructions and stop. Never use `--no-verify`. Never auto-amend.

---

## `mergetree-conflict`

**Symptom:** `.git/pr-skill/mergetree.txt` produced in Step 5 contains `<<<<<<<` conflict markers. The new branch will NOT cleanly merge into `origin/main`.

**Diagnosis:** Between the time `origin/main` was fetched (Step 0/3) and the time the in-scope edit was committed (Step 4), `origin/main` moved — and the new commit overlaps with the upstream change. This is the **only allowed mid-flight prompt** in the skill.

**Recipe:**
```bash
# Show the conflict snippet to the user, then offer three choices via AskUserQuestion:
#   1. Rebase — fetch latest origin/main, rebase the branch, recheck
#   2. Push anyway — let GitHub display the conflict in the PR
#   3. Cancel — skip push, jump to Step 9 restore

# For "Rebase":
git fetch origin main
git rebase origin/main
# If rebase has its own conflicts, surface to user with paste-ready:
#   git status                  # see the conflicted files
#   <edit each conflicted file>
#   git add <files>
#   git rebase --continue
# Then re-run Step 5 merge-tree check to confirm clean.

# For "Push anyway":
# Proceed to Step 6 unchanged.

# For "Cancel":
# Jump to Step 9 restoration. Snapshot is intact.
```

**If recipe fails:** If rebase produces conflicts the user can't resolve, fall back to "Cancel" → restore. Never force-push to recover.

---

## `gh-not-authed`

**Symptom:** Preflight check #1 (`gh auth status`) exits non-zero, or `gh pr create` later fails with `HTTP 401: Bad credentials`.

**Diagnosis:** The GitHub CLI has no valid token for the host. PRs cannot be created without `gh` auth (the skill does not fall back to manual web-browser PR opens).

**Recipe:**
```bash
# Hard block. Single message to the user:
gh auth login --hostname github.com --git-protocol https --web
# Then re-invoke /pr.
```

**If recipe fails:** If `gh auth login` itself fails (e.g. corporate SSO), surface the verbatim `gh` error and stop. Do not attempt token discovery from env vars.

---

## `branch-off-blocked`

**Symptom:** Step 2 (`git checkout -b "$BRANCH" origin/main`) exits non-zero with `error: Your local changes to the following files would be overwritten by checkout: <path>`.

**Diagnosis:** The Step 1 parking phase did not stash or rename every dirty/untracked file that conflicts with `origin/main`'s tree. Most common cause: a file that's tracked-and-dirty AND also exists at the same path on `origin/main` with different content was missed by the stash filter.

**Recipe:**
```bash
# 1. Identify the offending file from git's error message (the <path> it named)

# 2. Park it explicitly with a skill-prefixed stash message
git stash push -m "pr-skill-park: branch-off-blocked recovery — <path>" -- <path>

# 3. Append the new park entry to .git/pr-skill/parked.json (so Step 9 restoration
#    knows to pop it). Use a JSON-merge or fsync-per-line append.

# 4. Retry Step 2
git checkout -b "$BRANCH" origin/main
```

**If recipe fails:** If checkout still fails after parking the named file, the working tree has more state than the skill can reason about safely. Surface to user:
```
git status -s    # see what's still dirty
git stash push -m "pr-skill-park: manual cleanup" -- <remaining files>
```
Then re-invoke `/pr`.

---

## `branch-already-exists-on-origin`

**Symptom:** Step 6 (`git push -u origin "$BRANCH"`) fails with `! [rejected] <branch> -> <branch> (fetch first)` or `error: failed to push some refs ... remote contains work that you do not have locally`.

**Diagnosis:** The derived branch name collides with a branch that already exists on `origin`. Per anti-patterns, the skill never force-pushes by itself.

**Recipe:**
```bash
# 1. Auto-suffix the branch name once and retry the push
NEW_BRANCH="${BRANCH}-2"
git branch -m "$BRANCH" "$NEW_BRANCH"
BRANCH="$NEW_BRANCH"
git push -u origin "$BRANCH"

# 2. Update parked.json / snapshot.json with the new branch name so restoration
#    finds the right ref.
```

**If recipe fails:** If the suffixed branch ALSO collides (rare — implies the user has a stale local branch with the same suffix pattern), hand the user a paste-ready force-push command and stop:
```
# Only run this if you are SURE the remote branch is yours and safe to overwrite:
git push -u origin "$BRANCH" --force-with-lease
```
The skill never executes the force-push itself.

---

## `pr-create-422-existing-pr`

**Symptom:** Step 7 (`gh pr create ...`) exits non-zero with `pull request create failed: GraphQL: A pull request already exists for <user>:<branch> (createPullRequest)` or HTTP 422.

**Diagnosis:** Preflight check #9 should normally catch this; this recipe is the last-line recovery if it slipped through (e.g. PR was opened in another session between preflight and Step 7). Per spec, `/pr` v2 always creates a NEW PR off `origin/main` — it does not update existing PRs.

**Recipe:** Surface three options via `AskUserQuestion`:
```bash
# Option A (default — preserves "always new PR" model):
#   Rename the local branch with a fresh suffix and retry create.
NEW_BRANCH="${BRANCH}-v2"
git branch -m "$BRANCH" "$NEW_BRANCH"
git push -u origin "$NEW_BRANCH"
gh pr create --title "$TITLE" --body "$BODY"

# Option B: Update existing PR instead (declined by spec for v2; surface as
#   informational and require the user to opt in explicitly):
EXISTING_PR=$(gh pr list --head "$BRANCH" --json number -q '.[0].number')
echo "Existing PR: #$EXISTING_PR"
# User runs `git push` manually if they want to add this commit to it.

# Option C: Cancel — jump to Step 9 restore.
```

**If recipe fails:** If Option A's rename + push also fails, fall back to `branch-already-exists-on-origin` recipe.

---

## `schema-without-migration`

**Symptom:** Preflight check #11 finds `server/prisma/schema.prisma` differs from `origin/main` AND no new files exist under `server/prisma/migrations/` between `origin/main` and `HEAD`.

**Diagnosis:** A schema change without an accompanying migration would break the production database on deploy. Generating the migration is out of scope for `/pr` (it's `/migrate`'s job).

**Recipe:**
```bash
# Hard block. Single message:
echo "❌ schema.prisma changed but no migration was generated."
echo ""
echo "Run /migrate to generate the migration, then re-invoke /pr."
echo ""
echo "Quick reference:"
echo "  cd server && npx prisma migrate dev --name <descriptive-name>"
```

**If recipe fails:** N/A — this is a hard block by design. The user must run `/migrate` (or generate the migration manually) before `/pr` proceeds.

---

## `in-scope-bleed`

**Symptom:** After Step 3 re-apply, `git diff --stat` (cached or working) shows files outside the declared in-scope set. Common causes: a hunk in the in-scope patch incidentally touched a sibling file via a multi-file edit, or the Edit tool was anchored on text that appears in multiple files.

**Diagnosis:** The PR is about to ship more than the user reviewed in the consolidated card. This violates the "no surprises" guarantee. Abort BEFORE push.

**Recipe:**
```bash
# 1. Surface the unexpected files to the user
git diff --stat HEAD

# 2. Abort: do NOT push, jump directly to Step 9 (restore).
#    The new branch + commit stay in the local repo (user can inspect them
#    with `git log <branch>`), but nothing reached origin.

# 3. Restoration runs as designed:
#    - checkout snapshot.branch
#    - pop stashes (LIFO)
#    - rename .pr-skill.bak files back
#    - verify HEAD == snapshot.ref
#    - rm -rf .git/pr-skill
```

**If recipe fails:** If the unexpected files are the user's intent after all (they want them in the PR), the user can re-invoke `/pr <full path list>` with the broader in-scope set explicitly. The skill itself never silently expands scope.

---

## `restoration-stash-pop-conflict`

**Symptom:** During Step 9 (after the PR has already shipped successfully), `git stash pop` of a parked stash fails with `CONFLICT (content): Merge conflict in <path>`.

**Diagnosis:** A file that was parked at Step 1 has been changed by the just-shipped commit (or by a sibling stash that already popped). LIFO order minimizes this, but it can still happen for cross-cutting parks.

**Recipe:** Per spec, **STOP** and leave `.git/pr-skill/` intact. Output a transparent message:
```bash
echo "⚠️  Restoration paused — stash-pop conflict on <path>."
echo ""
echo "Your PR shipped fine: $PR_URL"
echo "Local state is partially restored:"
echo "  ✓ checked out $ORIGINAL_BRANCH"
echo "  ✓ popped $POPPED_COUNT of $TOTAL_COUNT stashes"
echo "  ✗ stash@{0} (\"pr-skill-park: <reason>\") — conflict on <path>"
echo ""
echo "To finish manually:"
echo "    git stash pop                    # resolve conflict"
echo "    rm -rf .git/pr-skill             # purge skill state when done"
```

**If recipe fails:** N/A — by design, the skill hands off to the user. Do NOT auto-resolve, do NOT `git checkout -- <path>`, do NOT `git stash drop`.

---

## `network-failure-on-fetch-or-push`

**Symptom:** `git fetch origin main` (preflight #3) or `git push -u origin "$BRANCH"` (Step 6) fails with `Could not resolve host`, `Connection refused`, `SSL_ERROR_SYSCALL`, `early EOF`, or similar transport-level error.

**Diagnosis:** Transient network issue (VPN drop, DNS hiccup, GitHub partial outage) or persistent connectivity loss.

**Recipe:**
```bash
# 1. Wait 2 seconds and retry once
sleep 2
git fetch origin main    # or: git push -u origin "$BRANCH"

# 2. If the retry succeeds, proceed normally
# 3. If the retry also fails, hard block with paste-ready re-invocation hint
```

**If recipe fails after one retry:** Hard block. Surface to user:
```
❌ Network failure: <verbatim git error>
Check your connection (gh status, ping github.com), then re-invoke /pr.
```
Leave `.git/pr-skill/` intact. If the failure happened at Step 6 (push), the local commit + branch survive — re-invoking `/pr` will pick up via the resumability flow.

---

## `fresh-session-no-conversational-context`

**Symptom:** Skill invoked as bare `/pr` (no path args) AND the in-conversation tool history shows zero `Edit` or `Write` tool calls. The in-scope set is undefined.

**Diagnosis:** The skill's "no surprises" contract requires a known in-scope file set. Falling back to "all dirty files" would re-introduce the very surprise we eliminated. Per anti-patterns, inferring scope from `git status` alone is banned.

**Recipe:** Hard block. Single message:
```
❌ Cannot infer in-scope files: this is a fresh session with no edits, and you
   didn't pass paths after /pr.

Choose one:
  1. Tell me which files you want in the PR:
        /pr <path1> <path2> ...
  2. Make at least one edit in this session, then re-invoke /pr.
```

**If recipe fails:** N/A — this is a hard block by design. The user must supply scope before `/pr` will proceed.
