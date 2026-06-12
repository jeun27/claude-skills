#!/bin/bash
set -e

# Claude Skills Setup Script
# This installs ALL of Bryan's custom, public, and agent skills globally
# Run once: bash ~/claude-skills-repo/install.sh

echo ""
echo "🚀 Claude Code Skills Installation"
echo "==================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create skill directories if they don't exist
mkdir -p ~/.claude/skills
mkdir -p ~/.agents/skills

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Install gstack (primary public skills framework)
echo -e "${BLUE}→${NC} Installing gstack (main public skills framework)..."
if [ -d "$HOME/.claude/skills/gstack" ]; then
  echo -e "${GREEN}✓${NC} gstack already installed"
else
  git clone --depth 1 https://github.com/garrytan/gstack.git "$HOME/.claude/skills/gstack"
  echo -e "${GREEN}✓${NC} gstack installed"
fi

# Install public skills (160+)
echo ""
echo -e "${BLUE}→${NC} Installing 160+ public skills..."
if [ -d "$SCRIPT_DIR/public-skills" ]; then
  cp -r "$SCRIPT_DIR/public-skills"/* ~/.claude/skills/
  echo -e "${GREEN}✓${NC} Public skills installed"
else
  echo -e "${YELLOW}⚠${NC} No public-skills directory found"
fi

# Install agent skills (127)
echo ""
echo -e "${BLUE}→${NC} Installing 127 agent/design skills..."
if [ -d "$SCRIPT_DIR/agents-skills" ]; then
  cp -r "$SCRIPT_DIR/agents-skills"/* ~/.agents/skills/
  echo -e "${GREEN}✓${NC} Agent skills installed"
else
  echo -e "${YELLOW}⚠${NC} No agents-skills directory found"
fi

# Count total
TOTAL_CLAUDE=$(ls -d ~/.claude/skills/*/ 2>/dev/null | wc -l)
TOTAL_AGENTS=$(ls -d ~/.agents/skills/*/ 2>/dev/null | wc -l)

# Verify installation
echo ""
echo -e "${GREEN}✅ Installation Complete!${NC}"
echo ""
echo "Skills installed:"
echo "  • ~/.claude/skills/ ($TOTAL_CLAUDE skills)"
echo "  • ~/.agents/skills/ ($TOTAL_AGENTS skills)"
echo ""
echo "Next steps:"
echo "  1. Restart Claude Code"
echo "  2. Try using a skill: /agent-teams, /pr, /graphify, /qa, /ship"
echo ""
echo "For help: open $SCRIPT_DIR/README.md"
echo ""
