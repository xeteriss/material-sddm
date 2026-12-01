set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DST="/usr/share/sddm/themes/material-sddm"
CONF_DIR="/etc/sddm.conf.d"
echo "==> Installing theme to $DST"
sudo mkdir -p "$DST"
sudo tar -C "$SRC" --exclude=.git --exclude=.gitignore --exclude=LICENSE -cf - . | sudo tar -C "$DST" -xf -
sudo chmod 755 "$DST/preseed.sh" "$DST/set-avatar.sh" "$DST/set-wallpaper.sh" "$DST/preview.sh"
echo "==> Installing preseed unit"
sudo install -m 644 "$SRC/preseed/material-sddm-preseed.service" \
    /etc/systemd/system/material-sddm-preseed.service
echo "==> Writing $CONF_DIR/20-material-sddm.conf"
BACKUP_DIR="$CONF_DIR/backup"
sudo mkdir -p "$CONF_DIR" "$BACKUP_DIR"
for f in ii-material-sddm.conf theme.conf; do
    if [ -f "$CONF_DIR/$f" ]; then
        echo "    disabling $CONF_DIR/$f -> backup/$f"
        sudo mv -f "$CONF_DIR/$f" "$BACKUP_DIR/$f"
    fi
done
while IFS= read -r f; do
    echo "    moving stray $(basename "$f") -> backup/"
    sudo mv -f "$f" "$BACKUP_DIR/"
done < <(find "$CONF_DIR" -maxdepth 1 -type f ! -name '*.conf')
sudo tee "$CONF_DIR/20-material-sddm.conf" >/dev/null <<'EOF'
[General]
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1,XCURSOR_THEME=Adwaita,XCURSOR_SIZE=24
[Theme]
Current=material-sddm
EOF
LEFT="$(find "$CONF_DIR" -maxdepth 1 -type f ! -name '*.conf' -printf '%f ' 2>/dev/null || true)"
if [ -n "${LEFT// /}" ]; then
    echo "    WARNING: SDDM would still parse: $LEFT" >&2
fi
echo "==> Enabling preseed service and refreshing the cache"
sudo systemctl daemon-reload
sudo systemctl enable material-sddm-preseed.service >/dev/null 2>&1 || true
sudo systemctl start material-sddm-preseed.service || true
echo
echo "Done."
echo "Preview: ./preview.sh"
echo "Apply now: sudo systemctl restart sddm"
