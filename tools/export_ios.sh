#!/usr/bin/env bash
# Export an iOS Xcode project with standard device and simulator architectures.
# Usage: tools/export_ios.sh [--release]
#   default    debug export: Google's test ads, for simulator and device testing
#   --release  release export for App Store/TestFlight archives: live ad units
# Set GODOT=/path/to/godot if the editor is not on PATH.
set -euo pipefail

MODE=debug
case "${1:-}" in
  "") ;;
  --release) MODE=release ;;
  *) echo "Usage: $0 [--release]" >&2; exit 2 ;;
esac

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"

# Check before exporting so a missing prerequisite leaves the current build alone.
command -v python3 >/dev/null
command -v xcrun >/dev/null
python3 "$ROOT/tools/check_release_versions.py"
mkdir -p "$ROOT/builds/ios"

# The share sheet extensions are platform-specific. Register only ios_share
# for this iOS export, hide macos_share while exporting so the iOS pck does not
# try to load it, and restore both on exit. During the export the editor itself
# may print "No GDExtension library found ... macos" for ios_share; that is expected.
SHARE_EXTENSION="$ROOT/addons/ios_share/ios_share.gdextension"
MAC_SHARE_EXTENSION="$ROOT/addons/macos_share/macos_share.gdextension"
MAC_SHARE_BACKUP=""
MAC_SHARE_UID_BACKUP=""
restore_share_extensions() {
  rm -f "$SHARE_EXTENSION" "$SHARE_EXTENSION.uid"
  if [ -n "$MAC_SHARE_BACKUP" ] && [ -f "$MAC_SHARE_BACKUP" ]; then
    mv "$MAC_SHARE_BACKUP" "$MAC_SHARE_EXTENSION"
  fi
  if [ -n "$MAC_SHARE_UID_BACKUP" ] && [ -f "$MAC_SHARE_UID_BACKUP" ]; then
    mv "$MAC_SHARE_UID_BACKUP" "$MAC_SHARE_EXTENSION.uid"
  fi
  "$GODOT" --headless --path "$ROOT" --editor --quit >/dev/null 2>&1 || true
}
trap restore_share_extensions EXIT
if [ -f "$MAC_SHARE_EXTENSION" ]; then
  MAC_SHARE_BACKUP="$(mktemp)"
  mv "$MAC_SHARE_EXTENSION" "$MAC_SHARE_BACKUP"
  if [ -f "$MAC_SHARE_EXTENSION.uid" ]; then
    MAC_SHARE_UID_BACKUP="$(mktemp)"
    mv "$MAC_SHARE_EXTENSION.uid" "$MAC_SHARE_UID_BACKUP"
  fi
fi
cp "$ROOT/native/ios_share/ios_share.gdextension" "$SHARE_EXTENSION"
"$GODOT" --headless --path "$ROOT" --export-$MODE iOS "$ROOT/builds/ios/Theseus.zip"

# Godot writes ARM64-only project settings. Its simulator framework metadata can
# also list architectures absent from the binary. Use standard device settings
# and restrict simulator builds to the slices actually shipped in the template.
python3 - "$ROOT/builds/ios/Theseus.xcodeproj/project.pbxproj" <<'PY'
from pathlib import Path
import plistlib
import re
import subprocess
import sys

project = Path(sys.argv[1])
framework = project.parent.with_suffix('.xcframework')
info = plistlib.loads((framework / 'Info.plist').read_bytes())
simulator_archs = set()
for library in info['AvailableLibraries']:
    if library.get('SupportedPlatform') != 'ios' or library.get('SupportedPlatformVariant') != 'simulator':
        continue
    binary = framework / library['LibraryIdentifier'] / library['LibraryPath']
    result = subprocess.run(['xcrun', 'lipo', '-archs', str(binary)], check=True, capture_output=True, text=True)
    simulator_archs.update(result.stdout.split())
simulator_archs &= {'arm64', 'x86_64'}
if not simulator_archs:
    raise SystemExit(f"No supported iOS Simulator slices found in {framework}.")
simulator_archs = ' '.join(sorted(simulator_archs))

source = project.read_text()
# Replace an earlier simulator override if this helper is reapplied.
source = re.sub(r'^[ \t]*"ARCHS\[sdk=iphonesimulator\*\]"[ \t]*=[^;\r\n]+;\r?\n?', '', source, flags=re.MULTILINE)
updated, count = re.subn(
    r'^([ \t]*)ARCHS[ \t]*=[ \t]*[^;\r\n]+;',
    lambda match: match.group(1) + 'ARCHS = "$(ARCHS_STANDARD)";\n'
    + match.group(1) + f'"ARCHS[sdk=iphonesimulator*]" = "{simulator_archs}";',
    source,
    flags=re.MULTILINE,
)
if count == 0:
    raise SystemExit(f"No ARCHS settings found in {project}; review the Godot export template.")
# Godot's release export names "Apple Distribution" while also enabling automatic
# signing, which Xcode rejects as conflicting. Automatic signing archives with the
# development identity and re-signs for the App Store when the archive is uploaded.
updated = updated.replace('CODE_SIGN_IDENTITY = "Apple Distribution";', 'CODE_SIGN_IDENTITY = "Apple Development";')
if updated != source:
    project.write_text(updated)
print(f"Configured standard architectures in {count} Xcode build configurations.")
print(f"iOS Simulator architectures available in this template: {simulator_archs}")
print(f"Open in Xcode: {project.parent}")
PY
