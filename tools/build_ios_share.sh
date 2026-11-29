#!/usr/bin/env bash
# Build the iOS share sheet GDExtension from native/ios_share into
# addons/ios_share/bin. The committed xcframeworks are what exports use; rerun
# this only after changing the native source or updating godot-cpp.
# Needs Xcode command line tools, git, and python3 (SCons is installed locally).
set -euo pipefail

GODOT_CPP_COMMIT=c83a65144f01ad65b4fbbca76f1a4108d2fca1f2
IOS_MIN_VERSION=15.0

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/builds/native"
GODOT_CPP="$WORK/godot-cpp"
SRC="$WORK/ios_share"
OUT="$ROOT/addons/ios_share/bin"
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
rsync -a --delete --exclude build "$ROOT/native/ios_share/" "$SRC/"

mkdir -p "$OUT"
for target in template_debug template_release; do
  libraries=()
  for variant in device simulator; do
    if [ "$variant" = simulator ]; then
      args=(arch=universal ios_simulator=yes)
      cpp_lib="$GODOT_CPP/bin/libgodot-cpp.ios.$target.universal.simulator.a"
      share_lib="$SRC/build/libios_share.ios.$target.simulator.a"
    else
      args=(arch=arm64)
      cpp_lib="$GODOT_CPP/bin/libgodot-cpp.ios.$target.arm64.a"
      share_lib="$SRC/build/libios_share.ios.$target.a"
    fi
    (cd "$SRC" && "$WORK/venv/bin/scons" -j"$JOBS" platform=ios target="$target" \
      ios_min_version="$IOS_MIN_VERSION" godot_cpp="$GODOT_CPP" \
      build_profile="$SRC/build_profile.json" "${args[@]}")
    # One archive per slice: the extension plus the godot-cpp bindings it uses.
    merged="$SRC/build/$variant/$target/libios_share.a"
    mkdir -p "$(dirname "$merged")"
    rm -f "$merged"
    xcrun libtool -static -no_warning_for_no_symbols -o "$merged" "$share_lib" "$cpp_lib"
    xcrun strip -S -x "$merged"
    libraries+=(-library "$merged")
  done
  framework="$OUT/libios_share.ios.$target.xcframework"
  rm -rf "$framework"
  xcodebuild -create-xcframework "${libraries[@]}" -output "$framework" >/dev/null
  echo "Built $framework"
done
