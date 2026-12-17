#!/bin/bash
set -e
# Roda Kali Linux completo via Docker + noVNC (mais limpo que instalar no Ubuntu)
# Uso: bash scripts/kali-docker-desktop.sh
# Acessa em: https://SEU-CODESPACE-6081.app.github.dev/vnc.html?autoconnect=1

KALI_PORT="6081"
VNC_PORT="5901"
echo ">>> Iniciando Kali Docker desktop na porta $KALI_PORT..."

if ! command -v docker &>/dev/null; then
  echo "❌ Docker não disponível neste Codespace. Use bash scripts/instalar-kali-nethunter.sh leve"
  exit 1
fi

docker rm -f kali-desktop 2>/dev/null || true

# Usa imagem kalilinux/kali-rolling com XFCE + noVNC já pronta (kasm)
# Alternativas: kalilinux/kali-rolling + manual, ou kasmweb/kali
echo ">>> Baixando imagem Kali (pode demorar na primeira vez)..."
docker pull kasmweb/kali-rolling-desktop:1.15.0 2>&1 | tail -5 || docker pull kalilinux/kali-rolling 2>&1 | tail -5 || true

# Tenta Kasm Kali (já vem com noVNC pronto)
if docker images | grep -q "kasmweb/kali"; then
  echo ">>> Iniciando Kasm Kali..."
  docker run -d --name kali-desktop --shm-size=2g -p $KALI_PORT:6901 kasmweb/kali-rolling-desktop:1.15.0
  sleep 5
  if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
    echo "✅ KALI RODANDO!"
    echo "Acesse: https://${CODESPACE_NAME}-${KALI_PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/"
    echo "Usuário: kasm_user | Senha: password"
  else
    echo "✅ Kali rodando na porta $KALI_PORT - vá em PORTS > $KALI_PORT > 🌐"
  fi
  docker logs kali-desktop 2>&1 | tail -20 || true
  exit 0
fi

# Fallback: Kali rolling manual
echo ">>> Iniciando Kali manual com XFCE..."
docker run -d --name kali-desktop --shm-size=2g -p $KALI_PORT:6080 -p $VNC_PORT:5900 kalilinux/kali-rolling bash -c "
apt-get update && apt-get install -y kali-desktop-xfce x11vnc xvfb novnc websockify fluxbox sudo dbus-x11 nmap metasploit-framework
mkdir -p /tmp
export DISPLAY=:99
Xvfb :99 -screen 0 1280x800x24 &
sleep 1
fluxbox -display :99 &
x11vnc -display :99 -nopw -listen 0.0.0.0 -rfbport 5900 -forever -shared -bg
/usr/share/novnc/utils/novnc_proxy --vnc localhost:5900 --listen 6080 &
sleep infinity
"
sleep 5
docker logs kali-desktop 2>&1 | tail -20
echo "Acesse porta $KALI_PORT"
