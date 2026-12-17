#!/bin/bash
# Deixa seu XFCE com cara de Kali/Nethunter (tema escuro + dragão)
sudo apt-get update
sudo apt-get install -y kali-themes kali-wallpapers 2>&1 | tail -10 || {
  echo "Sem repo Kali, instalando tema escuro equivalente..."
  sudo apt-get install -y arc-theme papirus-icon-theme xfce4-whiskermenu-plugin 2>&1 | tail -10 || true
}

# Aplica tema escuro se possível
if command -v xfconf-query &>/dev/null && [ -n "$DISPLAY" ]; then
  xfconf-query -c xsettings -p /Net/ThemeName -s "Kali-Dark" 2>/dev/null || xfconf-query -c xsettings -p /Net/ThemeName -s "Arc-Dark" 2>/dev/null || true
  xfconf-query -c xfwm4 -p /general/theme -s "Kali-Dark" 2>/dev/null || true
fi

# Baixa wallpaper Kali/Nethunter
mkdir -p ~/Pictures
wget -q https://www.kali.org/images/kali-dragon-icon.svg -O ~/Pictures/kali-dragon.svg 2>/dev/null || true
wget -q https://gitlab.com/kalilinux/kali-wallpapers/-/raw/kali/master/images/kali-linux-wallpaper-v1.png -O ~/Pictures/kali.png 2>/dev/null || true

# Tenta aplicar wallpaper
if command -v xfconf-query &>/dev/null && [ -n "$DISPLAY" ]; then
  PIC=$(ls ~/Pictures/kali*.png ~/Pictures/kali*.jpg 2>/dev/null | head -1)
  if [ -n "$PIC" ]; then
    for p in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep last-image); do
      xfconf-query -c xfce4-desktop -p "$p" -s "$PIC" 2>/dev/null || true
    done
    echo "Wallpaper aplicado: $PIC"
  fi
fi

echo "✅ Tema Kali aplicado! Reinicie o desktop: bash scripts/abrir-desktop.sh"
