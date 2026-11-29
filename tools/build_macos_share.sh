#!/usr/bin/env bash
# Build the macOS share menu GDExtension from native/macos_share into
# addons/macos_share/bin. The committed universal dylibs (arm64 + x86_64) are
# used by local runs and DMG exports; rerun this only after changing the native
# source or updating godot-cpp.
# Needs Xcode command line tools, git, and python3 (SCons is installed locally).
set -euo pipefail

GODOT_CPP_COMMIT=c83a65144f01ad65b4fbbca76f1a4108d2fca1f2
MACOS_MIN_VERSION=12.0

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/builds/native"
GODOT_CPP="$WORK/godot-cpp"
SRC="$WORK/macos_share"
OUT="$ROOT/addons/macos_share/bin"
JOBS="$(sysctl -n hw.ncpu)"

mkdir -p "$WORK"
if [ ! -d "$GODOT_CPP/.git" ]; then
  git clone --quiet https://github.com/godotengine/godot-cpp.git "$GODOT_CPP"
fi
if [ "$(git -C "$GODOT_CPP" rev-parse HEAD)" != "$GODOT_CPP_COMMIT" ]; then
  git -C "$GODOT_CPP" fetch --quiet --depth 1 origin "$GODOT_CPP_COMMIT"
  git -C "$GODOT_CPP" checkout --quiet "$GODOT_CPP_COMMIT"
fi
if [ ! -x "$WORK/venv/bin/scons" ]; then
  python3 -m venv "$WORK/venv"
  "$WORK/venv/bin/pip" install --quiet scons
fi

# Build outside the repository so object files never land in native/.
rsync -a --delete --exclude build "$ROOT/native/macos_share/" "$SRC/"

mkdir -p "$OUT"
for target in template_debug template_release; do
  (cd "$SRC" && "$WORK/venv/bin/scons" -j"$JOBS" platform=macos arch=universal \
    target="$target" macos_deployment_target="$MACOS_MIN_VERSION" \
    godot_cpp="$GODOT_CPP" build_profile="$SRC/build_profile.json")
  lib="$SRC/build/libmacos_share.macos.$target.universal.dylib"
  dest="$OUT/libmacos_share.macos.$target.universal.dylib"
  cp "$lib" "$dest"
  xcrun strip -S -x "$dest"
  codesign --force --sign - "$dest" >/dev/null 2>&1 || true
  echo "Built $dest"
done

cp "$ROOT/native/macos_share/macos_share.gdextension" "$ROOT/addons/macos_share/macos_share.gdextension"
