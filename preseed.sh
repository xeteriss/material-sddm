set -u
CACHE=/var/cache/material-sddm
mkdir -p "$CACHE" || exit 0
MAINUSER=$(getent passwd | awk -F: '$3 >= 1000 && $3 < 65000 { print $1; exit }')
[ -n "$MAINUSER" ] || exit 0
USER_HOME=$(getent passwd "$MAINUSER" | cut -d: -f6)
[ -n "$USER_HOME" ] && [ -d "$USER_HOME" ] || exit 0
COLORS="$USER_HOME/.cache/dms/dms-colors.json"
if [ -f "$COLORS" ]; then
    cp -f "$COLORS" "$CACHE/colors.json" 2>/dev/null
fi
WALL=""
for candidate in \
    "$USER_HOME/.local/state/dms/wallpaper" \
    "$USER_HOME/.cache/dms/wallpaper" \
    "$USER_HOME/.local/state/dms/wallpaper/path.txt" \
    "$USER_HOME/.local/state/caelestia/wallpaper/path.txt"
do
    if [ -f "$candidate" ]; then
        candidate_path=$(head -n1 "$candidate" 2>/dev/null)
        if [ -n "$candidate_path" ] && [ -f "$candidate_path" ]; then
            WALL="$candidate_path"
            break
        fi
    fi
done
if [ -z "$WALL" ] && [ -f "$USER_HOME/.cache/dms/cache.json" ]; then
    WALL=$(grep -oE '/[^"|\\]+\.(jpg|jpeg|png|webp)' "$USER_HOME/.cache/dms/cache.json" 2>/dev/null | head -n1)
fi
if [ -z "$WALL" ] && [ -d "$USER_HOME/Pictures/Wallpapers" ]; then
    WALL=$(find "$USER_HOME/Pictures/Wallpapers" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n1 | cut -d' ' -f2-)
fi
if [ -n "${WALL:-}" ] && [ -f "$WALL" ]; then
    cp -f "$WALL" "$CACHE/wallpaper" 2>/dev/null
fi
chown -R root:root "$CACHE" 2>/dev/null
chmod 755 "$CACHE"
find "$CACHE" -maxdepth 1 -type f -exec chmod 644 {} + 2>/dev/null
exit 0
