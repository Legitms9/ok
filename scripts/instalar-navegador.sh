#!/bin/bash
set -e

# Script UNICO para ter navegador no GitHub Codespace
# Funciona com Chromium e Firefox + acesso remoto via noVNC (abre no seu navegador normal)
# Uso: bash scripts/instalar-navegador.sh
# Depois: bash scripts/abrir-navegador.sh [chromium|firefox]

echo ">>> Atualizando pacotes..."
sudo apt-get update

echo ">>> Instalando dependências (Xvfb, Fluxbox, noVNC, etc)..."
sudo apt-get install -y \
  xvfb \
  x11vnc \
  fluxbox \
  net-tools \
  curl \
  wget \
  novnc \
  websockify \
  dbus-x11

# Tenta instalar Chromium e Firefox (um dos dois vai funcionar dependendo da distro)
echo ">>> Instalando navegadores..."
# Chromium
sudo apt-get install -y chromium-browser chromium 2>&1 || sudo apt-get install -y chromium-browser 2>&1 || echo "Chromium via apt falhou, tentando snap/flatpak alternativo..."

# Firefox ESR é melhor para Codespace (sem snap)
sudo apt-get install -y firefox-esr 2>&1 || sudo apt-get install -y firefox 2>&1 || echo "Firefox via apt falhou"

# Fallback: se nada instalou, instala chromium via deb direto (Debian/Ubuntu)
if ! command -v chromium &>/dev/null && ! command -v chromium-browser &>/dev/null && ! command -v firefox &>/dev/null && ! command -v firefox-esr &>/dev/null; then
  echo ">>> Nenhum navegador encontrado, instalando Chromium via download direto..."
  wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/chrome.deb || true
  sudo apt-get install -y /tmp/chrome.deb || sudo dpkg -i /tmp/chrome.deb || sudo apt-get install -f -y
fi

echo ""
echo ">>> Verificando o que foi instalado:"
which chromium-browser && echo "OK chromium-browser: $(which chromium-browser)" || echo "sem chromium-browser"
which chromium && echo "OK chromium: $(which chromium)" || echo "sem chromium"
which google-chrome && echo "OK google-chrome: $(which google-chrome)" || echo "sem google-chrome"
which firefox && echo "OK firefox: $(which firefox)" || echo "sem firefox"
which firefox-esr && echo "OK firefox-esr: $(which firefox-esr)" || echo "sem firefox-esr"
which novnc 2>&1; which websockify 2>&1; ls /usr/share/novnc/utils/launch.sh 2>&1 || ls /usr/share/novnc/utils/novnc_proxy 2>&1 || echo "novnc check"

echo ""
echo "✅ Instalação concluída!"
echo "Agora execute: bash scripts/abrir-navegador.sh [chromium|firefox]"
echo "Ex: bash scripts/abrir-navegador.sh chromium"
