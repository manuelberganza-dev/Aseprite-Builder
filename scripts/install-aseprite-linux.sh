#!/usr/bin/env bash
# Installs (or uninstalls with --uninstall) Aseprite for the current user
# and registers it in the application launcher (Omarchy / any freedesktop menu).
#
# Expects to be run from inside the extracted release package, next to
# bin/, icons/, aseprite.desktop, and optionally mime/aseprite.xml.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

INSTALL_DIR="$HOME/.local/share/aseprite"
BIN_DIR="$HOME/.local/bin"
ICON_ROOT="$HOME/.local/share/icons/hicolor"
APPS_DIR="$HOME/.local/share/applications"
MIME_ROOT="$HOME/.local/share/mime"
MIME_PACKAGES_DIR="$MIME_ROOT/packages"

refresh_caches() {
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPS_DIR" || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f "$ICON_ROOT" || true
  fi
  if command -v update-mime-database >/dev/null 2>&1 && [ -d "$MIME_ROOT" ]; then
    update-mime-database "$MIME_ROOT" || true
  fi
}

if [ "${1:-}" = "--uninstall" ]; then
  echo "Uninstalling Aseprite from $INSTALL_DIR ..."
  rm -rf "$INSTALL_DIR"
  rm -f "$BIN_DIR/aseprite" "$APPS_DIR/aseprite.desktop" "$MIME_PACKAGES_DIR/aseprite.xml"
  for size in 16 20 24 28 32 48 64 128 256; do
    rm -f "$ICON_ROOT/${size}x${size}/apps/aseprite.png"
  done
  refresh_caches
  echo "Aseprite uninstalled."
  exit 0
fi

if [ ! -f "$SCRIPT_DIR/bin/aseprite" ]; then
  echo "Error: $SCRIPT_DIR/bin/aseprite not found. Run this script from the extracted Aseprite package." >&2
  exit 1
fi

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

# Use absolute binary path for Exec/TryExec so GUI launchers (e.g. Walker on Omarchy)
# always discover and launch Aseprite regardless of session PATH.
sed \
  -e "s|^Exec=aseprite|Exec=$BIN_DIR/aseprite|" \
  -e "s|^TryExec=aseprite|TryExec=$BIN_DIR/aseprite|" \
  "$SCRIPT_DIR/aseprite.desktop" > "$APPS_DIR/aseprite.desktop"

if [ -f "$SCRIPT_DIR/mime/aseprite.xml" ]; then
  mkdir -p "$MIME_PACKAGES_DIR"
  cp "$SCRIPT_DIR/mime/aseprite.xml" "$MIME_PACKAGES_DIR/aseprite.xml"
fi

refresh_caches

if command -v ldd >/dev/null 2>&1; then
  missing_libs="$(ldd "$INSTALL_DIR/aseprite" 2>/dev/null | grep 'not found' || true)"
  if [ -n "$missing_libs" ]; then
    echo ""
    echo "WARNING: Missing shared libraries detected:" >&2
    echo "$missing_libs" >&2
    echo "On Omarchy/Arch, install the required packages with:" >&2
    echo "  sudo pacman -S libx11 libxcursor libxi libxrandr mesa fontconfig openssl" >&2
  fi
fi

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "NOTE: $HOME/.local/bin is not on your PATH. Add 'export PATH=\"\$HOME/.local/bin:\$PATH\"' to your shell profile." ;;
esac

echo "Done. Run 'aseprite' from a terminal, or find 'Aseprite' in your Omarchy app launcher."
echo "To uninstall later, run: ./install.sh --uninstall"
