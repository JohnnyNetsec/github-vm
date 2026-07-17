# github-vm

macOS Remote Desktop via ngrok tunnel - Otimizado para VMs

## 🚀 Quick Start

### Para macOS Virtual (Parallels, VMware, UTM)
```bash
chmod +x mac/start-vm-fixed.sh
./mac/start-vm-fixed.sh YOUR_NGROK_TOKEN
./mac/login.sh  # Ver credenciais
```

### Para macOS Físico
```bash
chmod +x mac/start.sh
./mac/start.sh YOUR_NGROK_TOKEN
./mac/login.sh
```

### Via Docker
```bash
docker build -f Dockerfile.macos -t macos-rdp .
docker run -it --rm -p 5900:5900 -p 4040:4040 \
  -e NGROK_TOKEN=YOUR_TOKEN \
  macos-rdp YOUR_NGROK_TOKEN
```

## 🔧 Troubleshooting - Tela Preta

### Problema: Tela preta ao conectar VNC

**Causa em VM:** O macOS virtualizado não renderiza a UI sem estímulo visual.

### ✅ Soluções (em ordem)

**1️⃣ Solução Rápida (no Mac)**
```bash
open -a Finder
open -a Dock
```

**2️⃣ Script automático**
```bash
chmod +x mac/troubleshoot.sh
./mac/troubleshoot.sh
```

**3️⃣ Reiniciar VNC manualmente**
```bash
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -restart -agent -console
```

**4️⃣ Reset permissões de acessibilidade**
```bash
tccutil reset All com.apple.RemoteManagement
```

**5️⃣ Se ainda não funcionar**
- Tentar diferente VNC client (RealVNC, TightVNC)
- Usar Finder (Go > Connect to Server > vnc://ip:5900)
- Reiniciar a VM
- Verificar que VNC está escutando: `netstat -an | grep 5900`

## 📋 Credenciais Padrão

- **Username:** runneradmin
- **Password:** P@ssw0rd!
- **VNC Port:** 5900

## 🔌 Ngrok Setup

1. Criar conta em https://ngrok.com
2. Pegar auth token: https://dashboard.ngrok.com/auth/your-authtoken
3. Passar como argumento ao script:
```bash
./mac/start-vm-fixed.sh YOUR_AUTH_TOKEN
```

## 📁 Arquivos

- `start.sh` - Setup original para Mac físico
- `start-vm-fixed.sh` - **Setup otimizado para VMs (RECOMENDADO)**
- `troubleshoot.sh` - Debug script para tela preta
- `login.sh` - Exibir credenciais e URL ngrok
- `Dockerfile.macos` - Container Docker com macOS

