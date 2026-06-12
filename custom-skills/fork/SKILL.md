---
name: fork
description: Use when the user wants to start a parallel task in a fresh terminal tab without disturbing other running Claude sessions — phrases like "fork off for X", "spin up a parallel session for Y", "set up a worktree for ...", or `/fork <slug>`. Run this in a NEW terminal tab the user has already opened and started `claude` in; the skill switches THIS session into a new branch via a git worktree. Do not use for one-off side questions that belong in the current session.
user-invocable: true
argument-hint: "<task-name> [one-line goal]"
---

# Fork

## Overview

Provision a fully isolated `.claude/worktrees/<task>` checkout — new branch, unique dev-server port, copied `.env` files, background install — and switch the **current Claude session** into it. Designed to run from a fresh `claude` invocation the user has already started in a new terminal tab. Other Claude tabs/sessions on this repo are not touched: they keep their working tree, their branch, their port, and their build cache.

**How the user runs this:**
1. Open a new terminal tab.
2. `cd` into the project, run `claude`.
3. Type `/fork <slug>` (or invoke this skill).
4. From here on, this tab works on the new branch in its isolated worktree. Any other Claude sessions in other tabs continue undisturbed.

**Core principle:** the collision *is* the signal. Every preflight that trips is protecting two sessions from corrupting each other's work. Never `--force` past one.

## When to Use

Triggers:
- "fork off a session for Y"
- "spin up a parallel branch for ..."
- "set up a worktree for ..."
- "I just opened a new tab — fork <slug>"
- explicit `/fork <slug>`

When NOT to use:
- The user is in the middle of work in this tab and wants to *park* it — that's the wrong direction; this skill assumes the current session is fresh and is *becoming* the fork. If they're trying to keep both this work and a parallel task alive in two tabs, ask them to start a new tab + `claude` first, then run the skill there.
- The current session is already inside a worktree (the skill will refuse — see below).
- Side questions that fit in the current session — just answer them.
- Fixes under ~5 minutes — not worth a worktree.
- Mid-commit or mid-merge in the current tree — finish or stash first.

## Quick Reference

| Step | Action | Key output |
|---|---|---|
| 1 | Capture `<task-name>` and one-line goal | Short kebab-case slug (`dialer-polish`) |
| 2 | Run `scripts/fork.sh <task-name>` | `KEY=VALUE` lines on stdout |
| 3 | `cd` this Bash session into `WORKTREE_DIR` | All future shell commands run in the fork |
| 4 | Render `assets/FORK_CONTEXT.template.md` → `<WORKTREE_DIR>/FORK_CONTEXT.md` | Record of intent for this worktree |
| 5 | Print the switched-in note | User knows the session is now on the fork |

Script output keys to parse: `TASK_NAME`, `BRANCH`, `PARENT_BRANCH`, `PARENT_SHA`, `WORKTREE_DIR`, `PORT`, `COPIED_ENV`, `SHARED_BACKENDS`, `DIRTY_FILES`, `PKG_MANAGER`, `INSTALL_PID`, `INSTALL_LOG`.

## Workflow

### 1 — Capture intent (one question at most)

Derive everything you can from the conversation. Ask only what you cannot infer.

Needed:
- **task-name** — kebab-case slug for worktree dir and branch. If the invocation contains one, use it. Otherwise ask once: *"Short slug for this task?"*
- **one-line goal** — usually implicit in the user's message; ask only if truly ambiguous.

Auto-derive (never ask):
- branch → `fork/<task-name>`
- parent branch → `git branch --show-current`
- recently touched files → `git diff --name-only HEAD~3 HEAD` + `git status --porcelain`

### 2 — Run the script

```bash
bash .claude/skills/fork/scripts/fork.sh "<task-name>"
```

The script is atomic with rollback: any failure after worktree creation removes the worktree and branch before exiting non-zero. You will never see a partial state.

What it does:
- Refuses if the current shell is already inside a linked worktree (prevents nested forks). The error names the main checkout — re-run from there.
- Allocates a free port in 5174–5220.
- Copies any of `.env`, `.env.local`, `.env.development`, `.env.development.local` that exist in the parent.
- **Writes the `PORT`/`VITE_PORT` override into `.env.development.local`** (the file Vite and Next.js load LAST in dev mode, so it wins over copied parent values). An older version of this script wrote to `.env.worktree`, which no build tool reads — the fork would inherit the parent's port and collide. That bug is fixed.
- Detects the package manager from the lockfile (`pnpm-lock.yaml` → pnpm, `yarn.lock` → yarn, `bun.lock`/`bun.lockb` → bun, `package-lock.json` → npm, fallback npm). Skips install entirely if there's no `package.json`.
- Drops a `.fork.meta` file in the worktree as a human-readable marker (not loaded by any tooling).

On non-zero exit: surface the stderr line verbatim and stop. Do not mutate the name or retry. See **Preflight Failures** below.

### 3 — Switch this session into the worktree

After the script succeeds, run a single Bash call to move the current shell into the worktree:

```bash
cd "<WORKTREE_DIR>"
```

Bash CWD persists across tool calls in this Claude session, so every subsequent shell command (git, pnpm/yarn/bun/npm, tests, dev server) will run in the fork.

**Critical for file-editing tools:** Read, Edit, Write, Grep, Glob and the other file tools take absolute paths and DO NOT honor shell CWD. From this point in the session forward, anchor every file path on `<WORKTREE_DIR>`. The session's "primary working directory" stays whatever the user launched `claude` in — that does not change at runtime — so use absolute paths to avoid editing files in the parent checkout by mistake.

This is the move that makes the skill actually do its job: the *same tab the user is sitting in* is now working on the new branch, and other tabs/sessions on the repo are untouched.

### 4 — Write the handoff file

Read `assets/FORK_CONTEXT.template.md`, substitute the placeholders, write to `<WORKTREE_DIR>/FORK_CONTEXT.md`. This is now a record of intent for the worktree (useful if the user closes and reopens `claude` here later), not a cold-start handoff between two sessions.

Placeholder sources:

| Placeholder | Source |
|---|---|
| `{{TASK_NAME}}`, `{{BRANCH}}`, `{{PARENT_BRANCH}}`, `{{PARENT_SHA}}`, `{{PORT}}` | Script output |
| `{{ISO_TIMESTAMP}}` | Current UTC time |
| `{{GOAL_EXPANDED}}` | User's one-line goal, expanded to 2–3 sentences if you have enough context |
| `{{RECENT_FILES_WITH_NOTES}}` | Bulleted list with one-line "why it matters" per file; omit the section entirely if no files |
| `{{SHARED_BACKENDS_BLOCK}}` | **Only include when `SHARED_BACKENDS=yes`.** Name the detected env keys (DATABASE_URL, STRIPE_SECRET_KEY, ELEVENLABS_API_KEY, …) and list operations to avoid: seeds, migrations, webhook tests, destructive fixtures, deploys. Otherwise remove the section heading and placeholder entirely. |

Skip the file entirely if there's nothing material to record beyond goal + branch — pad-free or skipped is better than ceremonial.

### 5 — Print the switched-in note

Always print this header — and re-print the absolute worktree path so it stays anchored in the visible scroll, since file tools need it on every call:

```
🅿️  Forked in place. This tab is now on <TASK_NAME>.

  branch:    <BRANCH>  (off <PARENT_BRANCH> @ <PARENT_SHA>)
  worktree:  <WORKTREE_DIR>          ← all file edits MUST be absolute under this path
  port:      <PORT>  (PORT/VITE_PORT in .env.development.local)
  install:   <PKG_MANAGER> install running in background (pid <INSTALL_PID>, log <INSTALL_LOG>)
              tail with:  tail -f <INSTALL_LOG>
  env:       <COPIED_ENV, or "none — worktree has no env">
```

Adjust the `install:` line based on what the script returned:
- `PKG_MANAGER` is set and `INSTALL_PID` is set → show the running install line.
- `PKG_MANAGER` is empty → replace with `install:    skipped (no package.json)`.

Conditional warnings — only when triggered:
- `SHARED_BACKENDS=yes` → `⚠  Shared backends detected — see FORK_CONTEXT.md.`
- `DIRTY_FILES > 0` → `⚠  Parent tree has <N> uncommitted file(s); they stayed in the parent worktree, not this one.`

Close with:
```
Other Claude tabs on this repo are untouched. Continue here.
```

## Preflight Failures

Speak plainly. The collision is information, not noise.

| Stderr line | What to say |
|---|---|
| `already inside a worktree at <path>` | This tab is already inside an existing worktree. The script printed the main checkout path — relaunch `claude` there if you want to start a new fork from clean state. |
| `worktree path already exists` | A worktree named `<task>` already lives at `<path>`. Pick a new slug, or should I `git worktree remove <path>` first? |
| `branch already exists` | Branch `fork/<task>` already exists. Pick a new slug, or delete the old branch? |
| `branch already checked out in another worktree` | That branch is live at `<path>` (from `git worktree list`). Reuse that worktree or pick a new slug? |
| `no free port in 5174-5220` | All fork ports busy — leaked dev servers likely. `lsof -i :5174-5220` to find and kill them, then retry. |
| `not inside a git repo` | Not in a git repo. `cd` to the project root first. |

Never `--force` or silently retry with a mutated name. Ask the user which recovery path they want.

## Common Mistakes

- **Forgetting step 3 (`cd` into the worktree).** Without it the session keeps running shell commands in the parent checkout — branch context drifts and the whole point of the skill is lost.
- **Using relative paths after step 3.** Bash CWD changes; the file-editing tools' working directory does not. Always use absolute `<WORKTREE_DIR>/...` paths for Read/Edit/Write/Grep/Glob from step 3 onward.
- **Asking too many up-front questions.** The invocation usually already contains the slug and goal. Read the message before asking anything.
- **Spawning a new terminal tab.** This skill no longer drives terminals. The user opens the tab and starts `claude` *before* invoking the skill — that's the contract. If you find yourself reaching for `osascript` or `open warp://...`, stop.
- **Retrying with a mutated slug on a collision.** A collision means real state exists elsewhere. Confirm cleanup with the user; don't dodge the signal.
- **Forking for tiny tasks.** Each fork costs a worktree directory and (usually) a fresh dependency install. Pay that only for substantive parallel work.

## Deliberate Non-Goals

- Does not open or drive a new terminal tab. The user provides the tab; this skill provisions the branch the tab works on.
- Does not auto-start `pnpm dev`/`next dev`/etc. — zombie-server risk if port detection ever misfires.
- Does not auto-stash uncommitted parent changes — too magical; one wrong call eats work.
- Does not spin up a separate database. Shared-backend hazards are *warned*, not fixed.
- Does not retry on preflight failure — failures are safety, not friction.
- Does not allow nesting a fork inside an existing worktree — refuses with the path of the main checkout.

Ask before adding any of these.
