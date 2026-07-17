# github-vm

macOS Remote Desktop via ngrok tunnel - Otimizado para VMs com RDP

## 🚀 Quick Start - RDP (Recomendado)

### Para macOS Virtual ou Físico
```bash
chmod +x mac/start-rdp.sh
./mac/start-rdp.sh YOUR_NGROK_TOKEN
./mac/login.sh  # Ver credenciais e URL
```

### Conectar via RDP Client
- **Mac:** Sistema > Compartilhamento > Acesso Remoto > Remote Desktop
- **Windows:** Usar cliente RDP com ngrok tunnel
- **Linux:** `rdesktop host:port`

## 🔧 Por que RDP e não VNC?

| Aspecto | VNC | RDP |
|--------|-----|-----|
| **Tela preta em VM** | ❌ Comum | ✅ Raro |
| **Performance** | Lento | Rápido |
| **Qualidade** | Baixa | Alta |
| **Suporte nativo macOS** | Não | ✅ ARD integrado |

## ✅ RDP vs VNC - Troubleshooting

Se usar **RDP** (recomendado):
- Raramente tela preta
- Melhor performance
- Melhor qualidade de imagem

Se usar **VNC** (alternativa):
```bash
./mac/start.sh YOUR_NGROK_TOKEN  # Versão VNC original
./mac/troubleshoot.sh  # Se tela ficar preta
```

## 📋 Credenciais

- **Username:** rdpadmin (para RDP) ou runneradmin (para VNC)
- **Password:** P@ssw0rd!
- **RDP Port:** 5900 (via ngrok)
- **SSH Port:** 22

## 📁 Arquivos

- `start-rdp.sh` - **RDP Setup (RECOMENDADO)**
- `start.sh` - VNC original
- `start-vm-fixed.sh` - VNC otimizado para VM
- `troubleshoot.sh` - Debug para problemas
- `login.sh` - Mostrar credenciais/URL ngrok

## 🔌 Ngrok Setup

1. Criar conta: https://ngrok.com
2. Pegar token: https://dashboard.ngrok.com/auth/your-authtoken
3. Executar:
```bash
./mac/start-rdp.sh YOUR_AUTH_TOKEN
```

## 🐳 Via Docker

```bash
docker build -f Dockerfile.macos -t macos-rdp .
docker run -it --rm -p 5900:5900 -p 4040:4040 \
  macos-rdp YOUR_NGROK_TOKEN
```

