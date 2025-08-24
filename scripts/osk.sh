#!/usr/bin/env bash
set -euo pipefail
CMD="${1:-start}"

if ! command -v wvkbd-mobintl >/dev/null 2>&1; then
  echo "Instalá wvkbd (wvkbd-mobintl) para teclado on-screen"
  exit 0
fi

if [[ "$CMD" == "start" ]]; then
  pgrep -f wvkbd-mobintl >/dev/null || wvkbd-mobintl --hidden &
elif [[ "$CMD" == "toggle" ]]; then
  if pgrep -f wvkbd-mobintl >/dev/null; then pkill -f wvkbd-mobintl; else wvkbd-mobintl --hidden & fi
else
  pkill -f wvkbd-mobintl || true
fi
