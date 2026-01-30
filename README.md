# Raspberry Pi Home Assistant Kiosk - Automated Setup

This script automates the complete configuration of a Raspberry Pi as a Home Assistant kiosk display, based on: 
[My Setup Guide](http://objectifyd.xyz/HomeAssistant/Home_Panel.html)
and
[PiMyLifeUp guide](https://pimylifeup.com/raspberry-pi-home-assistant-kiosk/).

## Prerequisites

- Raspberry Pi (3, 4, or 5 recommended)
- Raspberry Pi OS installed
- SSH access enabled
- Network connection
- Home Assistant instance already running on your network
- Optional: Touchscreen display
- Optional: PIR Sensor for Auto-sleep/wake

## Quick Start

1. Copy the script to your Raspberry Pi:
   ```bash
   scp setup-ha-kiosk.sh pi@raspberrypi.local:~
   ```

2. SSH into your Raspberry Pi:
   ```bash
   ssh pi@raspberrypi.local
   ```

3. Run the setup script:
   ```bash
   chmod +x setup-ha-kiosk.sh
   ./setup-ha-kiosk.sh
   ```

4. Follow the prompts to configure:
   - Home Assistant URL (e.g., `http://192.168.1.100:8123`)
   - Screen resolution (e.g., `1920` x `1080`)
   - On-screen keyboard preference (for touchscreens)

5. Reboot when prompted

## What the Script Does

The script automates these configuration steps:

1. **System Update** - Updates all packages to latest versions
2. **Package Installation** - Installs X server, Openbox, Chromium, and optional on-screen keyboard
3. **Graphical Boot** - Configures system to boot into graphical mode
4. **Auto-login** - Sets up automatic login for the specified user
5. **Screen Resolution** - Configures display resolution
6. **Screen Blanking** - Disables screen blanking and power management
7. **Keyboard Setup** - Configures on-screen keyboard for touchscreens (optional)
8. **Kiosk Script** - Creates launch script for Chromium in kiosk mode
9. **Systemd Service** - Sets up automatic startup service
10. **Documentation** - Generates helpful README on the Pi

## Features

- **Full-screen kiosk mode** - Chromium launches in kiosk mode with no UI elements
- **Auto-start on boot** - Kiosk starts automatically when Pi boots
- **Auto-restart** - Service restarts if it crashes
- **No screen blanking** - Display stays on 24/7
- **Touchscreen support** - Optional on-screen keyboard
- **Easy exit** - Press Ctrl+Alt+Backspace to exit kiosk mode

## Post-Installation

After the Pi reboots:

1. The Home Assistant interface will load automatically
2. Log in to Home Assistant
3. **Important**: Check "Keep me logged in" to avoid repeated logins

## Managing the Kiosk

```bash
# Start the kiosk
sudo systemctl start panel.service

# Stop the kiosk
sudo systemctl stop panel.service

# Restart the kiosk
sudo systemctl restart panel.service

# Disable auto-start
sudo systemctl disable panel.service

# View logs
sudo journalctl -u panel.service -f
```

## Customization

### Change Home Assistant URL

Edit the kiosk script:
```bash
nano ~/.config/kiosk/kiosk.sh
```

Change the URL in the last line, then restart:
```bash
sudo systemctl restart kiosk.service
```

### Adjust Screen Resolution

Edit LightDM configuration:
```bash
sudo nano /etc/lightdm/lightdm.conf
```

Find the `xserver-command` line and update the resolution.

### Configure On-Screen Keyboard

```bash
onboard-settings
```

Enable "Auto-show when editing text" option.

## Troubleshooting

**Black screen after boot:**
- Check resolution settings match your display
- Try a common resolution like 1920x1080 or 1280x720

**Keyboard doesn't appear:**
- Run `onboard-settings` and enable auto-show
- Ensure Gnome Accessibility is enabled when prompted

**Service fails to start:**
- Check logs: `sudo journalctl -u kiosk.service -n 50`
- Verify Home Assistant URL is accessible
- Test script manually: `~/.config/kiosk/kiosk.sh`

**Can't access terminal:**
- Use SSH to access the Pi remotely
- Or press Ctrl+Alt+Backspace to exit kiosk, then Ctrl+Alt+F1 for terminal

## Hardware Recommendations

- **Raspberry Pi 4 or 5** - Better performance than Pi 3
- **Official Power Supply** - Prevents undervoltage issues
- **Quality SD Card** - Class 10 or better for reliability

## Security Notes

- This is not safe for public Kiosk use
- Change default passwords before deployment
- Use HTTPS for Home Assistant if exposed to internet
- Keep system updated: `sudo apt update && sudo apt upgrade`
- Consider firewall rules if needed

## Credits

Based on the excellent guide from [PiMyLifeUp](https://pimylifeup.com/raspberry-pi-home-assistant-kiosk/).

Content rephrased for compliance with licensing restrictions.
