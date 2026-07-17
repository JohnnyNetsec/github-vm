#!/bin/bash
# Aggressive fix for macOS VM VNC black screen

echo "🔧 Aggressive VNC Black Screen Fix"
echo "===================================="

# Must run as the user who owns the display, not root
if [ "$USER" = "root" ]; then
  echo "❌ Erro: Este script NÃO deve rodar como root!"
  echo "   Execute como: sudo -u rdpadmin ./mac/aggressive-fix.sh"
  exit 1
fi

echo "Running as user: $USER"
echo ""

# 1. Kill and restart Finder
echo "[1] Restarting Finder..."
killall Finder 2>/dev/null || true
sleep 1
open -a Finder
sleep 2

# 2. Kill and restart Dock
echo "[2] Restarting Dock..."
killall Dock 2>/dev/null || true
sleep 1
open -a Dock
sleep 2

# 3. Open System Preferences to trigger UI
echo "[3] Opening System Preferences..."
open -a System\ Preferences 2>/dev/null || open -a System\ Settings 2>/dev/null || true
sleep 2

# 4. Click the desktop to activate
echo "[4] Activating desktop..."
osascript -e 'activate application "Finder"'
sleep 1

# 5. Move mouse to wake up display (if using VM)
echo "[5] Triggering display..."
osascript -e 'tell application "System Events" to key code 234' 2>/dev/null || true

# 6. Restart VNC
echo "[6] Restarting VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -restart -agent -console
sleep 2

# 7. Activate VNC
echo "[7] Activating VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -activate
sleep 1

echo ""
echo "✅ Done! Try connecting VNC now."
echo ""
ps aux | grep -i finder | grep -v grep && echo "✓ Finder is running" || echo "✗ Finder not running"
ps aux | grep -i dock | grep -v grep && echo "✓ Dock is running" || echo "✗ Dock not running"
netstat -an | grep 5900 | grep LISTEN && echo "✓ VNC listening on 5900" || echo "✗ VNC not listening"
