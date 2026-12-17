#!/bin/bash
set -e
# Instala DESKTOP COMPLETO no Codespace (XFCE4 + noVNC) - bem mais bonito que Fluxbox
# Uso: bash scripts/instalar-desktop.sh
# Depois: bash scripts/abrir-desktop.sh

echo ">>> Atualizando..."
sudo apt-get update

echo ">>> Instalando Desktop XFCE4 (pode demorar 2-4 min na primeira vez)..."
sudo apt-get install -y \
  xfce4 \
  xfce4-terminal \
  xfce4-goodies \
  thunar \
  mousepad \
  dbus-x11 \
  xvfb \
  x11vnc \
  novnc \
  websockify \
  net-tools \
  curl \
  wget \
  sudo

# Instala navegadores também
echo ">>> Instalando navegadores..."
sudo apt-get install -y chromium-browser firefox-esr 2>&1 || true
sudo apt-get install -y chromium firefox 2>&1 || true
# fallback chrome deb
if ! command -v chromium-browser &>/dev/null && ! command -v chromium &>/dev/null && ! command -v google-chrome &>/dev/null; then
  wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/chrome.deb || true
  sudo apt-get install -y /tmp/chrome.deb || sudo dpkg -i /tmp/chrome.deb || sudo apt-get install -f -y || true
fi

# Instala extras úteis pro desktop
sudo apt-get install -y \
  firefox-esr \
  thunar-archive-plugin \
  file-roller \
  xfce4-screenshooter \
  htop \
  nano \
  git 2>&1 | tail -20 || true

echo ""
echo "✅ Desktop XFCE4 instalado!"
which xfce4-session && echo "xfce4 OK"
which chromium-browser || which chromium || which google-chrome || which firefox-esr || which firefox
echo ""
echo "Agora rode: bash scripts/abrir-desktop.sh"
