#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG_SRC="$REPO_DIR/configs"
WAYBAR_SRC="$REPO_DIR/waybar"

HYPR_DST="$HOME/.config/hypr"
WAYBAR_DST="$HOME/.config/waybar"
SCRIPTS_DST="$HOME/.config/ygg-scripts"   # dejamos scripts en un lugar propio

mkdir -p "$HYPR_DST/fragments" "$WAYBAR_DST" "$SCRIPTS_DST"

# 1) Copiar Hypr configs con backup .bak (idempotente, sin --delete)
for f in hyprland.conf keybindings.conf monitors.conf rules.conf \
         userprefs.desktop.conf userprefs.handheld.conf; do
  [[ -f "$CFG_SRC/hypr/$f" ]] && rsync -a --backup --suffix=.bak \
     "$CFG_SRC/hypr/$f" "$HYPR_DST/$f"
done

for f in blur.conf nvidia.conf; do
  [[ -f "$CFG_SRC/hypr/fragments/$f" ]] && rsync -a --backup --suffix=.bak \
     "$CFG_SRC/hypr/fragments/$f" "$HYPR_DST/fragments/$f"
done

# 2) Asegurar router en hyprland.conf (agrega solo si no existe)
ROUTER_BLOCK=$'# YGG router (auto)\nsource = ./keybindings.conf\nsource = ./rules.conf\nsource = ./monitors.conf\n$YGG_MODE = desktop\nsource = ./userprefs.$YGG_MODE.conf\nsource = ./fragments/blur.conf\nsource = ./fragments/nvidia.conf\n'
if ! grep -q 'YGG router (auto)' "$HYPR_DST/hyprland.conf"; then
  printf "\n%s" "$ROUTER_BLOCK" >> "$HYPR_DST/hyprland.conf"
fi

# 3) Waybar base
for f in config.jsonc style.desktop.css style.handheld.css; do
  [[ -f "$WAYBAR_SRC/$f" ]] && rsync -a --backup --suffix=.bak \
     "$WAYBAR_SRC/$f" "$WAYBAR_DST/$f"
done
ln -sf "$WAYBAR_DST/style.desktop.css" "$WAYBAR_DST/style.css"

# 4) Scripts (toggle/gamemode/osk) + permisos
for f in toggle-mode.sh gamemode.sh osk.sh scale.sh; do
  [[ -f "$REPO_DIR/scripts/$f" ]] && rsync -a --backup --suffix=.bak \
     "$REPO_DIR/scripts/$f" "$SCRIPTS_DST/$f"
done
chmod +x "$SCRIPTS_DST/"*.sh

echo "Instalado ✅  -> hyprctl reload (o reingresá sesión)"
echo "Toggle de modo: $SCRIPTS_DST/toggle-mode.sh handheld|desktop"
