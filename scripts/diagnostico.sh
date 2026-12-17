#!/bin/bash
echo "=== DIAGNÓSTICO CODESPACE NAVEGADOR ==="
echo ""
echo "1. Portas ouvindo:"
sudo ss -tlnp 2>&1 | grep -E '5900|6080|6081|9222|6080' || ss -tlnp 2>&1 | head -20
echo ""
echo "2. Processos:"
ps aux | grep -E 'Xvfb|x11vnc|websockify|novnc|chromium|chrome|firefox|fluxbox|xfce' | grep -v grep || echo "Nenhum processo de desktop/navegador rodando!"
echo ""
echo "3. noVNC instalado?"
ls /usr/share/novnc/utils/novnc_proxy 2>&1
ls /usr/share/novnc/utils/launch.sh 2>&1
which websockify 2>&1
echo ""
echo "4. Logs x11vnc (últimas 30 linhas):"
cat /tmp/x11vnc.log 2>&1 | tail -30 || echo "sem log /tmp/x11vnc.log"
echo ""
echo "5. Tentando curl local:"
curl -I http://localhost:6080 2>&1 | head -20 || echo "nada em 6080"
curl -I http://localhost:5900 2>&1 | head -20 || echo "nada em 5900 (normal, é VNC cru)"
echo ""
echo "6. Variáveis Codespace:"
echo "CODESPACE_NAME=$CODESPACE_NAME"
echo "GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN=$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN"
echo ""
if [ -n "$CODESPACE_NAME" ] && [ -n "$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN" ]; then
  echo "URL CORRETA para 6080 seria:"
  echo "https://${CODESPACE_NAME}-6080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/vnc.html?autoconnect=1&resize=remote"
  echo ""
  echo "URL que você tentou (5900) está ERRADA para browser:"
  echo "https://${CODESPACE_NAME}-5900.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN} -> dá 502 mesmo (é porta VNC crua, não HTTP)"
fi
echo ""
echo "=== FIM ==="
