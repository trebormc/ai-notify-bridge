#!/bin/bash
# Install ai-notify-bridge — Desktop notification bridge for DDEV AI containers.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/trebormc/ai-notify-bridge/main/install.sh | bash
#
# This installs:
#   ~/.local/bin/ai-notify-bridge.py   (Python HTTP server)
#   ~/.local/bin/ai-notify             (CLI management script)
#   ~/.config/systemd/user/ai-notify.service  (auto-start on login)

set -e

REPO_URL="https://raw.githubusercontent.com/trebormc/ai-notify-bridge/main"

echo "Installing ai-notify-bridge..."
echo ""

# Check dependencies
missing=()
command -v python3 &>/dev/null || missing+=("python3")
command -v notify-send &>/dev/null || missing+=("notify-send (libnotify-bin)")
command -v paplay &>/dev/null || missing+=("paplay (pulseaudio-utils)")

if [ ${#missing[@]} -gt 0 ]; then
    echo "Missing dependencies: ${missing[*]}"
    echo "Install with: sudo apt install libnotify-bin pulseaudio-utils python3"
    exit 1
fi

# Create directories
mkdir -p ~/.local/bin
mkdir -p ~/.local/state
mkdir -p ~/.config/systemd/user

# Download files
echo "Downloading ai-notify-bridge.py..."
curl -fsSL "$REPO_URL/ai-notify-bridge.py" -o ~/.local/bin/ai-notify-bridge.py
chmod +x ~/.local/bin/ai-notify-bridge.py

echo "Downloading ai-notify CLI..."
curl -fsSL "$REPO_URL/ai-notify" -o ~/.local/bin/ai-notify
chmod +x ~/.local/bin/ai-notify

echo "Downloading systemd service..."
curl -fsSL "$REPO_URL/ai-notify.service" -o ~/.config/systemd/user/ai-notify.service

# Enable and start the service
systemctl --user daemon-reload
systemctl --user enable ai-notify.service
systemctl --user start ai-notify.service

sleep 1

# Verify
if systemctl --user is-active ai-notify.service &>/dev/null; then
    echo ""
    echo "ai-notify-bridge installed and running."
    echo ""
    echo "  Status:    systemctl --user status ai-notify"
    echo "  Stop:      ai-notify stop  (or systemctl --user stop ai-notify)"
    echo "  Test:      ai-notify test"
    echo "  Uninstall: ai-notify-uninstall  (or run the commands below)"
    echo ""
    echo "The bridge starts automatically on login. All DDEV AI containers"
    echo "(OpenCode, Claude Code, Ralph) will send notifications to port 5454."
else
    echo ""
    echo "Files installed but systemd service failed to start."
    echo "You can start manually with: ai-notify start"
fi
