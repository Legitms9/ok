#!/bin/bash
# REABRIR BROWSER - use quando o Chrome fechar dentro do desktop 6080
# Uso: bash scripts/reabrir-browser.sh
# ou: bash scripts/reabrir-browser.sh https://google.com

URL="${1:-https://google.com}"
export DISPLAY=:99

# Tenta google-chrome, depois google-chrome-stable
if command -v google-chrome &>/dev/null; then
  google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized "$URL" &
  echo "✅ Chrome reaberto em $URL (DISPLAY=:99)"
elif command -v google-chrome-stable &>/dev/null; then
  google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized "$URL" &
  echo "✅ Chrome-stable reaberto em $URL (DISPLAY=:99)"
elif command -v chromium &>/dev/null && ! chromium --help 2>&1 | grep -q "requires the chromium snap"; then
  chromium --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized "$URL" &
  echo "✅ Chromium reaberto em $URL"
else
  echo "❌ Nenhum navegador válido encontrado. Rode: bash scripts/instalar-chrome-fix.sh"
  exit 1
fi

echo "Volte em: https://${CODESPACE_NAME}-6080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/vnc.html?autoconnect=1&resize=remote"
echo "ou PORTS > 6080 > 🌐"
