# Fork context — {{TASK_NAME}}

**Created:** {{ISO_TIMESTAMP}}
**Branch:** {{BRANCH}} (forked from {{PARENT_BRANCH}} @ {{PARENT_SHA}})
**Dev server port:** {{PORT}} (PORT and VITE_PORT set in `.env.worktree`)

## Goal
{{GOAL_EXPANDED}}

## Files to anchor on
{{RECENT_FILES_WITH_NOTES}}

## Shared services — DO NOT collide
{{SHARED_BACKENDS_BLOCK}}

## Notes
- `pnpm install` ran in the background at fork time; tail `.fork-install.log` if anything looks off.
- `pnpm dev` binds to port {{PORT}} via `.env.worktree`.
- When done, merge back into `{{PARENT_BRANCH}}` or open a PR from `{{BRANCH}}`.
- Other Claude tabs on this repo were not touched by this fork.
