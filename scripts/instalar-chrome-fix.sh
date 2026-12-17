#!/bin/bash
set -e
echo ">>> Instalando Google Chrome de verdade (sem snap)..."
sudo apt-get update
# Baixa Chrome oficial .deb
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/chrome.deb
echo ">>> Instalando .deb..."
sudo apt-get install -y /tmp/chrome.deb 2>&1 || {
  echo "Tentando dpkg..."
  sudo dpkg -i /tmp/chrome.deb || true
  sudo apt-get install -f -y
}
echo ">>> Verificando..."
which google-chrome
which google-chrome-stable
google-chrome --version || google-chrome-stable --version

echo ""
echo "✅ Chrome instalado! Agora rode:"
echo "DISPLAY=:99 google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &"
echo "ou"
echo "DISPLAY=:99 google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &"
