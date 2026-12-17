#!/bin/bash
# Reabre Chrome com WebGL2 ativado (software rendering via SwiftShader)
# Uso: bash scripts/reabrir-webgl.sh [url]
URL="${1:-https://get.webgl.org/webgl2/}"
export DISPLAY=:99

# Garante que Mesa/SwiftShader existe
if ! ldconfig -p | grep -q libGL.so; then
  echo "Instalando Mesa (software GL)..."
  sudo apt-get update
  sudo apt-get install -y mesa-utils libgl1-mesa-dri libglx-mesa0 libgl1 libosmesa6 2>&1 | tail -5
fi

# Mata Chrome antigo
pkill -f "google-chrome.*--remote-debugging" 2>/dev/null || true
pkill -f "chrome.*6080" 2>/dev/null || true
sleep 1

# Flags para forçar WebGL2 via CPU (sem GPU real)
# --use-gl=swiftshader : Chrome usa SwiftShader (render CPU, suporta WebGL2)
# --ignore-gpu-blocklist : ignora lista negra
# --enable-webgl --enable-webgl2-compute-context : ativa
# --disable-gpu não pode estar, senão desliga tudo
# --enable-unsafe-swiftshader : permite SwiftShader mesmo sem GPU

BIN="google-chrome"
command -v google-chrome-stable &>/dev/null && BIN="google-chrome-stable"
command -v google-chrome &>/dev/null || BIN="google-chrome-stable"

echo ">>> Abrindo $BIN com WebGL2 (SwiftShader) em $URL"
$BIN \
  --no-sandbox \
  --disable-dev-shm-usage \
  --start-maximized \
  --use-gl=swiftshader \
  --enable-webgl \
  --enable-webgl2-compute-context \
  --enable-unsafe-swiftshader \
  --ignore-gpu-blocklist \
  --enable-features=Vulkan,UseSkiaRenderer \
  --disable-gpu-sandbox \
  --window-size=1280,800 \
  "$URL" &

sleep 2
echo "✅ Chrome com WebGL2 aberto!"
echo "Teste em: https://get.webgl.org/ e https://get.webgl.org/webgl2/"
echo "No teste deve aparecer cubo colorido, não erro"
echo "Se ainda falhar, abra chrome://gpu dentro dele e veja 'WebGL: Hardware accelerated' ou 'Software only, hardware acceleration unavailable' (via SwiftShader é normal aparecer Software)"
