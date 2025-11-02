# Quick Start: Running as systemd Service

This is a quick reference guide for setting up WeAct Studio System Monitor as a systemd service on Linux.

## Installation (3 Steps)

### Step 1: Install the Service
```bash
./systemd-setup.sh
```

### Step 2: Log Out and Log Back In
This is required for USB permissions to take effect.

### Step 3: Start the Service
```bash
./service-control.sh start
```

## Daily Usage

Use the convenient control script:

```bash
# Start/Stop/Restart
./service-control.sh start
./service-control.sh stop
./service-control.sh restart

# Check status
./service-control.sh status

# View logs
./service-control.sh logs          # Live logs
./service-control.sh logs-recent   # Last 50 lines

# Auto-start at boot
./service-control.sh enable
./service-control.sh disable
```

## Uninstallation

```bash
./systemd-uninstall.sh
```

## Files Created

- `systemd-setup.sh` - Installation script
- `systemd-uninstall.sh` - Uninstallation script  
- `service-control.sh` - Service management helper
- `SYSTEMD_SETUP.md` - Detailed documentation
- `venv/` - Python virtual environment (created during install)

## More Information

See `SYSTEMD_SETUP.md` for detailed documentation including:
- Troubleshooting guide
- Manual service configuration
- Advanced options
- Security considerations

## What the Service Does

The systemd service:
- ✅ Runs automatically in the background
- ✅ Starts on boot (if enabled)
- ✅ Restarts automatically on failure
- ✅ Uses isolated Python virtual environment
- ✅ Logs to system journal
- ✅ Runs with your user permissions

## Requirements

- Linux with systemd
- Python 3.9+
- USB display device connected
- Correct COM_PORT in config.yaml
