#!/usr/bin/env bash
# Installs Aseprite for the current user and registers it in the
# application launcher (Omarchy / any freedesktop-compliant menu).
#
# Expects to be run from inside the extracted release package, next to
# a bin/ dir, an icons/ dir, and aseprite.desktop.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

INSTALL_DIR="$HOME/.local/share/aseprite"
BIN_DIR="$HOME/.local/bin"
ICON_ROOT="$HOME/.local/share/icons/hicolor"
APPS_DIR="$HOME/.local/share/applications"

echo "Installing Aseprite to $INSTALL_DIR ..."
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR" "$BIN_DIR" "$APPS_DIR"

cp -r "$SCRIPT_DIR/bin/." "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/aseprite"

ln -sf "$INSTALL_DIR/aseprite" "$BIN_DIR/aseprite"

for f in "$SCRIPT_DIR"/icons/ase*.png; do
  [ -e "$f" ] || continue
  size="$(basename "$f" .png)"
  size="${size#ase}"
  dir="$ICON_ROOT/${size}x${size}/apps"
  mkdir -p "$dir"
  cp "$f" "$dir/aseprite.png"
done

cp "$SCRIPT_DIR/aseprite.desktop" "$APPS_DIR/aseprite.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APPS_DIR" || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f "$ICON_ROOT" || true
fi

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "NOTE: $HOME/.local/bin is not on your PATH. Add 'export PATH=\"\$HOME/.local/bin:\$PATH\"' to your shell profile." ;;
esac

echo "Done. Run 'aseprite' from a terminal, or find 'Aseprite' in your app launcher."
echo "If it doesn't show up immediately, log out/in or restart the launcher."
