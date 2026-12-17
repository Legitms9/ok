#!/bin/bash
set -e
echo ">>> Instalando Wine (para rodar programas .exe do Windows no Linux)..."
sudo dpkg --add-architecture i386
sudo apt-get update
# Instala wine estável + winetricks
sudo apt-get install -y wine64 wine32 winetricks cabextract p7zip-full curl wget unzip || {
  echo "Tentando wine64 apenas..."
  sudo apt-get install -y wine64 winetricks || true
}

echo ">>> Configurando Wine (primeira inicialização, demora um pouco)..."
# Inicializa prefixo Wine
export DISPLAY=:99
# Se Xvfb não estiver rodando, inicia temporário
if ! pgrep -f "Xvfb :99" >/dev/null; then
  echo "Iniciando Xvfb temporário para configurar Wine..."
  Xvfb :99 -screen 0 1280x800x24 &
  sleep 2
fi

wine --version || true
winecfg /v 2>&1 | head -20 || true

echo ""
echo "✅ Wine instalado!"
wine --version
echo ""
echo "Como usar dentro do desktop (6080):"
echo "1. Baixe seu .exe (ex: no Chrome do desktop ou via wget)"
echo "   wget https://exemplo.com/programa.exe -O /tmp/programa.exe"
echo "2. Clique duas vezes no .exe no gerenciador de arquivos, ou rode:"
echo "   wine /tmp/programa.exe"
echo "   DISPLAY=:99 wine /tmp/programa.exe &"
echo ""
echo "Para .msi:"
echo "   wine msiexec /i /tmp/programa.msi"
echo ""
echo "Dica: winetricks ajuda a instalar dependências (vcrun, dotnet, etc):"
echo "   winetricks vcrun2019 dotnet48"
