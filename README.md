# Claude Code Skills Repository

This repository contains all of Bryan's Claude Code skills for the FlowAgentOS project — both custom-built and curated public ones. Use this to sync skills across your team.

## What's Inside

### Custom Skills (FHL-specific)
- **agent-teams** — Multi-agent workflow orchestration templates
- **fork** — Repository forking and context preservation  
- **pr** — Pull request best practices and workflows

### Public Skills (curated collection)
The `public-skills/` directory contains a curated set of frequently-used public skills. Additionally, **gstack** (the main public skills framework) is installed separately — see installation below.

## Quick Start

### First-Time Setup

1. **Make sure the repo is private on GitHub**, then:
   ```bash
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

1. Ask Bryan to add you as a collaborator on GitHub (if private)

2. Run setup once:
   ```bash
   git clone https://github.com/YOUR_USERNAME/claude-skills.git ~/claude-skills-temp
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
Repository: https://github.com/YOUR_USERNAME/claude-skills (PRIVATE)
Last updated: June 2026.
