#!/bin/bash
set -e

# Claude Skills Setup Script
# This installs all of Bryan's custom and public Claude Code skills globally
# Run once: bash ~/claude-skills-repo/install.sh

echo ""
echo "🚀 Claude Code Skills Installation"
echo "==================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create ~/.claude/skills if it doesn't exist
mkdir -p ~/.claude/skills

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

# Install custom skills
echo ""
echo -e "${BLUE}→${NC} Installing custom skills..."
if [ -d "$SCRIPT_DIR/custom-skills" ]; then
  cp -r "$SCRIPT_DIR/custom-skills"/* ~/.claude/skills/
  echo -e "${GREEN}✓${NC} Custom skills installed (agent-teams, fork, pr)"
else
  echo -e "${YELLOW}⚠${NC} No custom-skills directory found"
fi

# Install public skills
echo ""
echo -e "${BLUE}→${NC} Installing curated public skills..."
if [ -d "$SCRIPT_DIR/public-skills" ]; then
  cp -r "$SCRIPT_DIR/public-skills"/* ~/.claude/skills/
  SKILL_COUNT=$(ls -d ~/.claude/skills/*/ 2>/dev/null | wc -l)
  echo -e "${GREEN}✓${NC} Public skills installed ($SKILL_COUNT skills total)"
else
  echo -e "${YELLOW}⚠${NC} No public-skills directory found"
fi

# Verify installation
echo ""
echo -e "${GREEN}✅ Installation Complete!${NC}"
echo ""
echo "Skills installed at: $HOME/.claude/skills/"
echo ""
echo "Next steps:"
echo "  1. Restart Claude Code"
echo "  2. Try using a skill: /agent-teams or /pr"
echo ""
echo "For help: open $SCRIPT_DIR/README.md"
echo ""
