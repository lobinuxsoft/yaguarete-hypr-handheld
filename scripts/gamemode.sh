#!/usr/bin/env bash
set -euo pipefail
STATE="/tmp/ygg-gamemode"

if [[ -f "$STATE" ]]; then
  # Salir de Game Mode
  hyprctl keyword decoration:blur:enabled true || true
  hyprctl keyword animations:enabled yes || true
  pgrep -x waybar >/dev/null || (waybar &)
  systemctl --user start dunst.service >/dev/null 2>&1 || dunst &
  powerprofilesctl set balanced >/dev/null 2>&1 || true
  rm -f "$STATE"
  notify-send "Game Mode" "Desactivado"
else
  # Entrar a Game Mode
  hyprctl keyword decoration:blur:enabled false || true
  hyprctl keyword animations:enabled no || true
  pkill -x waybar || true
  pkill -x dunst || true
  powerprofilesctl set performance >/dev/null 2>&1 || true
  touch "$STATE"
  notify-send "Game Mode" "Activado"
fi
