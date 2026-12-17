#!/bin/bash
# COPIE E COLE ISSO DIRETO NO TERMINAL DO SEU CODESPACE — 1 linha só
# Instala e abre Chromium com noVNC automaticamente

sudo apt-get update && sudo apt-get install -y xvfb x11vnc fluxbox novnc websockify dbus-x11 chromium-browser firefox-esr && \
BIN="chromium-browser"; command -v chromium-browser >/dev/null || BIN="chromium"; command -v chromium >/dev/null || BIN="firefox-esr"; command -v firefox-esr >/dev/null || BIN="firefox"; \
echo "Usando $BIN" && \
bash scripts/abrir-navegador.sh chromium

# Se o comando acima falhar, tente a versão ultra-curta alternativa:
# sudo apt update && sudo apt install -y novnc websockify xvfb fluxbox x11vnc chromium-browser && bash scripts/abrir-navegador.sh chromium
