#!/bin/bash

# scriptkitty Automated Linux Installer
set -e

# Terminal text formatting variables
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}=============================================${NC}"
echo -e "${CYAN}      Installing scriptkitty AI CLI Tool     ${NC}"
echo -e "${CYAN}=============================================${NC}"

# 1. Dependency Check: Verify Python 3
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}Error: Python 3 is required but not found.${NC}"
    echo "Please run: sudo dnf install python3"
    exit 1
fi

# 2. Dependency Check: Ensure Pip is installed
if ! command -v pip3 &> /dev/null && ! command -v pip &> /dev/null; then
    echo -e "${RED}Error: Pip is required but not found.${NC}"
    echo "Please run: sudo dnf install python3-pip"
    exit 1
fi

# 3. Install Python Dependencies
echo -e "${CYAN}[1/4] Installing Python requirements...${NC}"
pip install --quiet google-genai rich

# 4. Deploy Application Assets to User Home Space
echo -e "${CYAN}[2/4] Copying files to ~/.scriptkitty/...${NC}"
INSTALL_DIR="$HOME/.scriptkitty"
mkdir -p "$INSTALL_DIR"

cp src/ask_gemini.py "$INSTALL_DIR/ask_gemini.py"
cp src/scriptkitty_completion.sh "$INSTALL_DIR/scriptkitty_completion.sh"
cp src/send_to_ai.sh "$INSTALL_DIR/send_to_ai.sh"
chmod +x "$INSTALL_DIR/send_to_ai.sh"

# 5. Patch ask_gemini path references inside send_to_ai script automatically
sed -i "s|~/ask_gemini.py|$INSTALL_DIR/ask_gemini.py|g" "$INSTALL_DIR/send_to_ai.sh"

# 6. Append System Hooks to ~/.bashrc Safely if not already present
echo -e "${CYAN}[3/4] Registering shortcuts in ~/.bashrc...${NC}"
BASH_PROFILE="$HOME/.bashrc"

if ! grep -q "scriptkitty/send_to_ai.sh" "$BASH_PROFILE"; then
    echo "" >> "$BASH_PROFILE"
    echo "# scriptkitty AI Terminal Helper Integration Block" >> "$BASH_PROFILE"
    echo "alias fix='source $INSTALL_DIR/send_to_ai.sh'" >> "$BASH_PROFILE"
    echo "if [ -f $INSTALL_DIR/scriptkitty_completion.sh ]; then source $INSTALL_DIR/scriptkitty_completion.sh; fi" >> "$BASH_PROFILE"
fi

# 7. Final Configuration Warning regarding the Private API Environment Flag
echo -e "${CYAN}[4/4] Verifying System Environment Variables...${NC}"
if [ -z "$GEMINI_API_KEY" ]; then
    echo -e "${RED}Warning: GEMINI_API_KEY is not defined in your active profile environment.${NC}"
    echo "Remember to run: echo 'export GEMINI_API_KEY=\"your_key\"' >> ~/.bashrc"
fi

echo -e "${GREEN}=============================================${NC}"
echo -e "${GREEN}  Installation Successful! Restart Konsole   ${NC}"
echo -e "${GREEN}  Or run 'source ~/.bashrc' to activate fix. ${NC}"
echo -e "${GREEN}=============================================${NC}"
