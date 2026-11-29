#!/usr/bin/env bash
# Export a universal macOS app bundle and package it into a compressed DMG.
# Usage: tools/export_macos.sh [--debug]
#   default   release export into builds/macos/Theseus.dmg
#   --debug   debug export into builds/macos/Theseus.dmg
# Set GODOT=/path/to/godot if the editor is not on PATH.
set -euo pipefail

MODE=release
case "${1:-}" in
  "") ;;
  --debug) MODE=debug ;;
  --release) MODE=release ;;
  *) echo "Usage: $0 [--debug|--release]" >&2; exit 2 ;;
esac

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
OUT="$ROOT/builds/macos"
APP="$OUT/Theseus.app"
DMG="$OUT/Theseus.dmg"

command -v hdiutil >/dev/null

TEMPLATES_DIR="$HOME/Library/Application Support/Godot/export_templates"
if ! find "$TEMPLATES_DIR" -maxdepth 2 -name "macos.zip" 2>/dev/null | grep -q .; then
  echo "Missing Godot macOS export template (macos.zip) under $TEMPLATES_DIR." >&2
  echo "Install matching export templates in Godot via Editor -> Manage Export Templates." >&2
  exit 1
fi

mkdir -p "$OUT"
rm -rf "$APP" "$DMG"

# Ensure the macOS share extension is registered and the iOS-only extension is absent.
rm -f "$ROOT/addons/ios_share/ios_share.gdextension" "$ROOT/addons/ios_share/ios_share.gdextension.uid"
cp "$ROOT/native/macos_share/macos_share.gdextension" "$ROOT/addons/macos_share/macos_share.gdextension"
"$GODOT" --headless --path "$ROOT" --editor --quit >/dev/null 2>&1 || true

"$GODOT" --headless --path "$ROOT" --export-$MODE macOS "$APP"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$APP" "$STAGE/Theseus.app"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname "Theseus" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
echo "Built $DMG"
