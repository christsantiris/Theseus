#!/usr/bin/env bash
# Export a universal macOS app bundle, sign it with Developer ID Application,
# package it into a signed compressed DMG, and optionally notarize + staple it.
#
# Usage: tools/export_macos.sh [--debug|--release] [--notarize] [--unsigned]
#   default     release export, Developer ID signed into builds/macos/Theseus.dmg
#   --debug     debug export into builds/macos/Theseus.dmg
#   --notarize  submit the signed DMG to Apple notarization and staple the ticket
#   --unsigned  skip Developer ID signing (ad-hoc local test build only)
#
# Environment overrides:
#   GODOT           path to Godot binary (default: godot)
#   SIGN_IDENTITY   codesign identity (default: auto-detected Developer ID Application)
#   SIGN_KEYCHAIN   optional keychain path containing SIGN_IDENTITY (used in CI)
#   TEAM_ID         Apple Developer Team ID used to select identity (default: KVW8V4B9WS)
#   NOTARY_PROFILE  xcrun notarytool keychain profile name (default: theseus-notary)
#   ASC_KEY_PATH    optional App Store Connect .p8 key path for notarization (used with ASC_KEY_ID & ASC_ISSUER_ID)
#   ASC_KEY_ID      App Store Connect API Key ID (when using ASC_KEY_PATH)
#   ASC_ISSUER_ID   App Store Connect API Issuer ID (when using ASC_KEY_PATH)
set -euo pipefail

MODE=release
NOTARIZE=0
UNSIGNED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --debug) MODE=debug ;;
    --release) MODE=release ;;
    --notarize) NOTARIZE=1 ;;
    --unsigned) UNSIGNED=1 ;;
    *)
      echo "Usage: $0 [--debug|--release] [--notarize] [--unsigned]" >&2
      exit 2
      ;;
  esac
  shift
done

if [ "$UNSIGNED" -eq 1 ] && [ "$NOTARIZE" -eq 1 ]; then
  echo "Cannot combine --unsigned with --notarize; Apple notarization requires Developer ID signing." >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
TEAM_ID="${TEAM_ID:-KVW8V4B9WS}"
NOTARY_PROFILE="${NOTARY_PROFILE:-theseus-notary}"
ENTITLEMENTS="$ROOT/tools/macos_entitlements.plist"
OUT="$ROOT/builds/macos"
APP="$OUT/Theseus.app"
DMG="$OUT/Theseus.dmg"

command -v hdiutil >/dev/null
command -v codesign >/dev/null
command -v python3 >/dev/null
python3 "$ROOT/tools/check_release_versions.py"

TEMPLATES_DIR="$HOME/Library/Application Support/Godot/export_templates"
if ! find "$TEMPLATES_DIR" -maxdepth 2 -name "macos.zip" 2>/dev/null | grep -q .; then
  echo "Missing Godot macOS export template (macos.zip) under $TEMPLATES_DIR." >&2
  echo "Install matching export templates in Godot via Editor -> Manage Export Templates." >&2
  exit 1
fi

SIGN_IDENTITY="${SIGN_IDENTITY:-}"
SIGN_KEYCHAIN="${SIGN_KEYCHAIN:-}"
CODESIGN_KEYCHAIN_ARGS=()
FIND_IDENTITY_ARGS=()
if [ -n "$SIGN_KEYCHAIN" ]; then
  CODESIGN_KEYCHAIN_ARGS=(--keychain "$SIGN_KEYCHAIN")
  FIND_IDENTITY_ARGS=("$SIGN_KEYCHAIN")
fi

if [ "$UNSIGNED" -eq 0 ] && [ -z "$SIGN_IDENTITY" ]; then
  SIGN_IDENTITY="$(
    security find-identity -v -p codesigning ${FIND_IDENTITY_ARGS[@]+"${FIND_IDENTITY_ARGS[@]}"} 2>/dev/null \
      | sed -n 's/.*"\(Developer ID Application:.*('"$TEAM_ID"')\)"/\1/p' \
      | head -n 1
  )"
  if [ -z "$SIGN_IDENTITY" ]; then
    SIGN_IDENTITY="$(
      security find-identity -v -p codesigning ${FIND_IDENTITY_ARGS[@]+"${FIND_IDENTITY_ARGS[@]}"} 2>/dev/null \
        | sed -n 's/.*"\(Developer ID Application:[^"]*\)"/\1/p' \
        | head -n 1
    )"
  fi
  if [ -z "$SIGN_IDENTITY" ]; then
    echo "No 'Developer ID Application' signing identity found in Keychain." >&2
    echo "Install your Developer ID Application certificate, set SIGN_IDENTITY, or pass --unsigned for a local test build." >&2
    exit 1
  fi
fi

mkdir -p "$OUT"
rm -rf "$APP" "$DMG"

# Ensure the macOS share extension is registered and the iOS-only extension is absent.
rm -f "$ROOT/addons/ios_share/ios_share.gdextension" "$ROOT/addons/ios_share/ios_share.gdextension.uid"
if [ ! -f "$ROOT/addons/macos_share/macos_share.gdextension" ]; then
  cp "$ROOT/native/macos_share/macos_share.gdextension" "$ROOT/addons/macos_share/macos_share.gdextension"
fi
"$GODOT" --headless --path "$ROOT" --editor --quit >/dev/null 2>&1 || true

"$GODOT" --headless --path "$ROOT" --export-$MODE macOS "$APP"

if [ "$UNSIGNED" -eq 0 ]; then
  echo "Signing $APP with $SIGN_IDENTITY..."
  # Sign nested dylibs and frameworks from inside out before signing the app bundle.
  while IFS= read -r -d '' nested; do
    codesign --force --timestamp --options runtime ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$SIGN_IDENTITY" "$nested"
  done < <(find "$APP/Contents" \( -name "*.dylib" -o -name "*.so" \) -type f -print0)

  while IFS= read -r -d '' framework; do
    codesign --force --timestamp --options runtime ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$SIGN_IDENTITY" "$framework"
  done < <(find "$APP/Contents/Frameworks" -maxdepth 1 -name "*.framework" -type d -print0 2>/dev/null || true)

  codesign --force --timestamp --options runtime \
    ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} \
    --entitlements "$ENTITLEMENTS" \
    --sign "$SIGN_IDENTITY" \
    "$APP"

  codesign --verify --deep --strict --verbose=2 "$APP"
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$APP" "$STAGE/Theseus.app"
ln -s /Applications "$STAGE/Applications"

# Add headroom so hdiutil doesn't underestimate the virtual image size on APFS
# (which fails with "No space left on device" even when the host disk has free space).
STAGE_MB="$(du -sm "$STAGE" | awk '{print $1}')"
DMG_SIZE_MB=$((STAGE_MB + 64))
hdiutil create -volname "Theseus" -srcfolder "$STAGE" -size "${DMG_SIZE_MB}m" -ov -format UDZO "$DMG" >/dev/null

if [ "$UNSIGNED" -eq 0 ]; then
  echo "Signing $DMG with $SIGN_IDENTITY..."
  codesign --force --timestamp ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$SIGN_IDENTITY" "$DMG"
  codesign --verify --verbose=2 "$DMG"
fi

if [ "$NOTARIZE" -eq 1 ]; then
  if [ -n "${ASC_KEY_PATH:-}" ]; then
    if [ -z "${ASC_KEY_ID:-}" ] || [ -z "${ASC_ISSUER_ID:-}" ]; then
      echo "ASC_KEY_PATH requires ASC_KEY_ID and ASC_ISSUER_ID to be set." >&2
      exit 2
    fi
    echo "Submitting $DMG for Apple notarization (App Store Connect API key $ASC_KEY_ID)..."
    xcrun notarytool submit "$DMG" \
      --key "$ASC_KEY_PATH" \
      --key-id "$ASC_KEY_ID" \
      --issuer "$ASC_ISSUER_ID" \
      --wait
  else
    echo "Submitting $DMG for Apple notarization (profile: $NOTARY_PROFILE)..."
    if ! xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait; then
      echo "" >&2
      echo "Notarization failed. If profile '$NOTARY_PROFILE' is not configured yet, run once:" >&2
      echo "  xcrun notarytool store-credentials \"$NOTARY_PROFILE\" --apple-id <your-apple-id> --team-id $TEAM_ID --password <app-specific-password>" >&2
      exit 1
    fi
  fi
  xcrun stapler staple "$DMG"
  xcrun stapler validate "$DMG"
  spctl -a -t open --context context:primary-signature -vv "$DMG"
fi

echo "Built $DMG"
