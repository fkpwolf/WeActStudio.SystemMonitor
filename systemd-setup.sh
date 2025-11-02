#!/bin/bash
# WeAct Studio System Monitor - systemd Service Installation Script
# This script sets up the System Monitor as a systemd service

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}WeAct Studio System Monitor - systemd Service Setup${NC}"
echo "=========================================================="

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}Error: Do not run this script as root/sudo${NC}"
    echo "Run it as your normal user. It will ask for sudo when needed."
    exit 1
fi

# Get the absolute path of the project directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo -e "${GREEN}Project directory:${NC} $PROJECT_DIR"

# Get current user
CURRENT_USER=$(whoami)
echo -e "${GREEN}Current user:${NC} $CURRENT_USER"

# Check Python version
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo -e "${GREEN}Python version:${NC} $PYTHON_VERSION"

# Check if Python version is >= 3.9
PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)

if [ "$PYTHON_MAJOR" -lt 3 ] || ([ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 9 ]); then
    echo -e "${RED}Error: Python 3.9 or later is required${NC}"
    exit 1
fi

# Create virtual environment if it doesn't exist
if [ ! -d "$PROJECT_DIR/venv" ]; then
    echo -e "${YELLOW}Creating virtual environment with system site-packages access...${NC}"
    echo -e "${YELLOW}(Needed for D-Bus and GObject support)${NC}"
    python3 -m venv --system-site-packages "$PROJECT_DIR/venv"
    echo -e "${GREEN}Virtual environment created${NC}"
else
    echo -e "${GREEN}Virtual environment already exists${NC}"
    echo -e "${YELLOW}Note: If D-Bus doesn't work, recreate venv with:${NC}"
    echo -e "${YELLOW}  rm -rf venv && python3 -m venv --system-site-packages venv${NC}"
fi

# Activate virtual environment and install dependencies
echo -e "${YELLOW}Installing Python dependencies...${NC}"
source "$PROJECT_DIR/venv/bin/activate"
pip install --upgrade pip
pip install -r "$PROJECT_DIR/requirements.txt"
deactivate
echo -e "${GREEN}Dependencies installed${NC}"

# Create systemd service file
SERVICE_FILE="/etc/systemd/system/weact-system-monitor.service"
echo -e "${YELLOW}Creating systemd service file...${NC}"

# Create systemd user service file (not system service)
# This allows proper access to D-Bus session and X display
cat > /tmp/weact-system-monitor.service << EOF
[Unit]
Description=WeAct Studio System Monitor (User Service)
After=graphical-session.target
Wants=graphical-session.target

[Service]
Type=simple
WorkingDirectory=$PROJECT_DIR
Environment="PYTHONUNBUFFERED=1"
ExecStart=$PROJECT_DIR/venv/bin/python $PROJECT_DIR/main.py
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=default.target
EOF

echo -e "${YELLOW}Note: This creates a USER service, not a system service${NC}"
echo -e "${YELLOW}User services have proper access to D-Bus and X display${NC}"

# Add user to dialout group for serial port access
echo -e "${YELLOW}Adding user to dialout group for USB access...${NC}"
sudo usermod -a -G dialout "$CURRENT_USER"

# Create user systemd service directory
USER_SERVICE_DIR="$HOME/.config/systemd/user"
USER_SERVICE_FILE="$USER_SERVICE_DIR/weact-system-monitor.service"
echo -e "${YELLOW}Creating systemd user service file...${NC}"
mkdir -p "$USER_SERVICE_DIR"

# Create user service file (runs in user session with D-Bus access)
cat > "$USER_SERVICE_FILE" << EOF
[Unit]
Description=WeAct Studio System Monitor
After=graphical-session.target
Wants=graphical-session.target

[Service]
Type=simple
WorkingDirectory=$PROJECT_DIR
Environment="PYTHONUNBUFFERED=1"
ExecStart=$PROJECT_DIR/venv/bin/python $PROJECT_DIR/main.py
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=default.target
EOF

chmod 644 "$USER_SERVICE_FILE"

# Fix SELinux context for the project directory (for Fedora/RHEL systems)
if command -v semanage &> /dev/null && [ "$(getenforce 2>/dev/null)" = "Enforcing" ]; then
    echo -e "${YELLOW}SELinux detected - Setting up SELinux policies...${NC}"
    
    # Allow systemd to execute files in this directory
    # Set lib_t context for Python shared libraries (.so files)
    sudo semanage fcontext -a -t lib_t "$PROJECT_DIR/venv/lib(64)?/python.*/site-packages/.*\.so" 2>/dev/null || true
    sudo semanage fcontext -a -t lib_t "$PROJECT_DIR/venv/lib(64)?/python.*/site-packages/.*\.libs/.*" 2>/dev/null || true
    
    # Restore contexts recursively
    sudo restorecon -Rv "$PROJECT_DIR/venv/lib/" 2>/dev/null || true
    if [ -d "$PROJECT_DIR/venv/lib64" ]; then
        sudo restorecon -Rv "$PROJECT_DIR/venv/lib64/" 2>/dev/null || true
    fi
    
    echo -e "${GREEN}SELinux policies configured${NC}"
fi

# Reload systemd user daemon
echo -e "${YELLOW}Reloading systemd user daemon...${NC}"
systemctl --user daemon-reload

echo ""
echo -e "${GREEN}=========================================================${NC}"
echo -e "${GREEN}Installation complete!${NC}"
echo -e "${GREEN}=========================================================${NC}"
echo ""
echo "Available commands (USER service - no sudo needed):"
echo -e "  ${YELLOW}Start service:${NC}        systemctl --user start weact-system-monitor"
echo -e "  ${YELLOW}Stop service:${NC}         systemctl --user stop weact-system-monitor"
echo -e "  ${YELLOW}Restart service:${NC}      systemctl --user restart weact-system-monitor"
echo -e "  ${YELLOW}Enable at login:${NC}      systemctl --user enable weact-system-monitor"
echo -e "  ${YELLOW}Disable at login:${NC}     systemctl --user disable weact-system-monitor"
echo -e "  ${YELLOW}Check status:${NC}         systemctl --user status weact-system-monitor"
echo -e "  ${YELLOW}View logs:${NC}            journalctl --user -u weact-system-monitor -f"
echo ""
echo -e "${YELLOW}IMPORTANT:${NC}"
echo "1. You need to log out and log back in for dialout group changes to take effect"
echo "2. Make sure your config.yaml has the correct COM_PORT setting"
echo "3. After logging back in, start the service with:"
echo -e "   ${GREEN}systemctl --user start weact-system-monitor${NC}"
echo "4. To enable auto-start at login:"
echo -e "   ${GREEN}systemctl --user enable weact-system-monitor${NC}"
echo "5. To keep the service running after logout:"
echo -e "   ${GREEN}loginctl enable-linger $CURRENT_USER${NC}"
echo ""
echo -e "${YELLOW}NOTE:${NC} User services have full access to:"
echo "  - D-Bus session (for suspend/resume detection)"
echo "  - X Display (for pynput keyboard/mouse monitoring)"
echo "  - Your user environment variables"
echo ""
