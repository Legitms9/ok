#!/bin/bash
set -e
# Tenta instalar Waydroid no Codespace (Android no Linux)
# AVISO: Waydroid precisa de kernel binder/ashmem + LXC + systemd + privilégios
# Codespace (VM GitHub) QUASE SEMPRE NÃO TEM isso, então 90% chance de falhar
# Se falhar, use o plano B: docker-android (funciona melhor no Codespace)
# Uso: bash scripts/instalar-waydroid.sh

echo ">>> Verificando requisitos para Waydroid..."
echo "Kernel: $(uname -r)"
ls /dev/binder* 2>&1 || echo "sem /dev/binder (precisa binder_linux)"
ls /dev/ashmem 2>&1 || echo "sem /dev/ashmem"
systemctl --version 2>&1 | head -1 || echo "sem systemctl"
which lxc-start 2>&1 || echo "sem LXC"
docker --version 2>&1 || echo "sem docker"
echo ""

if [ ! -e /dev/binder ] && [ ! -e /dev/binderfs ]; then
  echo "⚠️ Seu Codespace NÃO tem binder (módulo do kernel Android)"
  echo "Waydroid provavelmente NÃO vai funcionar aqui (limitação da VM GitHub, não tem como ativar sem privilégio root no host)"
  echo ""
  echo "👉 Recomendo pular direto pro Plano B (Android via Docker, funciona no Codespace):"
  echo "   bash scripts/android-docker.sh"
  echo ""
  read -p "Quer tentar Waydroid mesmo assim? (s/n): " TRY
  if [[ "$TRY" != "s" && "$TRY" != "S" ]]; then
    echo "Cancelado. Rode o plano B: bash scripts/android-docker.sh"
    exit 0
  fi
fi

echo ">>> Adicionando repositório Waydroid..."
sudo apt-get update
sudo apt-get install -y curl ca-certificates lxc
curl -s https://repo.waydro.id/waydroid.gpg -o /tmp/waydroid.gpg 2>&1 | head -3 || wget -qO /tmp/waydroid.gpg https://repo.waydro.id/waydroid.gpg || true
sudo install -D -o root -g root /tmp/waydroid.gpg /usr/share/keyrings/waydroid.gpg 2>/dev/null || true
# Tenta adicionar repo (Ubuntu/Debian)
. /etc/os-release
echo "deb [signed-by=/usr/share/keyrings/waydroid.gpg] https://repo.waydro.id/ $VERSION_CODENAME main" | sudo tee /etc/apt/sources.list.d/waydroid.list
sudo apt-get update

echo ">>> Instalando Waydroid..."
sudo apt-get install -y waydroid 2>&1 | tail -20 || {
  echo "❌ Falha ao instalar waydroid via apt. Seu Ubuntu pode não ter suporte."
  exit 1
}

echo ">>> Inicializando Waydroid (baixa imagem Android ~1GB)..."
sudo waydroid init -s GAPPS 2>&1 | tail -20 || sudo waydroid init 2>&1 | tail -20 || echo "init falhou (binder?)"

echo ">>> Tentando iniciar..."
sudo systemctl start waydroid-container 2>&1 | tail -10 || sudo waydroid container restart 2>&1 | tail -10 || true
sleep 3
waydroid session start 2>&1 | tail -10 &
sleep 5
waydroid show-full-ui 2>&1 | tail -10 &
waydroid status 2>&1 | cat || true

echo ""
echo "Se aparecer 'WayDroid session is RUNNING', funcionou!"
echo "Se der erro binder/LXC, infelizmente seu Codespace não suporta Waydroid (normal)."
echo "Plano B garantido: bash scripts/android-docker.sh"
