#!/bin/bash
# Alternativa LEVE: só Chromium headless com Remote Debugging (sem noVNC)
# Útil se você quer só automatizar ou acessar via chrome://inspect
# Uso: bash scripts/abrir-chromium-debug.sh

set -e
PORT=9222
BIN=""

for b in chromium-browser chromium google-chrome google-chrome-stable; do
  if command -v "$b" &>/dev/null; then BIN="$b"; break; fi
done

if [ -z "$BIN" ]; then
  echo "❌ Chromium/Chrome não encontrado. Rode bash scripts/instalar-navegador.sh primeiro"
  exit 1
fi

echo ">>> Iniciando $BIN em modo headless remote-debugging na porta $PORT..."

PROFILE_DIR="/tmp/chrome-debug-profile"
mkdir -p "$PROFILE_DIR"

# Mata instancia anterior
pkill -f "remote-debugging-port=$PORT" || true
sleep 1

$BIN \
  --headless=new \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --remote-debugging-port=$PORT \
  --remote-debugging-address=0.0.0.0 \
  --user-data-dir="$PROFILE_DIR" \
  --window-size=1280,800 \
  https://www.google.com &

sleep 2

echo ""
echo "✅ Chromium headless rodando!"

if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
  URL="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/json"
  echo "🌐 Veja abas abertas em: $URL"
  echo "   Encaminhe a porta $PORT como Public se precisar acessar de fora"
  echo ""
  echo "   Para controlar, abra no seu Chrome local:"
  echo "   chrome://inspect -> Configure... -> adicione $URL"
else
  echo "🌐 Vá na aba PORTS do Codespace e encaminhe a porta $PORT"
  echo "   Depois acesse: https://SEU-CODESPACE-${PORT}.app.github.dev/json"
fi

echo ""
echo "Para parar: pkill -f remote-debugging-port"
