# Anti-patterns

These are bright-line bans. Each entry includes WHY so you can reason about edge cases. If you find yourself wanting to do one of these, STOP — the recovery is in [`recovery-recipes.md`](./recovery-recipes.md), not in violating these rules.

The bans exist because the `/pr` skill's contract is "no surprises, no destruction." Every entry below describes a way to silently destroy or alter user state. The correct alternative is always either (a) park, not destroy, or (b) hand the user a paste-ready command to run themselves.

---

## `--no-verify` on commit or push

**Why banned:** The husky pre-commit gate (lint-staged + vitest related) is the only automatic verification the skill runs on the user's code. Bypassing it ships untested or broken code under the user's name. Any "but the lint error is in someone else's code" rationalization is wrong — that's exactly what `recovery-recipes.md#pre-commit-failure` exists to surface and let the user decide.

**Correct alternative:** Run [`pre-commit-failure`](./recovery-recipes.md#pre-commit-failure) recipe: surface verbatim hook output, point the user at the failing command, let them fix it and create a NEW commit. Never amend, never bypass.

---

## `git restore <path>` on files not modified in this conversation

**Why banned:** `git restore` silently overwrites the working copy with the index (or with `origin/main` content under `--source`). If the user modified that file in a previous Claude session, in their editor, or via another tool, the change is gone — and there's no undo. The skill cannot tell from `git status` alone whether a dirty file is "leftover from earlier" or "the user's in-progress work."

**Correct alternative:** Park out-of-scope dirty tracked files via `git stash push -m "pr-skill-park: <reason>" -- <path>` (Step 1 of execution). Stash is reversible; restore is not. The narrow exception — restoring a file the skill itself just edited as part of in-scope re-apply, e.g. peek-then-undo around `git apply --check` — is the only allowed `git restore` use, and it's bracketed in the same step that called it.

---

## `rm <path>` on untracked files not created by the skill

**Why banned:** Untracked files are by definition unrecorded — once `rm`'d, there is no git ref to recover from. They might be the user's WIP scratch file, a generated artifact they're inspecting, or an experimental config. The skill has no way to know.

**Correct alternative:** Rename out-of-scope untracked files to `<path>.pr-skill.bak` (Step 1 of execution). The rename is recorded in `parked.json` and reversed in Step 9. The user can `mv <path>.pr-skill.bak <path>` themselves at any time if they want it back early.

---

## `git reset --hard <ref>`

**Why banned:** Discards every uncommitted change in the working tree AND every staged change AND moves HEAD — three destructive operations in one. Used as a "clean slate" reflex, it is the single most common way to silently destroy user work. There is no undo.

**Correct alternative:** Snapshot + park + restore. The skill's snapshot/parked manifest design gives the same "return to clean state" outcome via reversible operations. If a step fails partway, the recipes route to restoration, not to `--hard`.

---

## `git checkout -- <file>` to discard "leftover" changes

**Why banned:** Identical to `git restore` from the safety angle — silently overwrites the working copy from the index. The phrasing "leftover" is the tell: it means the skill couldn't account for the change, which means it might be the user's in-progress work.

**Correct alternative:** If the change is out-of-scope, stash it. If the change is in-scope, commit it. There is no third option that involves discarding it without the user's explicit OK.

---

## `git clean -fd` (or any `git clean`)

**Why banned:** Deletes untracked files and directories with no undo. Catastrophic against unstaged work, scratch directories, or generated artifacts the user is mid-investigation on. `-fd` is especially dangerous — it removes whole directory trees including nested untracked content.

**Correct alternative:** Rename out-of-scope untracked items to `.pr-skill.bak` (parked). If the skill needs working space, use `.git/pr-skill/` (which it owns) or write to `/tmp`. Never reach into the user's tree to "tidy up."

---

## `git stash drop` on stashes the skill didn't create

**Why banned:** A stash is a snapshot of work the user explicitly asked git to remember. Dropping someone else's stash silently destroys that work. The skill's own stashes are identifiable by the `pr-skill-park:` message prefix; anything else belongs to the user (or another tool).

**Correct alternative:** Only `git stash drop` entries whose message matches `pr-skill-park:`. When listing stashes for restoration, filter by that prefix. If a recovery recipe needs to identify the right stash, grep for `pr-skill-park:` first.

---

## `git push --force` / `--force-with-lease`

**Why banned:** Force-push rewrites history on the remote, silently overwriting commits other collaborators (or the user themselves from another machine) may have based work on. The skill never has enough context to be sure that's safe.

**Correct alternative:** When a recipe (e.g. [`branch-already-exists-on-origin`](./recovery-recipes.md#branch-already-exists-on-origin)) determines force is the right move, the skill hands the user a paste-ready force command for them to run. The user — not the skill — decides to force-push. The skill's own pushes are always plain `git push -u origin <new-branch>` against a freshly created branch name.

---

## `git add .` / `git add -A` / `git commit -a`

**Why banned:** All three stage changes by directory walk, not by explicit path list. They will sweep up out-of-scope dirty files, untracked junk, editor temp files, accidentally-checked-in `.env` fragments, and anything else the in-scope set didn't name. This is the exact mechanism by which "PR scope bleeds" happen.

**Correct alternative:** Always `git add <explicit in-scope path 1> <explicit in-scope path 2> ...`. The in-scope set is resolved during preflight (in-scope detection). Pass that list verbatim to `git add` and to the commit's path filter.

---

## Auto-amend after pre-commit failure

**Why banned:** When pre-commit fails, the commit was NEVER created — git aborts before recording anything. So `git commit --amend` would modify the PREVIOUS commit on the new branch (or the parent, if no prior skill commit exists), silently rewriting unrelated history. Even when there is no prior commit on the branch, amending is the wrong reflex: it hides the fix from the commit log instead of recording it as a clean retry.

**Correct alternative:** Per [`pre-commit-failure`](./recovery-recipes.md#pre-commit-failure) recipe: surface the hook output, let the user fix the underlying issue, re-stage the in-scope paths, and create a NEW commit (same subject + body). Never `--amend`.

---

## Editing `snapshot.json` to make verification pass

**Why banned:** `snapshot.json` is the trusted record of pre-invocation state. Step 9's final check (`git rev-parse HEAD == snapshot.ref`) is the skill's safety interlock — if HEAD doesn't match the snapshot, something went wrong during restoration and the skill stops. Editing `snapshot.json` to silence that check defeats the entire restoration contract.

**Correct alternative:** If verification fails legitimately, follow [`restoration-stash-pop-conflict`](./recovery-recipes.md#restoration-stash-pop-conflict): stop, leave `.git/pr-skill/` intact, surface a transparent message to the user. The user resolves manually and runs `rm -rf .git/pr-skill` when done. The snapshot is read-only after Step 0.

---

## Inferring in-scope files from `git status` alone

**Why banned:** `git status` shows everything dirty in the tree — including files the user hasn't touched in this session, files modified by another tool, files left over from a previous abandoned task. Treating that union as "in-scope" reintroduces the surprise PR contents the v2 design exists to eliminate.

**Correct alternative:** Always require either (a) explicit args (`/pr <path1> <path2>`) or (b) a conversational signal (files edited in this Claude session via `Edit` or `Write`). Neither present → hard block via [`fresh-session-no-conversational-context`](./recovery-recipes.md#fresh-session-no-conversational-context). The "in-scope detection" section of `preflight-checklist.md` is the canonical source.

---

## Skipping the merge-tree check

**Why banned:** Without Step 5's merge-tree check, the skill can open a PR that GitHub immediately marks "this branch has conflicts that must be resolved." That's the embarrassing outcome the v2 design names explicitly. The check costs ~50ms — there is no rationalization for skipping it.

**Correct alternative:** Always run Step 5 between commit and push. Capture output to `.git/pr-skill/mergetree.txt`. If `<<<<<<<` appears, route to [`mergetree-conflict`](./recovery-recipes.md#mergetree-conflict) — the only allowed mid-flight prompt. If clean, proceed silently to push.

---

## `gh pr create --fill`

**Why banned:** `--fill` auto-populates PR title and body from the most recent commit's subject + body verbatim. That bypasses the structured PR body template (Summary / Test plan / Co-author trailer) the spec mandates. It also produces inconsistent PR descriptions because commit messages are written for git history, not for human reviewer scanning.

**Correct alternative:** Always pass `--title "$TITLE"` and `--body "$(cat <<'EOF' ... EOF)"` explicitly per Step 7 of the execution algorithm. Title comes from the commit subject; body is the structured template (Summary bullets derived from commit body, Test plan checklist, Co-Authored-By trailer, Generated-with footer).

---

## Touching `node_modules/`, `.next/`, build artifacts

**Why banned:** Build artifacts and dependency directories are large, machine-generated, and reproducible. Including them in a PR creates a massive diff, defeats reviewer scanning, and can introduce environment-specific contamination (different Node versions, OS-specific binaries). They are universally `.gitignore`d for a reason.

**Correct alternative:** The in-scope set is always the user-authored source the user is shipping. If `git status` reports changes inside `node_modules/`, `.next/`, `dist/`, `build/`, `coverage/`, or similar — ignore them silently (they should be gitignored already). If they're somehow tracked, surface that as a repo hygiene issue to the user but never include them in the PR commit.
