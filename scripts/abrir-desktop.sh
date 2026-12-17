#!/bin/bash
set -e
# Abre DESKTOP COMPLETO XFCE no Codespace via noVNC
# Uso: bash scripts/abrir-desktop.sh [resolucao] [porta]
# Ex: bash scripts/abrir-desktop.sh 1280x800 6080
#     bash scripts/abrir-desktop.sh 1920x1080 6080

RES="${1:-1280x800}"
PORT="${2:-6080}"
VNC_PORT="5900"
DISP="99"

# Converte 1280x800 -> 1280x800x24
if [[ "$RES" != *"x24"* ]]; then
  RES_FULL="${RES}x24"
else
  RES_FULL="$RES"
fi

echo ">>> Desktop: XFCE4 | Resolução: $RES_FULL | Porta noVNC: $PORT"
echo ">>> Limpando sessões antigas..."
pkill -f "Xvfb :$DISP" || true
pkill -f "x11vnc.*$VNC_PORT" || true
pkill -f "websockify.*$PORT" || true
pkill -f "xfce4-session" || true
pkill -f "fluxbox" || true
sleep 1
rm -f /tmp/.X$DISP-lock
rm -rf /tmp/.X11-unix/X$DISP 2>/dev/null || true

export DISPLAY=:$DISP
export XDG_CURRENT_DESKTOP=XFCE
export XDG_SESSION_TYPE=x11

# Garante diretório de config
mkdir -p ~/.config 2>/dev/null || true

echo ">>> Iniciando Xvfb :$DISP ($RES_FULL)..."
Xvfb :$DISP -screen 0 $RES_FULL -ac +extension RANDR +extension GLX &
sleep 1

echo ">>> Iniciando XFCE4..."
# xfce precisa de dbus
if command -v dbus-launch &>/dev/null; then
  dbus-launch --exit-with-session startxfce4 --display :$DISP &
else
  startxfce4 --display :$DISP &
fi
XFCE_PID=$!
sleep 3

# Fallback se xfce não iniciou: usa fluxbox
if ! pgrep -f xfce4-session >/dev/null; then
  echo "⚠️ XFCE não iniciou, tentando Fluxbox (leve)..."
  fluxbox -display :$DISP &
  sleep 1
fi

echo ">>> Iniciando x11vnc..."
x11vnc -display :$DISP -nopw -listen 0.0.0.0 -xkb -ncache 10 -ncache_cr -rfbport $VNC_PORT -forever -shared -bg -o /tmp/x11vnc.log -xrandr
sleep 1

echo ">>> Iniciando noVNC (porta $PORT)..."
NOVNC_DIR="/usr/share/novnc"
if [ -f "$NOVNC_DIR/utils/novnc_proxy" ]; then
  "$NOVNC_DIR/utils/novnc_proxy" --vnc localhost:$VNC_PORT --listen $PORT &
elif [ -f "$NOVNC_DIR/utils/launch.sh" ]; then
  "$NOVNC_DIR/utils/launch.sh" --vnc localhost:$VNC_PORT --listen $PORT &
elif command -v websockify &>/dev/null; then
  websockify --web "$NOVNC_DIR" $PORT localhost:$VNC_PORT &
else
  echo "❌ novnc não encontrado"
  exit 1
fi
sleep 2

# Abre navegador dentro do desktop pra já deixar pronto
for BIN in google-chrome google-chrome-stable chromium chromium-browser firefox-esr firefox; do
  if command -v $BIN &>/dev/null; then
    echo ">>> Abrindo $BIN dentro do desktop..."
    if [[ "$BIN" == *"chrome"* ]] || [[ "$BIN" == *"chromium"* ]]; then
      $BIN --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized --no-first-run https://www.google.com >/tmp/browser.log 2>&1 &
    else
      $BIN https://www.google.com >/tmp/browser.log 2>&1 &
    fi
    break
  fi
done

# URL
CODESPACE_URL=""
if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
  CODESPACE_URL="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
fi

echo ""
echo "============================================================"
echo "✅ DESKTOP RODANDO!"
echo "============================================================"
if [ -n "$CODESPACE_URL" ]; then
  echo "🖥️  CLIQUE PARA ACESSAR SEU DESKTOP:"
  echo "   $CODESPACE_URL/vnc.html?autoconnect=1&resize=remote"
else
  echo "🖥️  Acesse via aba PORTS do Codespace:"
  echo "   1. Aba PORTS (embaixo no VS Code)"
  echo "   2. Ache porta $PORT"
  echo "   3. Clique 🌐 Open in Browser"
  echo "   4. Adicione: /vnc.html?autoconnect=1&resize=remote"
fi
echo ""
echo "📌 Resolução: $RES | Porta noVNC: $PORT | VNC: $VNC_PORT"
echo "📌 Dentro do desktop você tem:"
echo "   - Menu iniciar (canto superior esquerdo)"
echo "   - Terminal, Gerenciador de arquivos, Firefox/Chromium"
echo "   - Tudo persistente enquanto o Codespace estiver ligado"
echo ""
echo "🔧 Trocar resolução: bash scripts/abrir-desktop.sh 1920x1080"
echo "🛑 Parar: pkill -f Xvfb; pkill -f x11vnc; pkill -f websockify; pkill -f xfce"
echo "📄 Logs: /tmp/x11vnc.log e /tmp/browser.log"
echo "============================================================"
echo ""

# Mantém vivo
wait $XFCE_PID 2>/dev/null || tail -f /tmp/x11vnc.log
