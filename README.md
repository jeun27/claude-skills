> **Public.** Anyone can install these. Start with the `/jeun` review chain below.

## The /jeun chain (start here)

Bryan's build-and-review workflow, in `public-skills/`:

| Skill | What it does |
|---|---|
| `/jeun` | Full pre-ship review: codex second opinion + engineering pass + code review, every finding checked against the code, confirmed bugs fixed |
| `/jeunp` | Plan a feature, run the plan through `/jeun`, hand off to a build session |
| `/jeuni` | Build a plan, then run it through `/jeun` |
| `/jeunr` | Split a big plan into parallel sessions |
| `/jeunc` | Check the finished build against every item in the plan |
| `/babysit` | Run the whole chain on its own, plan to merged |
| `/fable-mode` | The careful five-step working style the others rely on |
| `/round-table` | Several agents debate a hard decision and vote |
| `/session-handoff` | Clean end-of-session summary for the next session |

Install just these:

```bash
git clone https://github.com/jeun27/claude-skills.git ~/claude-skills
cd ~/claude-skills/public-skills
cp -rn jeun jeunp jeuni jeunr jeunc babysit fable-mode round-table session-handoff ~/.claude/skills/
```

Then restart Claude Code. `/jeun` uses the `codex` CLI for its second opinion if you have it, and skips that part if not. Some checks in `/jeun` are written for Bryan's FlowHighLevel repo and simply won't apply elsewhere.

# Claude Code Skills Repository

This repository contains all of Bryan's Claude Code skills for the FlowAgentOS project — both custom-built and curated public ones. Use this to sync skills across your team.

## What's Inside

### 🔵 Claude Skills (160+)
**Public skills** in `public-skills/` directory:
- **Custom project skills**: agent-teams, fork, pr
- **Design & editing**: graphify, distill, clarify, polish, critique, extract
- **Development**: backend-patterns, frontend-design, golang-patterns, python-patterns, java-coding-standards, rust-patterns, kotlin-patterns, laravel-patterns, django-patterns, springboot-patterns
- **Testing & QA**: e2e-testing, tdd-workflow, django-tdd, springboot-tdd, laravel-tdd, pytest-patterns
- **Workflow tools**: verify-before-push, daily-briefing, investigate, learn
- **Browser & automation**: browser-use-cli, browser-use-cloud, browser-use-open-source, browser-use-remote
- **Plus 100+ more** language-specific patterns, MCP servers, database patterns, etc.

**Also includes**: gstack (main public skills framework) — installed from GitHub

### 🟠 Agent Skills (127)
**Design system & editing skills** in `agents-skills/` directory:
- **Text editing**: adapt, animate, arrange, bolder, clarify, colorize, critique, delight, distill, extract, harden, normalize, onboard, optimize, overdrive, polish, quieter, teach-impeccable, typeset, ui-ux-pro-max
- **Development workflows**: agent-sort, agent-introspection-debugging, ai-regression-testing, council, ruthless-mentor, skill-stocktake, taste-skill, strategic-compact, verification-loop
- **Source command tools**: 40+ specialized CLI commands for code review, builds, testing, refactoring, etc.
- **And more** specialized development automation tools

## Quick Start

### First-Time Setup

1. Clone the repo and run the installer:
   ```bash
   git clone https://github.com/jeun27/claude-skills.git ~/claude-skills-repo
   bash ~/claude-skills-repo/install.sh
   ```

   This will:
   - Create `~/.claude/skills/` directory
   - Install all custom skills (agent-teams, fork, pr, etc.)
   - Install all curated public skills
   - Clone gstack (the main public skills framework)

2. **Verify installation**:
   ```bash
   ls -la ~/.claude/skills/
   # You should see: agent-teams, fork, pr, gstack, and 50+ skills
   ```

3. **Restart Claude Code** — skills are loaded at startup

### For Collaborators

If Bryan shared this repo with you:

1. The repo is public, so no invite is needed.

2. Run setup once:
   ```bash
   git clone https://github.com/jeun27/claude-skills.git ~/claude-skills-temp
   bash ~/claude-skills-temp/install.sh
   ```

3. You're done! All skills are now available globally in Claude Code.

## Usage

Once installed, invoke skills with `/skill-name` in Claude Code:

```
/agent-teams           # Multi-agent orchestration
/fork                  # Repository workflows
/pr                    # Pull request guidance
/backend-patterns      # Backend design patterns
/frontend-design       # Frontend design system
/browser-use-cli       # Browser automation (CLI)
/coding-standards      # Coding style guidelines
/python-patterns       # Python design patterns
... and 50+ more
```

## Directory Structure

```
.
├── install.sh                    # Setup script (run once)
├── README.md                     # This file
├── custom-skills/
│   ├── agent-teams/              # FHL-specific: multi-agent workflows
│   ├── fork/                      # FHL-specific: repo context preservation
│   └── pr/                        # FHL-specific: PR guidance & checklists
└── public-skills/
    ├── backend-patterns/
    ├── browser-use-cli/
    ├── frontend-design/
    ├── coding-standards/
    ├── python-patterns/
    └── ... (20+ more)
```

## Special Notes

- **gstack** is installed from GitHub (the primary public skills framework)
- Skills from `~/.agents/` are NOT included; Bryan only shares the modern `~/.claude/skills/` structure
- Each skill folder must contain a `SKILL.md` file to be recognized
- Skills are loaded globally for all Claude Code projects

## Updating Skills

To get the latest versions:

```bash
# Pull latest from this repo
cd ~/claude-skills-temp
git pull

# Reinstall
bash ~/claude-skills-temp/install.sh
```

## Troubleshooting

**Skills don't appear after setup?**
1. Verify `~/.claude/skills/` directory exists: `ls ~/.claude/skills`
2. Restart Claude Code
3. Check that each skill folder has a `SKILL.md` file
4. Re-run install.sh

**Getting "skill not found"?**
- Make sure the skill name is lowercase and matches the folder name
- Check spelling: `/agent-teams` not `/agent_teams`

---

**Created for the FlowAgentOS team.** 
Repository: https://github.com/jeun27/claude-skills (public)
Last updated: December 2026.
