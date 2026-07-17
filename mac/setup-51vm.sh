#!/bin/bash
# macOS VNC Setup baseado no método 51vm.html que funciona
# https://blog.51vm.html/2024/02/rdp-connect-to-your-github-action-vm.html

echo "🖥️  macOS VNC Setup (51vm.html method)"
echo "======================================"

# Download dependencies
curl -s -o login.sh -L "https://raw.githubusercontent.com/JohnnyNetsec/github-vm/main/mac/login.sh"

# Disable spotlight indexing (slow on VMs)
echo "[1/10] Disabling Spotlight..."
sudo mdutil -i off -a > /dev/null 2>&1

# Create new account
echo "[2/10] Creating user account..."
sudo dscl . -create /Users/runneradmin
sudo dscl . -create /Users/runneradmin UserShell /bin/bash
sudo dscl . -create /Users/runneradmin RealName Runner_Admin
sudo dscl . -create /Users/runneradmin UniqueID 1001
sudo dscl . -create /Users/runneradmin PrimaryGroupID 80
sudo dscl . -create /Users/runneradmin NFSHomeDirectory /Users/runneradmin
sudo dscl . -passwd /Users/runneradmin P@ssw0rd!
sudo dscl . -append /Groups/admin GroupMembership runneradmin
sudo createhomedir -c -u runneradmin > /dev/null 2>&1

# Enable VNC
echo "[3/10] Enabling Apple Remote Desktop..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -activate \
  -configure \
  -allowAccessFor -allUsers \
  -privs -all

# Set VNC password
echo "[4/10] Setting VNC password..."
echo runnerrdp | perl -we 'BEGIN { @k = unpack "C*", pack "H*", "1734516E8BA8C5E2FF1C39567390ADCA"}; $_ = <>; chomp; s/^(.{8}).*/$1/; @p = unpack "C*", $_; foreach (@k) { printf "%02X", $_ ^ (shift @p || 0) }; print "\n"' | sudo tee /Library/Preferences/com.apple.VNCSettings.txt > /dev/null

# Configure legacy VNC
echo "[5/10] Configuring legacy VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -configure \
  -clientopts \
  -setvnclegacy -vnclegacy yes

# Restart VNC
echo "[6/10] Restarting VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -restart -agent -console
sleep 3

# CRITICAL: Start Finder and Desktop rendering
echo "[7/10] Starting Finder and Desktop UI..."
launchctl load -w /System/Library/LaunchAgents/com.apple.Finder.plist 2>/dev/null || true
launchctl load -w /System/Library/LaunchAgents/com.apple.Dock.plist 2>/dev/null || true
sleep 1

# Open Finder explicitly (forces rendering)
open -a Finder
sleep 2

# Activate VNC again
echo "[8/10] Activating VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -activate
sleep 2

# Install ngrok
echo "[9/10] Installing ngrok..."
if ! command -v ngrok &> /dev/null; then
  brew install --cask ngrok 2>/dev/null || true
fi

# Configure and start ngrok
echo "[10/10] Configuring ngrok..."
if [ -z "$1" ]; then
  echo ""
  echo "⚠️  Ngrok auth token not provided!"
  echo "   Usage: $0 <ngrok-authtoken>"
  echo ""
  echo "Get your token at: https://dashboard.ngrok.com/auth/your-authtoken"
else
  ngrok authtoken "$1"
  echo "Starting ngrok tunnel..."
  ngrok tcp 5900 --region=in &
  sleep 2
fi

echo ""
echo "✅ Setup complete!"
echo "=================="
echo "Username: runneradmin"
echo "Password: P@ssw0rd!"
echo ""
echo "Check connection info:"
echo "  ./mac/login.sh"
echo ""
echo "If black screen:"
echo "  ./mac/aggressive-fix.sh"
