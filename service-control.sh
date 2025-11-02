#!/bin/bash
# WeAct Studio System Monitor - Service Control Helper Script
# This provides easy commands to manage the systemd service

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SERVICE_NAME="weact-system-monitor"

show_usage() {
    echo -e "${GREEN}WeAct Studio System Monitor - Service Control${NC}"
    echo "=========================================================="
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo -e "  ${YELLOW}start${NC}       - Start the service"
    echo -e "  ${YELLOW}stop${NC}        - Stop the service"
    echo -e "  ${YELLOW}restart${NC}     - Restart the service"
    echo -e "  ${YELLOW}status${NC}      - Show service status"
    echo -e "  ${YELLOW}enable${NC}      - Enable auto-start at boot"
    echo -e "  ${YELLOW}disable${NC}     - Disable auto-start at boot"
    echo -e "  ${YELLOW}logs${NC}        - View live logs (Ctrl+C to exit)"
    echo -e "  ${YELLOW}logs-recent${NC} - View recent logs (last 50 lines)"
    echo -e "  ${YELLOW}logs-error${NC}  - View error logs only"
    echo -e "  ${YELLOW}install${NC}     - Run installation script"
    echo -e "  ${YELLOW}uninstall${NC}   - Run uninstallation script"
    echo ""
}

if [ $# -eq 0 ]; then
    show_usage
    exit 0
fi

case "$1" in
    start)
        echo -e "${YELLOW}Starting service...${NC}"
        sudo systemctl start $SERVICE_NAME
        echo -e "${GREEN}Service started${NC}"
        sleep 1
        sudo systemctl status $SERVICE_NAME --no-pager -l
        ;;
    stop)
        echo -e "${YELLOW}Stopping service...${NC}"
        sudo systemctl stop $SERVICE_NAME
        echo -e "${GREEN}Service stopped${NC}"
        ;;
    restart)
        echo -e "${YELLOW}Restarting service...${NC}"
        sudo systemctl restart $SERVICE_NAME
        echo -e "${GREEN}Service restarted${NC}"
        sleep 1
        sudo systemctl status $SERVICE_NAME --no-pager -l
        ;;
    status)
        sudo systemctl status $SERVICE_NAME --no-pager -l
        ;;
    enable)
        echo -e "${YELLOW}Enabling auto-start at boot...${NC}"
        sudo systemctl enable $SERVICE_NAME
        echo -e "${GREEN}Auto-start enabled${NC}"
        ;;
    disable)
        echo -e "${YELLOW}Disabling auto-start at boot...${NC}"
        sudo systemctl disable $SERVICE_NAME
        echo -e "${GREEN}Auto-start disabled${NC}"
        ;;
    logs)
        echo -e "${BLUE}Showing live logs (Ctrl+C to exit)...${NC}"
        sudo journalctl -u $SERVICE_NAME -f
        ;;
    logs-recent)
        echo -e "${BLUE}Showing recent logs (last 50 lines)...${NC}"
        sudo journalctl -u $SERVICE_NAME -n 50 --no-pager
        ;;
    logs-error)
        echo -e "${BLUE}Showing error logs...${NC}"
        sudo journalctl -u $SERVICE_NAME -p err --no-pager
        ;;
    install)
        SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        if [ -f "$SCRIPT_DIR/systemd-setup.sh" ]; then
            "$SCRIPT_DIR/systemd-setup.sh"
        else
            echo -e "${RED}Error: systemd-setup.sh not found${NC}"
            exit 1
        fi
        ;;
    uninstall)
        SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        if [ -f "$SCRIPT_DIR/systemd-uninstall.sh" ]; then
            "$SCRIPT_DIR/systemd-uninstall.sh"
        else
            echo -e "${RED}Error: systemd-uninstall.sh not found${NC}"
            exit 1
        fi
        ;;
    help|--help|-h)
        show_usage
        ;;
    *)
        echo -e "${RED}Error: Unknown command '$1'${NC}"
        echo ""
        show_usage
        exit 1
        ;;
esac
