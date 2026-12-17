#!/bin/bash
set -e

# Abre navegador no Codespace com acesso via noVNC + Remote Debugging
# Uso: bash scripts/abrir-navegador.sh [chromium|firefox|chrome] [porta-novnc]
# Exemplo: bash scripts/abrir-navegador.sh chromium
#          bash scripts/abrir-navegador.sh firefox

BROWSER="${1:-chromium}"
NOVNC_PORT="${2:-6080}"
VNC_PORT="5900"
DISPLAY_NUM="99"
SCREEN_RES="1280x800x24"

# Detecta binário do navegador
detect_browser() {
  local want="$1"
  if [ "$want" = "firefox" ]; then
    if command -v firefox-esr &>/dev/null; then echo "firefox-esr"; return; fi
    if command -v firefox &>/dev/null; then echo "firefox"; return; fi
  elif [ "$want" = "chromium" ] || [ "$want" = "chrome" ] || [ "$want" = "google-chrome" ]; then
    if command -v google-chrome &>/dev/null; then echo "google-chrome"; return; fi
    if command -v google-chrome-stable &>/dev/null; then echo "google-chrome-stable"; return; fi
    if command -v chromium-browser &>/dev/null; then
      # ignora snap stub
      if ! chromium-browser --help 2>&1 | grep -q "requires the chromium snap"; then echo "chromium-browser"; return; fi
    fi
    if command -v chromium &>/dev/null; then echo "chromium"; return; fi
    if command -v google-chrome-stable &>/dev/null; then echo "google-chrome-stable"; return; fi
  fi
  # auto-detect qualquer um
  for b in chromium-browser chromium google-chrome google-chrome-stable firefox-esr firefox; do
    if command -v "$b" &>/dev/null; then echo "$b"; return; fi
  done
  echo ""
}

BIN=$(detect_browser "$BROWSER")

if [ -z "$BIN" ]; then
  echo "❌ Nenhum navegador encontrado! Rode primeiro: bash scripts/instalar-navegador.sh"
  exit 1
fi

echo ">>> Navegador escolhido: $BIN (pedido: $BROWSER)"
echo ">>> Limpando sessões antigas..."
pkill -f "Xvfb :$DISPLAY_NUM" || true
pkill -f "x11vnc.*:$VNC_PORT" || true
pkill -f "websockify.*$NOVNC_PORT" || true
pkill -f "fluxbox" || true
sleep 1
rm -f /tmp/.X$DISPLAY_NUM-lock

# Cria diretório de perfil temporário limpo
PROFILE_DIR="/tmp/browser-profile-$$"
mkdir -p "$PROFILE_DIR"

export DISPLAY=:$DISPLAY_NUM

echo ">>> Iniciando Xvfb (display :$DISPLAY_NUM resolução $SCREEN_RES)..."
Xvfb :$DISPLAY_NUM -screen 0 $SCREEN_RES -ac +extension RANDR &
XVFB_PID=$!
sleep 1

echo ">>> Iniciando Fluxbox (gerenciador de janelas leve)..."
fluxbox -display :$DISPLAY_NUM &
FLUX_PID=$!
sleep 1

echo ">>> Iniciando x11vnc..."
x11vnc -display :$DISPLAY_NUM -nopw -listen 0.0.0.0 -xkb -ncache 10 -ncache_cr -rfbport $VNC_PORT -forever -shared -bg -o /tmp/x11vnc.log
sleep 1

echo ">>> Iniciando noVNC (websockify) na porta $NOVNC_PORT..."
# Detecta onde está o noVNC
NOVNC_DIR="/usr/share/novnc"
if [ -f "$NOVNC_DIR/utils/novnc_proxy" ]; then
  "$NOVNC_DIR/utils/novnc_proxy" --vnc localhost:$VNC_PORT --listen $NOVNC_PORT &
elif [ -f "$NOVNC_DIR/utils/launch.sh" ]; then
  "$NOVNC_DIR/utils/launch.sh" --vnc localhost:$VNC_PORT --listen $NOVNC_PORT &
elif command -v websockify &>/dev/null; then
  websockify --web "$NOVNC_DIR" $NOVNC_PORT localhost:$VNC_PORT &
else
  echo "❌ noVNC/websockify não encontrado. Tente reinstalar: sudo apt install novnc websockify"
  exit 1
fi

sleep 2

echo ">>> Abrindo navegador: $BIN"

# Flags comuns para rodar bem em Codespace (sem sandbox root, sem GPU)
CHROME_FLAGS="--no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --start-maximized --window-size=1280,800 --user-data-dir=$PROFILE_DIR --no-first-run --no-default-browser-check"

if [[ "$BIN" == *"chrome"* ]] || [[ "$BIN" == *"chromium"* ]]; then
  # Chromium com remote debugging (útil para automação)
  $BIN $CHROME_FLAGS --remote-debugging-port=9222 --remote-debugging-address=0.0.0.0 "https://www.google.com" &
elif [[ "$BIN" == *"firefox"* ]]; then
  # Firefox
  # Firefox precisa de dbus às vezes
  dbus-launch $BIN --no-remote --profile "$PROFILE_DIR" "https://www.google.com" &
else
  $BIN "https://www.google.com" &
fi

BROWSER_PID=$!
sleep 2

# Descobre URL do Codespace (se estiver no Codespace)
CODESPACE_URL=""
if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
  CODESPACE_URL="https://${CODESPACE_NAME}-${NOVNC_PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
elif [ -n "$CODESPACES" ] || [ -n "$CODESPACE_NAME" ]; then
  echo "Codespace detectado mas sem domínio de forwarding, verifique a aba PORTS"
fi

echo ""
echo "============================================================"
echo "✅ NAVEGADOR RODANDO!"
echo "============================================================"
if [ -n "$CODESPACE_URL" ]; then
  echo "🌐 ACESSE AGORA (clique):"
  echo "   $CODESPACE_URL/vnc.html?autoconnect=1&resize=remote"
  echo ""
  echo "   Se não abrir, vá na aba PORTS do Codespace >"
  echo "   ache a porta $NOVNC_PORT > clique no 🌐 (Open in Browser)"
else
  echo "🌐 Acesse via PORTS do Codespace:"
  echo "   1. Vá na aba PORTS (na parte inferior do VS Code)"
  echo "   2. Procure a porta $NOVNC_PORT"
  echo "   3. Clique no ícone de globo 🌐 para abrir"
  echo "   4. URL será algo como: https://SEU-CODESPACE-${NOVNC_PORT}.app.github.dev/vnc.html?autoconnect=1&resize=remote"
fi
echo ""
echo " Outra URL alternativa: /vnc.html?autoconnect=1"
echo ""
echo "📌 Porta VNC: $VNC_PORT  |  Porta noVNC: $NOVNC_PORT  |  Display: :$DISPLAY_NUM"
if [[ "$BIN" == *"chrome"* ]] || [[ "$BIN" == *"chromium"* ]]; then
  echo "📌 Remote Debugging Chromium também em: porta 9222"
  if [ -n "$CODESPACE_URL" ]; then
    CHROME_DBG="https://${CODESPACE_NAME}-9222.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
    echo "   Acesse: $CHROME_DBG/json para ver abas"
  else
    echo "   Encaminhe a porta 9222 no PORTS para acessar"
  fi
fi
echo ""
echo " Para PARAR tudo: pkill -f Xvfb; pkill -f x11vnc; pkill -f websockify"
echo " Logs: /tmp/x11vnc.log"
echo "============================================================"
echo ""

# Mantém script vivo se executado direto
if [ "$3" != "--bg" ]; then
  echo "Pressione CTRL+C para parar. Deixando rodando..."
  wait $BROWSER_PID 2>/dev/null || tail -f /tmp/x11vnc.log
fi
