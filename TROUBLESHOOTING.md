# 🔧 Black Screen Troubleshooting

Se você está vendo tela preta ao conectar VNC, siga este guia.

## ⚡ Quick Fix (execute no Mac conectado via VNC)

### Passo 1: Abrir terminal via SSH
```bash
ssh runneradmin@NGROK_HOST -p NGROK_PORT
```

### Passo 2: Executar fix agressivo
```bash
chmod +x mac/aggressive-fix.sh
sudo -u runneradmin ./mac/aggressive-fix.sh
```

### Passo 3: Reconectar VNC
Desconecte e reconecte VNC. Deverá ver Finder agora.

## 🔍 Debugar Problema

### 1. Ver o que está rodando:
```bash
ps aux | grep -i finder
ps aux | grep -i dock
ps aux | grep -i windowserver
```

**Se não aparecerem = problema.**

### 2. Verificar VNC listening:
```bash
netstat -an | grep 5900
# Deve aparecer LISTEN
```

**Se não aparecer = VNC desligado.**

### 3. Verificar usuário do console:
```bash
stat -f %Su /dev/console
# Deve ser: runneradmin (não root!)
```

**Se for root = UI não renderiza.**

### 4. Forçar inicialização:
```bash
# Como runneradmin, não root!
sudo -u runneradmin launchctl load -w /System/Library/LaunchAgents/com.apple.Finder.plist
sudo -u runneradmin open -a Finder
```

## 🚨 Problema Comum: Console User é Root

**Sintoma:** Tela preta mesmo com VNC conectando

**Causa:** VNC rodando como root, mas Finder/Dock rodam como user normal

**Solução:**
```bash
# Check current console user
stat -f %Su /dev/console

# Se for root, fazer login gráfico como runneradmin:
# 1. Conectar fisicamente ao Mac (video local)
# 2. OU reiniciar Mac
```

## 📋 Checklist Completo

- [ ] VNC escutando em 5900? `netstat -an | grep 5900`
- [ ] Finder rodando? `ps aux | grep Finder`
- [ ] Dock rodando? `ps aux | grep Dock`  
- [ ] WindowServer rodando? `ps aux | grep WindowServer`
- [ ] Console user é runneradmin? `stat -f %Su /dev/console`
- [ ] ARD respondendo? `sudo kickstart -test`

Se tudo passar no checklist = deve funcionar!

## 🔴 Se Nada Funcionar

### Opção 1: Reiniciar VNC Service
```bash
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -restart -agent -console
sleep 3
./mac/login.sh
```

### Opção 2: Reiniciar Mac (se possível)
```bash
sudo reboot
```

### Opção 3: Usar SSH tunnel em vez de VNC
```bash
# Tunnelizar X11 via SSH
ssh -X runneradmin@ngrok_host -p ngrok_port
open -a Finder
```

## 📞 Support

Se nenhuma solução funcionar:
1. Executar: `./mac/debug.sh` 
2. Enviar output completo
3. Incluir: macOS version, VM type (Parallels/VMware/UTM), VNC client usado
