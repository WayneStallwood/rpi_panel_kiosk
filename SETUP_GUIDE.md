# Raspberry Pi Home Assistant Panel - Setup Guide

This automated setup script is based on the guide from [ObjectifyD.xyz](http://objectifyd.xyz/HomeAssistant/Home_Panel.html)

## Quick Start

1. **Prepare your Raspberry Pi:**
   - Flash Raspberry Pi OS (standard, not lite) to SD card
   - Complete initial setup (username, password, WiFi/Ethernet)
   - Enable SSH if you want remote access

2. **Run the setup script:**
   ```bash
   chmod +x setup-ha-kiosk.sh
   ./setup-ha-kiosk.sh
   ```

3. **Follow the prompts:**
   - Enter your Home Assistant URL (e.g., `http://192.168.1.100:8123`)
   - Choose scale factor (0.8 works well for 7" screens)
   - Enable PIR sensor if you have one connected
   - Enable multi-tab mode if you want to rotate between dashboards

4. **Before rebooting:**
   - Log into Home Assistant via browser
   - Check "Keep me logged in"
   - Configure your preferred dashboard

5. **Reboot and enjoy!**

## What the Script Does

### System Cleanup
- Removes unnecessary packages (Wolfram, Scratch, LibreOffice, etc.)
- Frees up disk space and reduces boot time

### Package Installation
- Installs required tools: `xdotool`, `unclutter`, `sed`, `matchbox-keyboard`

### Configuration
- Enables autologin for seamless startup
- Creates panel launch script with your settings
- Sets up systemd service for automatic startup
- Optionally configures PIR sensor for motion detection

### PIR Sensor (Optional)
If enabled, the script configures GPIO 21 for motion detection:
- Screen sleeps after 10 minutes of no motion
- Wakes on movement detection
- Hardware connection:
  - VIN → Pin 1 (3.3V)
  - OUT → Pin 40 (GPIO 21)
  - GND → Pin 39 (Ground)

## Hardware Requirements

### Minimum
- Raspberry Pi 3B+ or newer
- MicroSD card (16GB+)
- Power supply (3A recommended)
- Display with HDMI

### Recommended (from guide)
- **Raspberry Pi 4 or 5** (better performance)
- **[7" Touchscreen](https://www.amazon.co.uk/dp/B08GCM73MH)** with piggyback connections
- **[5V DC Power Supply](https://www.amazon.co.uk/dp/B0BN3W5T6J)** (cleaner wiring)
- **[DC Panel Connectors](https://www.amazon.co.uk/dp/B09TVG21DR)** (5.5mm x 2.5mm)
- **[PIR Sensor](https://www.amazon.co.uk/Hailege-Pyroelectric-Sensor-Infrared-Detector/dp/B08C5572W4)** (motion detection)
- **[Heatsinks](https://www.amazon.co.uk/VooGenzek-Heatsinks-Raspberry-Aluminum-Conductive/dp/B0CSKBRVXT)** (prevents throttling)

### 3D Printed Case
Case design available on [Thingiverse](https://www.thingiverse.com/thing:6900331)

## Features

### PIR Sensor Mode
- Screen automatically sleeps after 10 minutes of inactivity
- Wakes on motion detection
- Saves power and extends display life

### Multi-Tab Mode
- Rotates between multiple Home Assistant dashboards
- Configurable interval (default 15 seconds)
- Add multiple URLs separated by spaces in the script

### Single Dashboard Mode
- Simple, always-on display
- Best for dedicated control panels

## Configuration Files

After installation, you'll find:

- **`~/panel.sh`** - Main launch script
- **`/lib/systemd/system/panel.service`** - Systemd service
- **`~/PANEL_README.txt`** - Detailed reference guide
- **`/boot/firmware/config.txt`** - PIR sensor config (if enabled)

## Service Management

```bash
# Start the panel
sudo systemctl start panel.service

# Stop the panel
sudo systemctl stop panel.service

# Restart the panel
sudo systemctl restart panel.service

# Disable auto-start
sudo systemctl disable panel.service

# View logs
sudo journalctl -u panel.service -f
```

## Customization

### Change Home Assistant URL
1. Stop the service: `sudo systemctl stop panel.service`
2. Edit `~/panel.sh` and update the URL
3. Restart: `sudo systemctl restart panel.service`

### Adjust Scale Factor
Edit `~/panel.sh` and change the `--force-device-scale-factor` value:
- `0.8` - Good for 7" screens
- `1.0` - Normal size
- `1.2` - Larger text/buttons

### Add Multiple Dashboards (Multi-tab mode)
Edit `~/panel.sh` and add URLs separated by spaces in the chromium command

## Troubleshooting

### Panel doesn't start
```bash
# Check service status
sudo systemctl status panel.service

# View recent logs
sudo journalctl -u panel.service -n 50
```

### Not logged into Home Assistant
1. Stop the service: `sudo systemctl stop panel.service`
2. Open Chromium manually from desktop
3. Log into Home Assistant with "Keep me logged in" checked
4. Restart service: `sudo systemctl start panel.service`

### PIR sensor not working
- Check wiring connections
- Verify config in `/boot/firmware/config.txt`
- Test sensor with: `evtest /dev/input/event0` (or event1, event2, etc.)

### Screen stays blank
- Check HDMI connection
- Try different HDMI cable
- Verify display power

### Access desktop
SSH into the Pi and run:
```bash
sudo systemctl stop panel.service
```

## Home Assistant Tips

### Create Dedicated Display User
1. In Home Assistant, go to Settings → People
2. Create new user called "Display" or "Panel"
3. Set as non-admin for security
4. Use this account for the panel login

### Recommended Cards
- **[Mushroom Cards](https://github.com/piitaya/lovelace-mushroom)** - Touch-friendly UI elements
- Large buttons and clear text work best on small screens
- Use dark mode to reduce eye strain

### Dashboard Layout
- Keep controls on main screen
- Use tabs for different rooms/functions
- Test touch targets are large enough

## Security Note

⚠️ **This setup is NOT hardened for public use!**

- Designed for private home networks only
- User has sudo access
- Browser can be escaped with keyboard
- Do not use in public spaces without additional hardening

## Power Configuration

### Using DC Barrel Connector (Recommended)
Connect 5V DC supply to GPIO header:
- Center pin → Pin 2 (+5V)
- Outer barrel → Pin 6 (Ground)

⚠️ **Double-check polarity!** Incorrect wiring will damage the Pi.

### Using USB-C/MicroUSB
Standard Pi power supply works but may be less convenient with some screen mounts.

## Performance Tips

1. **Use Pi 4 or 5** for best responsiveness
2. **Install heatsinks** to prevent thermal throttling
3. **Use wired Ethernet** for reliable connection
4. **Enable text boot** for faster startup
5. **Quality SD card** (Class 10 or better)

## Optional: Text Mode Boot

For faster boot and visible boot messages:
```bash
sudo plymouth-set-default-theme -R text
```

This is offered as an option during script installation.

## Credits

Based on the excellent guide by ObjectifyD.xyz:
http://objectifyd.xyz/HomeAssistant/Home_Panel.html

## Support

For issues with:
- **This script**: Check the troubleshooting section above
- **Original guide**: Visit the ObjectifyD.xyz website
- **Home Assistant**: Check [Home Assistant Community](https://community.home-assistant.io/)
- **Raspberry Pi**: Visit [Raspberry Pi Forums](https://forums.raspberrypi.com/)
