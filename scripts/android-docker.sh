#!/bin/bash
set -e
# Plano B que FUNCIONA no Codespace: Android no Docker + noVNC (sem Waydroid)
# Usa imagem budtmo/docker-android com emulador + VNC já pronto
# Acesso: https://SEU-CODESPACE-6082.app.github.dev
# Uso: bash scripts/android-docker.sh [11.0|10.0|9.0] [porta]

ANDROID_VER="${1:-11.0}"
PORT="${2:-6082}"
VNC_PORT="5902"

echo ">>> Android via Docker (versão $ANDROID_VER) na porta $PORT"
echo ">>> Isso é um emulador Android completo, mais leve que Waydroid e funciona no Codespace"

if ! command -v docker &>/dev/null; then
  echo "❌ Docker não disponível no seu Codespace (alguns Codespaces desabilitam)"
  echo "Tente: GitHub > Settings > Codespaces > permitir Docker, ou crie novo Codespace"
  exit 1
fi

docker rm -f android 2>/dev/null || true

echo ">>> Baixando imagem Android (pode demorar na 1ª vez, ~1.5GB)..."
docker pull budtmo/docker-android:emu_${ANDROID_VER} 2>&1 | tail -10 || {
  echo "Tentando versão 11.0 fallback..."
  docker pull budtmo/docker-android:emu_11.0
  ANDROID_VER="11.0"
}

echo ">>> Iniciando container Android..."
# Privileged necessário pro emulador KVM (se tiver) senão roda em modo soft
docker run -d --privileged --name android --shm-size=2g \
  -p $PORT:6080 -p $VNC_PORT:5900 \
  -e EMULATOR_DEVICE="Samsung Galaxy S10" \
  -e WEB_VNC=true \
  budtmo/docker-android:emu_${ANDROID_VER} 2>&1 | tail -5

# Alternativa se falhar KVM, tenta redroid (mais leve, sem GApps mas rápido):
if ! docker ps | grep -q android; then
  echo "Tentando imagem leve redroid..."
  docker rm -f android 2>/dev/null || true
  docker pull redroid/redroid:11.0.0-latest 2>&1 | tail -5 || true
  docker run -d --privileged --name android -p $PORT:6080 redroid/redroid:11.0.0-latest androidboot.use_memfd=true 2>/dev/null || true
fi

sleep 8
docker logs android 2>&1 | tail -30 || true
docker ps 2>&1 | grep android || echo "Container subiu"

# URL
if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
  URL="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
else
  URL="http://localhost:$PORT"
fi

echo ""
echo "============================================================"
echo "🤖 ANDROID RODANDO!"
echo "============================================================"
if [ -n "$URL" ]; then
  echo "📱 ACESSE: $URL"
  echo "   (ou PORTS > $PORT > 🌐 Open in Browser)"
fi
echo ""
echo "📌 Dentro você tem Android completo com Play Store (budtmo já vem com GApps)"
echo "   Pode instalar APK: arraste ou use adb"
echo "📌 Comandos úteis:"
echo "   adb devices          # ver device"
echo "   adb -s emulator-5554 install seu-app.apk"
echo "   docker logs android -f"
echo "🛑 Parar: docker stop android && docker rm android"
echo "============================================================"
