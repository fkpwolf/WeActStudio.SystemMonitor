# WeAct Studio System Monitor - systemd Service Setup Guide

This guide explains how to package and run the WeAct Studio System Monitor as a systemd service on Linux.

## Prerequisites

- Linux system with systemd (most modern distributions)
- Python 3.9 or later
- USB access permissions (user must be in `dialout` group)
- sudo/root access for service installation

## Quick Setup

### 1. Install as systemd Service

Run the installation script:

```bash
chmod +x systemd-setup.sh
./systemd-setup.sh
```

The script will:
- Create a Python virtual environment
- Install all dependencies
- Create a systemd service file
- Add your user to the `dialout` group for USB access
- Configure the service

### 2. Log Out and Log Back In

**IMPORTANT:** After installation, you must log out and log back in for the group changes to take effect.

### 3. Configure the Application

Edit `config.yaml` to set your COM port and other settings:

```bash
nano config.yaml
```

Make sure `COM_PORT` is set correctly (e.g., `/dev/ttyACM0` or `/dev/ttyUSB0`).

### 4. Start the Service

```bash
sudo systemctl start weact-system-monitor
```

### 5. Check Service Status

```bash
sudo systemctl status weact-system-monitor
```

### 6. Enable Auto-Start at Boot (Optional)

```bash
sudo systemctl enable weact-system-monitor
```

## Service Management Commands

### Basic Operations

```bash
# Start the service
sudo systemctl start weact-system-monitor

# Stop the service
sudo systemctl stop weact-system-monitor

# Restart the service
sudo systemctl restart weact-system-monitor

# Check service status
sudo systemctl status weact-system-monitor

# View live logs
sudo journalctl -u weact-system-monitor -f

# View recent logs (last 100 lines)
sudo journalctl -u weact-system-monitor -n 100

# View logs since boot
sudo journalctl -u weact-system-monitor -b
```

### Auto-Start Management

```bash
# Enable auto-start at boot
sudo systemctl enable weact-system-monitor

# Disable auto-start at boot
sudo systemctl disable weact-system-monitor

# Check if enabled
systemctl is-enabled weact-system-monitor
```

## Uninstallation

To remove the systemd service:

```bash
chmod +x systemd-uninstall.sh
./systemd-uninstall.sh
```

This will:
- Stop the service
- Disable auto-start
- Remove the service file
- Reload systemd

Note: This does NOT remove the project files or virtual environment. To completely remove the application, delete the project directory after uninstalling the service.

## Manual Service File Creation

If you prefer to create the service file manually, here's the template:

```ini
[Unit]
Description=WeAct Studio System Monitor
After=network.target graphical.target
Wants=graphical.target

[Service]
Type=simple
User=YOUR_USERNAME
WorkingDirectory=/path/to/WeActStudio.SystemMonitor
Environment="DISPLAY=:0"
Environment="XAUTHORITY=/home/YOUR_USERNAME/.Xauthority"
Environment="PYTHONUNBUFFERED=1"
ExecStart=/path/to/WeActStudio.SystemMonitor/venv/bin/python /path/to/WeActStudio.SystemMonitor/main.py
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

Replace `YOUR_USERNAME` and `/path/to/WeActStudio.SystemMonitor` with your actual values.

Save this to `/etc/systemd/system/weact-system-monitor.service` and run:

```bash
sudo systemctl daemon-reload
sudo systemctl start weact-system-monitor
```

## Troubleshooting

### Service Won't Start

1. **Check the logs:**
   ```bash
   sudo journalctl -u weact-system-monitor -n 50
   ```

2. **Verify COM port:**
   ```bash
   ls -l /dev/ttyACM* /dev/ttyUSB*
   ```
   Make sure your user has permission to access the device.

3. **Check group membership:**
   ```bash
   groups
   ```
   You should see `dialout` in the list. If not, log out and log back in.

### USB Device Not Found

1. **Plug in the device and check:**
   ```bash
   dmesg | tail -20
   ```
   Look for USB device connection messages.

2. **List USB devices:**
   ```bash
   lsusb
   ```

3. **Check serial ports:**
   ```bash
   ls -l /dev/ttyACM* /dev/ttyUSB*
   ```

### Permission Denied Error

Make sure your user is in the `dialout` group:

```bash
sudo usermod -a -G dialout $USER
```

Then log out and log back in.

### Display/Tray Icon Issues

If running as a service, the GUI tray icon may not work properly since the service runs in the background. The application will still function and update the display, but the tray icon is primarily for interactive desktop use.

For headless operation, you can:
- Use `sudo systemctl stop weact-system-monitor` to stop the service
- Monitor via logs: `sudo journalctl -u weact-system-monitor -f`

### Service Keeps Restarting

Check the logs to identify the issue:

```bash
sudo journalctl -u weact-system-monitor -n 100
```

Common causes:
- Incorrect COM port in config.yaml
- USB device not connected
- Missing dependencies
- Python version too old

## Advanced Configuration

### Custom Service Options

Edit `/etc/systemd/system/weact-system-monitor.service` to customize:

```ini
# Delay start after boot (useful if USB devices take time to initialize)
[Service]
ExecStartPre=/bin/sleep 5

# Run with lower priority (nice level)
[Service]
Nice=10

# Limit restart attempts
[Service]
StartLimitBurst=5
StartLimitIntervalSec=60

# Email notification on failure (requires configured mail)
[Service]
OnFailure=status-email@%n.service
```

After editing, reload and restart:

```bash
sudo systemctl daemon-reload
sudo systemctl restart weact-system-monitor
```

### Running Multiple Instances

To run multiple instances (with different displays):

1. Copy the service file:
   ```bash
   sudo cp /etc/systemd/system/weact-system-monitor.service \
          /etc/systemd/system/weact-system-monitor-2.service
   ```

2. Edit the new file to use a different config file or working directory

3. Enable and start both services

## Resources

- systemd documentation: `man systemd.service`
- journalctl documentation: `man journalctl`
- Project repository: https://github.com/WeActStudio/WeActStudio.SystemMonitor

## Notes

- The service runs with the same privileges as your user account
- Logs are stored in the system journal (accessible via `journalctl`)
- The service will automatically restart on failure
- Virtual environment ensures dependency isolation
- No global Python packages are modified

## Security Considerations

The default service configuration runs with your user privileges. For additional security hardening, you can uncomment these options in the service file:

```ini
[Service]
PrivateTmp=true       # Use private /tmp directory
NoNewPrivileges=true  # Prevent privilege escalation
```

However, these may interfere with some functionality, so test thoroughly.
