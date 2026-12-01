#!/usr/bin/env bash
set -euo pipefail
if [ $# -lt 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 /path/to/avatar.png" >&2
    exit 1
fi
SRC="$(readlink -f "$1")"
TARGET_USER="${SUDO_USER:-$(id -un)}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
FACE_DIR="/usr/share/sddm/faces"
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi
$SUDO install -d -m 755 "$FACE_DIR"
$SUDO install -m 644 "$SRC" "$FACE_DIR/$TARGET_USER.face.icon"
if [ -n "$TARGET_HOME" ] && [ -d "$TARGET_HOME" ]; then
    $SUDO install -m 644 "$SRC" "$TARGET_HOME/.face.icon"
    $SUDO chown "$TARGET_USER" "$TARGET_HOME/.face.icon"
fi
echo "Avatar installed for $TARGET_USER."
echo "Restart SDDM or preview the greeter to see it."
