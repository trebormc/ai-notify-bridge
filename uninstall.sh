#!/bin/bash
# Uninstall ai-notify-bridge

set -e

echo "Uninstalling ai-notify-bridge..."

# Stop and disable service
systemctl --user stop ai-notify.service 2>/dev/null || true
systemctl --user disable ai-notify.service 2>/dev/null || true

# Remove files
rm -f ~/.local/bin/ai-notify-bridge.py
rm -f ~/.local/bin/ai-notify
rm -f ~/.config/systemd/user/ai-notify.service
rm -f ~/.local/state/ai-notify-bridge.pid

systemctl --user daemon-reload 2>/dev/null || true

echo "ai-notify-bridge uninstalled."
