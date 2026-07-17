#!/bin/bash
# macOS VM VNC Fix - Específico para máquinas virtuais (Parallels, VMware, UTM, etc)

echo "🖥️  macOS VM - VNC Setup"
echo "========================="

# 1. Disable spotlight (slow on VMs)
echo "[1/10] Desabilitando Spotlight..."
sudo mdutil -i off -a > /dev/null 2>&1

# 2. Create user
echo "[2/10] Criando usuário runneradmin..."
sudo dscl . -create /Users/runneradmin
sudo dscl . -create /Users/runneradmin UserShell /bin/bash
sudo dscl . -create /Users/runneradmin RealName Runner_Admin
sudo dscl . -create /Users/runneradmin UniqueID 1001
sudo dscl . -create /Users/runneradmin PrimaryGroupID 80
sudo dscl . -create /Users/runneradmin NFSHomeDirectory /Users/runneradmin
sudo dscl . -passwd /Users/runneradmin P@ssw0rd!
sudo dscl . -append /Groups/admin GroupMembership runneradmin
sudo createhomedir -c -u runneradmin > /dev/null 2>&1

# 3. Enable VNC with proper settings
echo "[3/10] Habilitando Apple Remote Desktop (VNC)..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -activate \
  -configure \
  -allowAccessFor -allUsers \
  -privs -all

# 4. Set VNC password
echo "[4/10] Configurando senha VNC..."
echo runneradmin | perl -we 'BEGIN { @k = unpack "C*", pack "H*", "1734516E8BA8C5E2FF1C39567390ADCA"}; $_ = <>; chomp; s/^(.{8}).*/$1/; @p = unpack "C*", $_; foreach (@k) { printf "%02X", $_ ^ (shift @p || 0) }; print "\n"' | sudo tee /Library/Preferences/com.apple.VNCSettings.txt > /dev/null

# 5. Enable VNC legacy support
echo "[5/10] Ativando VNC legacy..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -configure \
  -clientopts \
  -setvnclegacy -vnclegacy yes

# 6. Restart ARD agent
echo "[6/10] Reiniciando Apple Remote Desktop..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -restart -agent -console
sleep 3

# 7. Force start Finder (critical for VM)
echo "[7/10] Iniciando Finder e UI..."
launchctl load -w /System/Library/LaunchAgents/com.apple.Finder.plist 2>/dev/null || true
launchctl load -w /System/Library/LaunchAgents/com.apple.Dock.plist 2>/dev/null || true
sleep 2

# 8. Activate display (VM workaround)
echo "[8/10] Ativando display..."
open -a Finder
open -a Dock
open -a System\ Preferences 2>/dev/null || open -a System\ Settings 2>/dev/null || true
sleep 3

# 9. Activate VNC
echo "[9/10] Ativando VNC..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -activate
sleep 2

# 10. Install and configure ngrok
echo "[10/10] Configurando ngrok..."
if ! command -v ngrok &> /dev/null; then
  echo "  -> Instalando ngrok..."
  brew install --cask ngrok 2>/dev/null || brew tap ngrok/ngrok && brew install ngrok
fi

# Configure ngrok
if [ -z "$1" ]; then
  echo "⚠️  Ngrok auth token não fornecido!"
  echo "   Use: $0 <ngrok-token>"
else
  ngrok authtoken "$1"
  echo "  -> Iniciando túnel ngrok..."
  ngrok tcp 5900 --region=in &
  sleep 2
fi

# Verify everything is working
echo ""
echo "✅ Setup completo!"
echo "========================="
echo "Username: runneradmin"
echo "Password: P@ssw0rd!"
echo ""
echo "VNC Status:"
netstat -an | grep 5900 | grep LISTEN && echo "  ✓ VNC escutando em 5900" || echo "  ✗ VNC não está escutando!"
echo ""
echo "Para obter URL ngrok:"
echo "  curl -s http://localhost:4040/api/tunnels | jq '.tunnels[0].public_url'"
