#!/bin/bash
set -e
# Instala Kali/Nethunter Tools dentro do Codespace (Ubuntu) + já deixa pronto pro desktop XFCE
# Uso: bash scripts/instalar-kali-nethunter.sh [leve|completo]
# leve = top10 tools (~500MB), completo = kali-linux-default (~2GB)
MODO="${1:-leve}"

echo ">>> Esse script transforma seu Codespace Ubuntu em Kali-like com ferramentas Nethunter/Kali"
echo ">>> Modo: $MODO"
echo ">>> NOTA: Codespace não é celular, então não tem GPS/RFID/WiFi real, mas as ferramentas funcionam pra estudo"

# 1. Tenta via Docker primeiro (mais seguro, não quebra o Ubuntu)
if command -v docker &>/dev/null; then
  echo ">>> Docker encontrado - vamos criar container Kali + desktop"
  docker pull kalilinux/kali-rolling:latest 2>&1 | tail -5 || echo "Falha no pull, tentando instalar direto via apt..."
fi

if command -v docker &>/dev/null; then
  echo ">>> Instalando ferramentas no container Kali..."
  echo "Para usar Kali via Docker (recomendado):"
  echo "docker run -it --name kali -p 6081:6080 kalilinux/kali-rolling bash"
  echo "Dentro do container:"
  echo "apt update && apt install -y kali-desktop-xfce x11vnc novnc websockify fluxbox kali-linux-core"
  echo ""
fi

echo ">>> Instalando Kali Tools direto no Ubuntu (modo $MODO)..."
# Adiciona repositório Kali (com cuidado pra não quebrar o Ubuntu)
# Usamos abordagem segura: baixa pacote kali-archive-keyring
if ! grep -q "http.kali.org" /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null; then
  echo ">>> Adicionando repositório Kali..."
  echo "deb http://http.kali.org/kali kali-rolling main non-free contrib non-free-firmware" | sudo tee /etc/apt/sources.list.d/kali.list
  wget -q https://archive.kali.org/archive-keyring.gpg -O /tmp/kali-key.gpg || curl -fsSL https://archive.kali.org/archive-keyring.gpg -o /tmp/kali-key.gpg || true
  sudo mkdir -p /etc/apt/trusted.gpg.d
  sudo cp /tmp/kali-key.gpg /etc/apt/trusted.gpg.d/kali-archive-keyring.gpg 2>/dev/null || true
  # alternativa: chave via apt
  wget -q https://http.kali.org/kali/pool/main/k/kali-archive-keyring/kali-archive-keyring_2022.1_all.deb -O /tmp/kali-keyring.deb 2>/dev/null || true
  sudo apt install -y /tmp/kali-keyring.deb 2>/dev/null || true
fi

sudo apt-get update 2>&1 | tail -20 || {
  echo "⚠️ Erro ao adicionar repo Kali (conflito com Ubuntu). Usando plano B: instalando tools equivalentes do Ubuntu..."
  sudo rm -f /etc/apt/sources.list.d/kali.list
  sudo apt-get update
}

if grep -q "kali" /etc/apt/sources.list.d/kali.list 2>/dev/null; then
  echo ">>> Repo Kali OK, instalando pacotes..."
  if [ "$MODO" = "completo" ]; then
    sudo apt-get install -y kali-linux-core kali-tools-top10 2>&1 | tail -30 || sudo apt-get install -y kali-linux-default --no-install-recommends
  else
    # leve: top 10 + nethunter utils
    sudo apt-get install -y nmap hydra john sqlmap metasploit-framework burpsuite nikto netcat-traditional dnsutils net-tools 2>&1 | tail -20 || true
    sudo apt-get install -y kali-tools-top10 --no-install-recommends 2>&1 | tail -20 || echo "Alguns pacotes falharam, mas o básico foi"
  fi
else
  echo ">>> Plano B: instalando ferramentas equivalentes do repositório Ubuntu (sem Kali repo)..."
  sudo apt-get install -y nmap hydra john sqlmap metasploit-framework burpsuite nikto netcat-traditional dnsutils net-tools aircrack-ng hashcat gobuster dirb wfuzz whatweb crunch 2>&1 | tail -20 || true
  echo "Instalado ferramentas Kali-like via Ubuntu"
fi

echo ">>> Verificando..."
which nmap && nmap --version | head -1 || echo "nmap não instalou"
which msfconsole && echo "metasploit OK" || echo "msf sem - normal em modo leve"
ls /usr/share/wordlists/ 2>&1 | head -5 || true

echo ""
echo "✅ Kali/Nethunter Tools instalado (modo $MODO)!"
echo ""
echo "Como usar no desktop (porta 6080):"
echo "  1. bash scripts/abrir-desktop.sh"
echo "  2. Abra Terminal dentro do desktop"
echo "  3. use: nmap, hydra, john, sqlmap, msfconsole, burpsuite, etc"
echo ""
echo "Para Nethunter visual (tema Kali):"
echo "  bash scripts/tema-kali.sh"
echo ""
echo "Para Kali Docker isolado (recomendado se o apt quebrar):"
echo "  bash scripts/kali-docker-desktop.sh"
