#!/bin/bash

echo "======================================"
echo "Claude Truth Enforcement Hooks Installer"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Detect OS
OS="$(uname -s)"
case "${OS}" in
    Linux*)     MACHINE=Linux;;
    Darwin*)    MACHINE=Mac;;
    CYGWIN*)    MACHINE=Cygwin;;
    MINGW*)     MACHINE=MinGw;;
    *)          MACHINE="UNKNOWN:${OS}"
esac

echo "Detected OS: ${MACHINE}"
echo ""

# Ask for installation scope
echo "Choose installation type:"
echo "1) Global (all projects) - Recommended"
echo "2) Local (current project only)"
echo ""
read -p "Enter choice (1 or 2): " choice

if [ "$choice" = "1" ]; then
    SCRIPT_DIR="$HOME/.claude/scripts"
    CONFIG_FILE="$HOME/.claude/settings.json"
    echo -e "${GREEN}Installing GLOBAL hooks...${NC}"
    SCOPE="global"
elif [ "$choice" = "2" ]; then
    SCRIPT_DIR=".claude/scripts"
    CONFIG_FILE=".claude/settings.json"
    echo -e "${GREEN}Installing LOCAL hooks...${NC}"
    SCOPE="local"
else
    echo -e "${RED}Invalid choice. Exiting.${NC}"
    exit 1
fi

echo ""
echo "Installation directory: $SCRIPT_DIR"
echo "Configuration file: $CONFIG_FILE"
echo ""

# Create directories
echo "Creating directories..."
mkdir -p "$SCRIPT_DIR"

# Copy scripts
echo "Installing verification scripts..."
cp scripts/* "$SCRIPT_DIR/" 2>/dev/null || {
    echo -e "${YELLOW}Warning: Some scripts may not have copied${NC}"
}

# Make scripts executable
chmod +x "$SCRIPT_DIR"/*.sh 2>/dev/null

# Backup existing config if it exists
if [ -f "$CONFIG_FILE" ]; then
    echo "Backing up existing configuration..."
    cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%s)"
fi

# Install appropriate config
echo "Installing configuration..."
if [ "$SCOPE" = "global" ]; then
    cp configs/global-settings.json "$CONFIG_FILE"
else
    cp configs/local-settings.json "$CONFIG_FILE"
fi

# Update script paths in config based on scope
if [ "$SCOPE" = "global" ]; then
    # For global, use absolute paths
    if [[ "$MACHINE" == "Mac" ]]; then
        sed -i '' "s|./scripts/|$HOME/.claude/scripts/|g" "$CONFIG_FILE"
        sed -i '' "s|./.claude/scripts/|$HOME/.claude/scripts/|g" "$CONFIG_FILE"
    else
        sed -i "s|./scripts/|$HOME/.claude/scripts/|g" "$CONFIG_FILE"
        sed -i "s|./.claude/scripts/|$HOME/.claude/scripts/|g" "$CONFIG_FILE"
    fi
fi

# Validate JSON if jq is available
if command -v jq &> /dev/null; then
    echo "Validating configuration..."
    if jq . "$CONFIG_FILE" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Configuration valid${NC}"
    else
        echo -e "${RED}❌ JSON syntax error in configuration${NC}"
        echo "Please check $CONFIG_FILE"
    fi
else
    echo -e "${YELLOW}Install 'jq' to validate JSON syntax${NC}"
fi

# Test a script
echo ""
echo "Testing installation..."
if [ -x "$SCRIPT_DIR/count-tests.sh" ]; then
    echo -e "${GREEN}✅ Scripts installed successfully${NC}"
else
    echo -e "${RED}❌ Script installation may have issues${NC}"
fi

# Create test project detection
echo ""
echo "Running project detection..."
"$SCRIPT_DIR/detect-project.sh" 2>/dev/null || echo "No specific project type detected"

# Summary
echo ""
echo "======================================"
echo -e "${GREEN}Installation Complete!${NC}"
echo "======================================"
echo ""
echo "Hooks are now active for:"
if [ "$SCOPE" = "global" ]; then
    echo "  • All Claude Code sessions"
else
    echo "  • This project only"
fi
echo ""
echo "What happens next:"
echo "  1. Claude edits a file"
echo "  2. Appropriate verification runs automatically"
echo "  3. False claims get caught immediately"
echo ""
echo "Test it by asking Claude to:"
echo "  • Write a test file"
echo "  • Create a React component"
echo "  • Build an API endpoint"
echo ""
echo "To uninstall:"
if [ "$SCOPE" = "global" ]; then
    echo "  rm -rf ~/.claude"
else
    echo "  rm -rf .claude"
fi
echo ""
echo -e "${GREEN}Happy truthful coding! 🚨${NC}"