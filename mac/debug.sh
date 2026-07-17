#!/bin/bash
# Debug script para descobrir por que VNC não renderiza

echo "🔍 DEBUG - macOS VNC Black Screen"
echo "===================================="
echo ""

# 1. Check if user logged in
echo "1️⃣  Usuários logados:"
who
echo ""

# 2. Check VNC process
echo "2️⃣  Processo VNC:"
ps aux | grep -i "ard\|vnc\|remote" | grep -v grep
echo ""

# 3. Check if VNC is listening
echo "3️⃣  VNC escutando:"
netstat -an | grep 5900 || echo "❌ Nada em 5900"
echo ""

# 4. Check Finder process
echo "4️⃣  Finder process:"
ps aux | grep -i finder | grep -v grep || echo "❌ Finder não está rodando"
echo ""

# 5. Check Dock process
echo "5️⃣  Dock process:"
ps aux | grep -i dock | grep -v grep || echo "❌ Dock não está rodando"
echo ""

# 6. Check loginwindow (critical!)
echo "6️⃣  LoginWindow (UI renderization):"
ps aux | grep -i loginwindow | grep -v grep || echo "❌ LoginWindow não está rodando"
echo ""

# 7. Check WindowServer (manages display)
echo "7️⃣  WindowServer (display management):"
ps aux | grep -i windowserver | grep -v grep || echo "❌ WindowServer não está rodando"
echo ""

# 8. Check Console User
echo "8️⃣  Console user (quem controla display):"
stat -f %Su /dev/console
echo ""

# 9. Check ARD status
echo "9️⃣  ARD Agent status:"
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -test
echo ""

# 10. Check launchd agents
echo "🔟 Launchd agents for current user:"
launchctl list | grep -i "finder\|dock\|loginwindow"
echo ""

echo "===================================="
echo "RESUMO:"
echo "- Se Finder/Dock não estão rodando = tela preta"
echo "- Se WindowServer não está = sem UI"
echo "- Se console user é root = problema de display"
