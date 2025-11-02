#!/bin/bash
# WeAct Studio System Monitor - systemd Service Uninstallation Script

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}WeAct Studio System Monitor - Service Uninstall${NC}"
echo "=========================================================="

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}Error: Do not run this script as root/sudo${NC}"
    echo "Run it as your normal user. It will ask for sudo when needed."
    exit 1
fi

SERVICE_FILE="/etc/systemd/system/weact-system-monitor.service"

# Check if service file exists
if [ ! -f "$SERVICE_FILE" ]; then
    echo -e "${YELLOW}Service file not found. Nothing to uninstall.${NC}"
    exit 0
fi

# Stop the service if running
echo -e "${YELLOW}Stopping service...${NC}"
sudo systemctl stop weact-system-monitor 2>/dev/null || true

# Disable the service
echo -e "${YELLOW}Disabling service...${NC}"
sudo systemctl disable weact-system-monitor 2>/dev/null || true

# Remove service file
echo -e "${YELLOW}Removing service file...${NC}"
sudo rm -f "$SERVICE_FILE"

# Reload systemd daemon
echo -e "${YELLOW}Reloading systemd daemon...${NC}"
sudo systemctl daemon-reload
sudo systemctl reset-failed 2>/dev/null || true

echo ""
echo -e "${GREEN}=========================================================${NC}"
echo -e "${GREEN}Service uninstalled successfully!${NC}"
echo -e "${GREEN}=========================================================${NC}"
echo ""
echo "The project files and virtual environment are still present."
echo "To completely remove the project, delete the project directory."
echo ""
