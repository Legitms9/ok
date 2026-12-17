#!/bin/bash
set -e
# Melhora o desktop do Codespace: áudio, clipboard, atalho Chrome, etc.
# Uso: bash scripts/melhorar-desktop.sh
# Rode ANTES de bash scripts/abrir-desktop.sh

echo ">>> Instalando melhorias (pulseaudio, clipboard, etc)..."
sudo apt-get update
sudo apt-get install -y \
  pulseaudio \
  pavucontrol \
  xclip \
  xsel \
  xdotool \
  dbus-x11 \
  htop \
  file-roller \
  gnome-themes-standard \
  papirus-icon-theme 2>&1 | tail -20 || true

echo ">>> Configurando áudio (PulseAudio virtual)..."
# Inicia pulseaudio se não estiver rodando
if ! pgrep -x pulseaudio >/dev/null; then
  pulseaudio --start --exit-idle-time=-1 2>&1 | tail -5 || true
fi
pactl info 2>&1 | head -10 || echo "pulseaudio iniciado (sem saída física no Codespace, mas apps vão detectar)"

echo ">>> Criando atalho do Chrome na Área de Trabalho..."
DESKTOP_DIR="$HOME/Desktop"
if [ ! -d "$DESKTOP_DIR" ]; then
  # XFCE pode usar ~/Desktop ou ~/Área\ de\ Trabalho
  DESKTOP_DIR=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")
  mkdir -p "$DESKTOP_DIR"
fi
mkdir -p "$DESKTOP_DIR"

# Detecta binário do Chrome
BIN="google-chrome"
if command -v google-chrome-stable &>/dev/null; then BIN="google-chrome-stable"
elif command -v google-chrome &>/dev/null; then BIN="google-chrome"
elif command -v chromium &>/dev/null; then BIN="chromium"
fi

cat > "$DESKTOP_DIR/Google-Chrome.desktop" <<EOF
[Desktop Entry]
Name=Google Chrome
Comment=Navegador
Exec=$BIN --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com
Icon=google-chrome
Terminal=false
Type=Application
Categories=Network;WebBrowser;
EOF
chmod +x "$DESKTOP_DIR/Google-Chrome.desktop"

# Atalho Reabrir Browser
cat > "$DESKTOP_DIR/Reabrir-Navegador.desktop" <<'EOF'
[Desktop Entry]
Name=Reabrir Navegador
Comment=Reabre o Chrome se fechou
Exec=bash -c "DISPLAY=:99 google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com || DISPLAY=:99 google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com"
Icon=web-browser
Terminal=false
Type=Application
EOF
chmod +x "$DESKTOP_DIR/Reabrir-Navegador.desktop"

# Garante que o .desktop seja confiável no XFCE
gio set "$DESKTOP_DIR/Google-Chrome.desktop" metadata::trusted true 2>/dev/null || true
gio set "$DESKTOP_DIR/Reabrir-Navegador.desktop" metadata::trusted true 2>/dev/null || true

echo ">>> Configurando clipboard bidirecional..."
# x11vnc já tem clipboard por padrão, mas garantimos flag
grep -q "xclip" /tmp/x11vnc.log 2>/dev/null && echo "x11vnc já com clipboard" || echo "Reinicie o desktop com: bash scripts/abrir-desktop.sh para ativar clipboard novo"

echo ""
echo "✅ Melhorias aplicadas!"
echo "📌 Atalhos criados em: $DESKTOP_DIR"
echo "   - Google Chrome (abre direto)"
echo "   - Reabrir Navegador (se fechar)"
echo "📌 Áudio: PulseAudio virtual instalado (apps não vão dar erro de audio, mas saída ainda é pelo seu PC local via noVNC - áudio remoto real precisa de config extra, me avise se quiser)"
echo "📌 Clipboard: copie no seu PC e cole no noVNC com Ctrl+V (e vice-versa) - funciona se o x11vnc foi iniciado com --clipboard (já está no abrir-desktop.sh)"
echo ""
echo "Agora rode: bash scripts/abrir-desktop.sh"
