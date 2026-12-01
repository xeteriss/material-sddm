#!/usr/bin/env bash
set -euo pipefail
THEME="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
export QML_XHR_ALLOW_FILE_READ=1
exec sddm-greeter-qt6 --test-mode --theme "$THEME"
