#!/usr/bin/env bash
set -euo pipefail
THEME_DIR="/usr/share/sddm/themes/material-sddm"
CONF="$THEME_DIR/theme.conf"
CACHE="/var/cache/material-sddm"
CUSTOM="$CACHE/custom-wallpaper"
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi
if [ "${1:-}" = "--auto" ]; then
    $SUDO test -f "$CONF" || { echo "Theme is not installed: $CONF" >&2; exit 1; }
    $SUDO sed -i \
        -e "s|^background=.*|background=$CACHE/wallpaper|" \
        -e "s|^useDmsColors=.*|useDmsColors=true|" "$CONF"
    $SUDO rm -f "$CUSTOM"
    $SUDO systemctl start material-sddm-preseed.service 2>/dev/null || true
    echo "Wallpaper reset to the automatic wallpaper."
    exit 0
fi
if [ $# -lt 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 /path/to/wallpaper | --auto" >&2
    exit 1
fi
SRC="$(readlink -f "$1")"
$SUDO test -f "$CONF" || { echo "Theme is not installed: $CONF" >&2; exit 1; }
$SUDO install -d -m 755 "$CACHE"
$SUDO install -m 644 "$SRC" "$CUSTOM"
$SUDO sed -i \
    -e "s|^background=.*|background=$CUSTOM|" \
    -e "s|^useDmsColors=.*|useDmsColors=false|" "$CONF"
echo "Wallpaper installed: $CUSTOM"
echo "Palette will be extracted from the new wallpaper."
echo "Restart SDDM or preview the greeter to see it."
