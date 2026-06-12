# Returning after an unattended agent-team run

Procedure for assessing state and deciding what to do when you come back to the keyboard.

## In order, do these:

### 1. Read the progress digest first

Open the plan file the team worked from — `docs/superpowers/plans/<YYYY-MM-DD>-<slug>-<hash>.md`. Scroll to the **Progress digest** section at the bottom. Look for the status flag:

| Flag                | What it means                                                                  | Your move                                                |
| ------------------- | ------------------------------------------------------------------------------ | -------------------------------------------------------- |
| ✅ done              | All planned tasks complete + verified                                          | Skip to step 4 (review the diff and ship)                |
| ⚠️ partial           | Lead chose to stop at a checkpoint with reason written                         | Read the open questions, decide whether to resume       |
| ⚠️ rate-limited      | Hit Anthropic rate limit; stopped cleanly                                      | Wait out the limit window, then resume                  |
| ❌ blocked           | Hard-blocked by a decision the team couldn't make autonomously                 | Read the question, answer it, resume or redirect         |
| (no digest written) | The lead didn't write one — likely crashed or hit context limit                | Step 2 — assess from git state                          |

### 2. Check git state

```bash
git status
git log --oneline main..HEAD          # commits on the team's branch
git diff main...HEAD --stat            # files changed, by file
```

What you're looking for:
- **Branch name** should be `agent-team/<plan-slug>` if the team followed protocol
- **Commit prefixes** should be `[backend] …`, `[portal] …`, `[e2e] …` etc.
- **Working tree** should be clean. Uncommitted changes mean a teammate didn't finish a task or the run crashed mid-edit
- **Tests / lint / typecheck** should pass — if the TaskCompleted hook was wired, every commit is a green checkpoint

### 3. Check for in-flight teammates

If you ran in-process mode and just walked back to the terminal, the team may still be running:

```
Shift+Down            # cycle through teammates; see what each is doing
Ctrl+T                # toggle the shared task list — pending vs. in-progress vs. complete
```

If teammates are still running and you want to keep going, you have three options:
- **Let them finish** — message the lead "status?" and wait for the digest
- **Pause cleanly** — message the lead "wrap up: write the digest and clean up the team"
- **Hard stop** — `Ctrl+C` the lead session (loses in-flight task state — only do this if you're going to revert)

If `/resume`-ing a session, **note the known limitation**: in-process teammates do NOT come back. The lead will reference teammates that don't exist. Tell it to spawn replacements with the same roles, pointing at the same plan file.

### 4. Decide: keep / amend / revert

**Keep** (the run succeeded):
```bash
# Open a PR if the lead didn't already
gh pr create --title "[agent-team] <plan slug>" --body-file docs/superpowers/plans/<plan>.md

# Or merge directly to your working branch if no PR is needed
git checkout <your-branch>
git merge --no-ff agent-team/<plan-slug>
```

**Amend** (mostly good, needs polish):
- Cherry-pick the good commits onto your branch and discard the rest
- Or check out the team's branch and add cleanup commits before merging
- The plan file's "what shipped" section tells you which commits are which

**Revert** (the run went wrong):
```bash
# You're on your original branch (the team made its own); the team's branch is leftover
git branch -D agent-team/<plan-slug>          # discards the team's work entirely
```

Or, if you started from the team's branch (you forgot to `git switch` before kicking off):
```bash
git reset --hard origin/<your-branch>          # nukes the team's commits from your branch
```

`git reset --hard` is destructive — confirm with `git reflog` first that you have a fallback.

### 5. Always: read the LEAD.md self-anchor file

`docs/superpowers/plans/<plan>.LEAD.md` is the lead's own self-instruction file. If the lead ignored it (e.g. started coding instead of delegating), you'll see the divergence between what the LEAD.md says and what actually shipped. That's a signal to update the skill or the spawn template — root-cause it before the next unattended run.

## Common return scenarios

**"I came back and nothing happened."**
- Check `Shift+Down` — the lead may be sitting at a permission prompt
- Check the plan file — was Phase 1 even completed?
- If the plan file exists but has no progress digest, the team probably crashed; check git state for partial commits

**"I came back to a tangled working tree."**
- Either the team didn't follow the per-task commit discipline, or hooks weren't wired
- `git status` to see what's staged vs. unstaged
- Decide: keep changes (commit yourself) or `git restore .` (lose them)
- File this as a skill bug — the next run should commit per task

**"The lead wrote the digest but the work doesn't match."**
- The lead lied or got confused. Trust `git log` over the digest.
- Re-read every commit; the digest is summary, code is truth.

**"Tests are failing on the team's branch."**
- If hooks were wired, this shouldn't happen — every commit was supposedly green
- If hooks weren't wired, expected. Decide: fix or revert.
- File this: hooks wiring needs to be a hard prerequisite, not a soft recommendation.

## When the lead crashed but teammates are still running

Rare but real. Symptoms: you `Shift+Down` and one or more teammates respond, but the lead session is dead (Ctrl+C'd, OOM'd, hit context limit). The teammates have no coordinator.

### 1. Read the running teammates' last messages first
Cycle with `Shift+Down`. Each teammate's last status is your snapshot of where they were when the lead disappeared.

### 2. Check the plan file
Open the plan file and look at:
- Which tasks are still `[ ]` (unchecked).
- Whether the teammates that responded match the roles in the roster.
- Whether the teammate-idle hook is wired (if yes, idle teammates will be re-engaging on the unchecked tasks already).

### 3. Decide: adopt or shut down

**Adopt the team yourself** (you become the lead):
1. Read `<plan>.LEAD.md` — that's the lead's job description.
2. Read the rest of the plan file in full.
3. Take over coordination from the existing Claude Code session you've returned to. Your messages now route as lead messages.
4. Continue from the last unchecked task.

**Shut down cleanly**:
1. Message each running teammate individually:
   ```
   Lead crashed. Wrap up: write your task's current state to the shared task list, do not start a new task, then idle.
   ```
2. Wait for each to respond.
3. Run cleanup: `bash .claude/skills/agent-teams/hooks/cleanup.sh`.
4. Decide keep/amend/revert per step 4 above.

### 4. Always: file the crash as a skill issue

A crashed lead is a skill bug. Note in the plan file's "Open questions" section: what the lead was doing when it crashed (last task, last command), how many teammates were live, whether `<plan>.LEAD.md` had been re-read recently. The next skill update should harden against the failure mode.

## When to update the skill after a return

If anything in this run surprised you in a bad way (lead behavior, teammate output, missing guardrails), open `.claude/skills/agent-teams/SKILL.md` and patch it. The skill evolves with each run — that's how it gets sharper.
