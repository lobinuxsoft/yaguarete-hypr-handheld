#!/usr/bin/env bash
set -euo pipefail
MODE="${1:-handheld}"
HYPRCONF="$HOME/.config/hypr/hyprland.conf"
WAYBAR="$HOME/.config/waybar"

# Cambiar $YGG_MODE = ...
if grep -q '^\$YGG_MODE' "$HYPRCONF"; then
  sed -i "s/^\(\$YGG_MODE *= *\).*/\1$MODE/" "$HYPRCONF"
else
  printf "\n\$YGG_MODE = %s\n" "$MODE" >> "$HYPRCONF"
fi

# Cambiar style.css de waybar
if [[ "$MODE" == "handheld" ]]; then
  ln -sf "$WAYBAR/style.handheld.css" "$WAYBAR/style.css"
else
  ln -sf "$WAYBAR/style.desktop.css" "$WAYBAR/style.css"
fi

hyprctl reload || true
notify-send "Yaguareté" "Modo activo: $MODE"
