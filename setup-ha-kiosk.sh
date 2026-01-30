#!/bin/bash

#############################################
# Raspberry Pi Home Assistant Panel Setup
# Based on ObjectifyD.xyz guide
# Automated configuration script
#############################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration variables
HOME_ASSISTANT_URL=""
SCALE_FACTOR="0.8"
USE_PIR_SENSOR="no"
USE_MULTI_TAB="no"
TAB_SWITCH_INTERVAL="15"
CURRENT_USER=$(whoami)

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Raspberry Pi Home Assistant Panel Setup${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Function to print status messages
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    print_error "Please do not run this script as root. Run as a regular user with sudo privileges."
    exit 1
fi

# Gather configuration
echo "Please provide the following information:"
echo ""

read -p "Home Assistant URL (e.g., http://192.168.1.100:8123): " HOME_ASSISTANT_URL
if [ -z "$HOME_ASSISTANT_URL" ]; then
    print_error "Home Assistant URL is required"
    exit 1
fi

read -p "Browser scale factor (0.8 recommended for 7\" screen) [1.4]: " SCALE_FACTOR
SCALE_FACTOR=${SCALE_FACTOR:-1.4}

read -p "Enable PIR motion sensor for screen sleep? (yes/no) [no]: " USE_PIR_SENSOR
USE_PIR_SENSOR=${USE_PIR_SENSOR:-no}

if [ "$USE_PIR_SENSOR" != "yes" ]; then
    read -p "Enable multi-tab rotation (for multiple dashboards)? (yes/no) [no]: " USE_MULTI_TAB
    USE_MULTI_TAB=${USE_MULTI_TAB:-no}
    
    if [ "$USE_MULTI_TAB" = "yes" ]; then
        read -p "Tab switch interval in seconds [15]: " TAB_SWITCH_INTERVAL
        TAB_SWITCH_INTERVAL=${TAB_SWITCH_INTERVAL:-15}
    fi
fi

echo ""
echo -e "${YELLOW}Configuration Summary:${NC}"
echo "  Home Assistant URL: $HOME_ASSISTANT_URL"
echo "  Scale Factor: $SCALE_FACTOR"
echo "  PIR Sensor: $USE_PIR_SENSOR"
if [ "$USE_PIR_SENSOR" != "yes" ]; then
    echo "  Multi-tab Mode: $USE_MULTI_TAB"
    [ "$USE_MULTI_TAB" = "yes" ] && echo "  Tab Switch Interval: ${TAB_SWITCH_INTERVAL}s"
fi
echo "  User: $CURRENT_USER"
echo ""
read -p "Continue with installation? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    print_warning "Installation cancelled"
    exit 0
fi

echo ""
print_status "Starting installation..."

# Step 1: Clean up unnecessary packages
print_status "Removing unnecessary packages..."
sudo apt purge -y wolfram-engine scratch scratch2 nuscratch sonic-pi idle3 2>/dev/null || true
sudo apt purge -y smartsim java-common minecraft-pi libreoffice* 2>/dev/null || true
sudo apt clean
sudo apt autoremove -y

# Step 2: Update system
print_status "Updating system packages..."
sudo apt update

# Step 3: Install required packages
print_status "Installing required packages..."
sudo apt install -y xdotool unclutter sed matchbox-keyboard

# Step 4: Enable autologin if not already enabled
print_status "Configuring autologin..."
sudo raspi-config nonint do_boot_behaviour B4 2>/dev/null || print_warning "Autologin may need manual configuration via raspi-config"


# Step 5: Create panel script
print_status "Creating panel launch script..."
cat > ~/panel.sh <<'SCRIPT_START'
#!/bin/bash

SCRIPT_START

# Add screen power management based on PIR sensor choice
if [ "$USE_PIR_SENSOR" != "yes" ]; then
    cat >> ~/panel.sh <<'SCRIPT_XSET'
xset s noblank
xset s off
xset -dpms

SCRIPT_XSET
fi

# Add common configuration
cat >> ~/panel.sh <<'SCRIPT_COMMON'
unclutter -idle 0.5 -root &

sed -i 's/"exited_cleanly":false/"exited_cleanly":true/' /home/$USER/.config/chromium/Default/Preferences
sed -i 's/"exit_type":"Crashed"/"exit_type":"Normal"/' /home/$USER/.config/chromium/Default/Preferences

SCRIPT_COMMON

# Add chromium launch command
echo "/usr/bin/chromium --noerrdialogs --disable-infobars --force-device-scale-factor=${SCALE_FACTOR} --kiosk ${HOME_ASSISTANT_URL} &" >> ~/panel.sh

# Add appropriate loop based on configuration
if [ "$USE_PIR_SENSOR" = "yes" ]; then
    cat >> ~/panel.sh <<'SCRIPT_PIR'

while true; do
   sleep 300
done
SCRIPT_PIR
elif [ "$USE_MULTI_TAB" = "yes" ]; then
    cat >> ~/panel.sh <<SCRIPT_MULTITAB

while true; do
   xdotool keydown ctrl+Next; xdotool keyup ctrl+Next;
   sleep ${TAB_SWITCH_INTERVAL}
done
SCRIPT_MULTITAB
else
    cat >> ~/panel.sh <<'SCRIPT_SIMPLE'

while true; do
   sleep 300
done
SCRIPT_SIMPLE
fi

# Make script executable
chmod 755 ~/panel.sh

# Step 6: Configure PIR sensor if enabled
if [ "$USE_PIR_SENSOR" = "yes" ]; then
    print_status "Configuring PIR sensor..."
    
    # Check if config.txt exists in new or old location
    if [ -f /boot/firmware/config.txt ]; then
        CONFIG_FILE="/boot/firmware/config.txt"
    elif [ -f /boot/config.txt ]; then
        CONFIG_FILE="/boot/config.txt"
    else
        print_error "Could not find config.txt"
        exit 1
    fi
    
    # Add PIR configuration if not already present
    if ! grep -q "gpio-key,gpio=21" "$CONFIG_FILE"; then
        print_status "Adding PIR sensor configuration to $CONFIG_FILE..."
        echo "" | sudo tee -a "$CONFIG_FILE" > /dev/null
        echo "# Config for PIR sensor" | sudo tee -a "$CONFIG_FILE" > /dev/null
        echo "dtoverlay=gpio-key,gpio=21,active_low=0,gpio_pull=down,label=wakeup,keycode=143" | sudo tee -a "$CONFIG_FILE" > /dev/null
        
        print_warning "PIR Sensor Hardware Connection:"
        echo "  Connect PIR sensor to Raspberry Pi header:"
        echo "  - VIN  -> Pin 1 (3.3V)"
        echo "  - OUT  -> Pin 40 (GPIO 21)"
        echo "  - GND  -> Pin 39 (Ground)"
    else
        print_status "PIR sensor already configured in $CONFIG_FILE"
    fi
fi

# Step 7: Create systemd service
print_status "Creating systemd service..."
sudo bash -c "cat > /lib/systemd/system/panel.service" <<EOF
[Unit]
Description=Chromium Panel
Wants=graphical.target
After=graphical.target

[Service]
Environment=DISPLAY=:0.0
Environment=XAUTHORITY=/home/${CURRENT_USER}/.Xauthority
Type=simple
ExecStart=/bin/bash /home/${CURRENT_USER}/panel.sh
Restart=on-abort
User=${CURRENT_USER}
Group=${CURRENT_USER}

[Install]
WantedBy=graphical.target
EOF

# Step 8: Enable service
print_status "Enabling panel service..."
sudo systemctl daemon-reload
sudo systemctl enable panel.service

# Step 9: Optional - Set text boot mode
read -p "Enable text mode boot (faster, shows boot messages)? (yes/no) [no]: " TEXT_BOOT
TEXT_BOOT=${TEXT_BOOT:-no}

if [ "$TEXT_BOOT" = "yes" ]; then
    print_status "Setting text mode boot (this may take a while)..."
    sudo plymouth-set-default-theme -R text 2>/dev/null || print_warning "Could not set text boot mode"
fi

# Create README
print_status "Creating README file..."
cat > ~/PANEL_README.txt <<EOF
========================================
Raspberry Pi Home Assistant Panel Setup
========================================

Installation completed successfully!

Configuration:
- Home Assistant URL: $HOME_ASSISTANT_URL
- Scale Factor: $SCALE_FACTOR
- PIR Sensor: $USE_PIR_SENSOR
- Multi-tab Mode: $USE_MULTI_TAB
- User: $CURRENT_USER

Important Notes:
1. The system will reboot to apply all changes
2. After reboot, the panel will start automatically
3. Before first use: Log into Home Assistant and check "Keep me logged in"
4. Create a dedicated 'display' user in Home Assistant (non-admin recommended)
5. Configure your preferred dashboard and dark mode settings

Hardware Notes:
EOF

if [ "$USE_PIR_SENSOR" = "yes" ]; then
    cat >> ~/PANEL_README.txt <<EOF
- PIR Sensor is enabled
- Screen will sleep after 10 minutes of no motion
- Movement will wake the screen
- Connect sensor: VIN->Pin1, OUT->Pin40, GND->Pin39

EOF
fi

cat >> ~/PANEL_README.txt <<EOF

Service Management:
- Start panel:   sudo systemctl start panel.service
- Stop panel:    sudo systemctl stop panel.service
- Restart panel: sudo systemctl restart panel.service
- Disable panel: sudo systemctl disable panel.service
- View logs:     sudo journalctl -u panel.service -f

Configuration Files:
- Panel script: ~/panel.sh
- Service file: /lib/systemd/system/panel.service

To modify settings:
1. Stop the service: sudo systemctl stop panel.service
2. Edit ~/panel.sh to change URL, scale factor, etc.
3. Restart: sudo systemctl restart panel.service

Recommended Hardware (from guide):
- Raspberry Pi 4 or 5 (Pi 3B+ minimum)
- 7" touchscreen with piggyback connections
- PIR sensor for motion detection
- Heatsinks for better performance
- 5V DC power supply with barrel connector

Troubleshooting:
- If panel doesn't start: Check logs with 'sudo journalctl -u panel.service -n 50'
- If not logged in: Stop service, open browser manually, log in with "Keep me logged in"
- If screen stays off: Check PIR sensor wiring (if enabled)
- To access desktop: SSH in and run 'sudo systemctl stop panel.service'

Security Note:
This setup is NOT hardened for public use. It's designed for private home use only.
The user has sudo access and the browser can be escaped with keyboard access.

For more information, visit: http://objectifyd.xyz/HomeAssistant/Home_Panel.html

EOF

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Installation Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
print_status "All configuration completed successfully"
echo ""
print_warning "IMPORTANT: Before rebooting, you should:"
echo "  1. Log into Home Assistant via the browser"
echo "  2. Check the 'Keep me logged in' option"
echo "  3. Configure your preferred dashboard view"
echo ""
print_warning "A reboot is required to apply all changes"
echo ""
echo "A README file has been created at: ~/PANEL_README.txt"
echo ""
read -p "Reboot now? (yes/no): " REBOOT_NOW
if [ "$REBOOT_NOW" = "yes" ]; then
    print_status "Rebooting in 5 seconds..."
    sleep 5
    sudo reboot
else
    print_warning "Please reboot manually when ready: sudo reboot"
    echo ""
    print_status "To test before rebooting, SSH in and run: sudo systemctl start panel.service"
fi
