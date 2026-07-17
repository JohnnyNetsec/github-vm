#!/bin/bash
# macOS RDP Setup - Funciona em VMs e físico

echo "🖥️  macOS RDP Setup"
echo "===================="

# 1. Disable spotlight
echo "[1/8] Desabilitando Spotlight..."
sudo mdutil -i off -a > /dev/null 2>&1

# 2. Create user account
echo "[2/8] Criando usuário..."
sudo dscl . -create /Users/rdpadmin
sudo dscl . -create /Users/rdpadmin UserShell /bin/bash
sudo dscl . -create /Users/rdpadmin RealName RDP_Admin
sudo dscl . -create /Users/rdpadmin UniqueID 1001
sudo dscl . -create /Users/rdpadmin PrimaryGroupID 80
sudo dscl . -create /Users/rdpadmin NFSHomeDirectory /Users/rdpadmin
sudo dscl . -passwd /Users/rdpadmin P@ssw0rd!
sudo dscl . -append /Groups/admin GroupMembership rdpadmin
sudo createhomedir -c -u rdpadmin > /dev/null 2>&1

# 3. Enable Remote Login (SSH) - Required for RDP
echo "[3/8] Habilitando SSH (Remote Login)..."
sudo systemsetup -setremotelogin on 2>/dev/null || \
  sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist 2>/dev/null || true

# 4. Enable ARD (Apple Remote Desktop)
echo "[4/8] Habilitando Apple Remote Desktop..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -activate \
  -configure \
  -allowAccessFor -allUsers \
  -privs -all

# 5. Set VNC password (for ARD compatibility)
echo "[5/8] Configurando senha..."
echo rdpadmin | perl -we 'BEGIN { @k = unpack "C*", pack "H*", "1734516E8BA8C5E2FF1C39567390ADCA"}; $_ = <>; chomp; s/^(.{8}).*/$1/; @p = unpack "C*", $_; foreach (@k) { printf "%02X", $_ ^ (shift @p || 0) }; print "\n"' | sudo tee /Library/Preferences/com.apple.VNCSettings.txt > /dev/null

# 6. Restart ARD with console mode
echo "[6/8] Reiniciando Remote Desktop..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart \
  -restart -agent -console
sleep 2

# 7. Start UI elements
echo "[7/8] Iniciando interface..."
open -a Finder
open -a Dock
sleep 2

# 8. Install ngrok and setup tunnel
echo "[8/8] Configurando ngrok..."
if ! command -v ngrok &> /dev/null; then
  brew install --cask ngrok
fi

if [ -z "$1" ]; then
  echo ""
  echo "⚠️  Ngrok auth token não fornecido!"
  echo "   Use: $0 <ngrok-token>"
else
  ngrok authtoken "$1"
  echo "   Iniciando túnel RDP via ngrok..."
  ngrok tcp 5900 --region=in --remote-addr=127.0.0.1 &
  sleep 2
fi

echo ""
echo "✅ Setup completo!"
echo "=================="
echo "Username: rdpadmin"
echo "Password: P@ssw0rd!"
echo ""
echo "VNC Status:"
netstat -an | grep 5900 | grep LISTEN && echo "  ✓ VNC/RDP escutando em 5900" || echo "  ✗ Não está escutando!"
echo ""
echo "Para obter URL ngrok:"
echo "  ./mac/login.sh"
