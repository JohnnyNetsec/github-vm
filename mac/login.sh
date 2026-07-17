#!/bin/bash
echo "========================================="
echo "🔌 macOS VNC Connection Info"
echo "========================================="
echo ""

# Get ngrok URL
NGROK_URL=$(curl -s http://localhost:4040/api/tunnels 2>/dev/null | grep -o '"public_url":"[^"]*' | head -1 | sed 's/"public_url":"//')

if [ -z "$NGROK_URL" ]; then
  echo "❌ Ngrok não está rodando!"
  echo ""
  echo "Local VNC:"
  echo "  URL: vnc://localhost:5900"
  echo ""
  else
  echo "✅ Ngrok Tunnel:"
  echo "  URL: $NGROK_URL"
  # Extract host and port from ngrok URL
  HOST=$(echo $NGROK_URL | sed 's/tcp:\/\///' | cut -d: -f1)
  PORT=$(echo $NGROK_URL | sed 's/.*://')
  echo "  HOST: $HOST"
  echo "  PORT: $PORT"
  echo ""
fi

echo "Credenciais:"
echo "  Username: runneradmin"
echo "  Password: P@ssw0rd!"
echo ""
echo "📝 VNC Clients compatíveis:"
echo "  • Finder (Mac): Go > Connect to Server"
echo "  • RealVNC Viewer"
echo "  • TightVNC"
echo "  • Microsoft Remote Desktop (com plugin)"
echo ""
echo "Se ficar tela preta:"
echo "  ./mac/troubleshoot.sh"
echo "========================================="

