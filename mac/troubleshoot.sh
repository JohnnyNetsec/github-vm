#!/bin/bash
# Troubleshoot macOS VNC Black Screen Issue

echo "🔧 VNC Troubleshooting Script"
echo "=============================="

# Check VNC is running
echo "1. Checking VNC status..."
ps aux | grep -i vnc | grep -v grep || echo "❌ VNC not running"

# Check ARD Agent
echo -e "\n2. Checking Apple Remote Desktop..."
sudo launchctl list | grep -i "ard" || echo "❌ ARD not loaded"

# Kill and restart VNC service
echo -e "\n3. Restarting VNC service..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -stop
sleep 2
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -activate -configure -allowAccessFor -allUsers -privs -all
sleep 2

# Start Finder explicitly
echo -e "\n4. Starting Finder..."
open -a Finder
sleep 2

# Start Dock
echo -e "\n5. Starting Dock..."
open -a Dock
sleep 2

# Grant accessibility permissions
echo -e "\n6. Setting accessibility permissions..."
tccutil reset All com.apple.RemoteManagement 2>/dev/null || true

# Restart VNC again
echo -e "\n7. Final VNC restart..."
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -restart -agent -console
sleep 3

# Test connection
echo -e "\n8. Testing VNC on localhost:5900..."
nc -zv localhost 5900 && echo "✅ VNC is listening" || echo "❌ VNC not responding"

echo -e "\n✅ Troubleshooting complete! Try connecting again."
