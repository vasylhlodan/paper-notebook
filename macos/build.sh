#!/usr/bin/env bash
# Build "Paper Notebook.app" — a native macOS shell around the shared index.html.
#
#   ./build.sh            build a universal (Apple Silicon + Intel) app into macos/build/
#   ./build.sh --install  also copy it to /Applications
#   ./build.sh --zip      also create build/PaperNotebook-macOS.zip for a GitHub release
#   ./build.sh --test     run the built app in self-test mode and print the results
#
# Requires Xcode (or the Command Line Tools) and python3. Network is used once to bundle fonts.
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${VERSION:-1.0.0}"
BUILD_NUMBER="${BUILD_NUMBER:-$(git rev-list --count HEAD 2>/dev/null || echo 1)}"
APP="build/Paper Notebook.app"
MIN_OS="13.0"

echo "▸ Cleaning"
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/web" build/obj

echo "▸ Compiling (arm64 + x86_64)"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos$MIN_OS" \
    -framework AppKit -framework WebKit -framework UserNotifications \
    Sources/*.swift -o "build/obj/PaperNotebook-$arch"
done
lipo -create build/obj/PaperNotebook-arm64 build/obj/PaperNotebook-x86_64 -output "$APP/Contents/MacOS/PaperNotebook"

echo "▸ Bundling the notebook and its fonts"
python3 tools/bundle_fonts.py ../index.html "$APP/Contents/Resources/web"
cp ../icon.svg ../icon-512.png "$APP/Contents/Resources/web/"

echo "▸ Icon"
ICONSET=build/obj/AppIcon.iconset
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s AppIcon-1024.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) AppIcon-1024.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

echo "▸ Info.plist"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD_NUMBER/" Info.plist > "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

echo "▸ Signing (ad-hoc)"
codesign --force --deep --options runtime --sign - "$APP" >/dev/null
codesign --verify --deep --strict "$APP" && echo "  signature ok"

echo "✓ Built $APP ($(du -sh "$APP" | cut -f1))"

for arg in "$@"; do
  case "$arg" in
    --install)
      rm -rf "/Applications/Paper Notebook.app"
      cp -R "$APP" /Applications/
      echo "✓ Installed to /Applications/Paper Notebook.app" ;;
    --zip)
      (cd build && ditto -c -k --keepParent "Paper Notebook.app" PaperNotebook-macOS.zip)
      echo "✓ build/PaperNotebook-macOS.zip" ;;
    --test)
      TMP=$(mktemp -d)
      PAPER_SELFTEST="$TMP/selftest" PAPER_DATA_DIR="$TMP/data" "$APP/Contents/MacOS/PaperNotebook" &
      PID=$!
      for _ in $(seq 1 40); do [ -f "$TMP/selftest.png" ] && break; sleep 0.5; done
      sleep 0.5; kill "$PID" 2>/dev/null || true
      echo "▸ Self-test"; cat "$TMP/selftest.json" 2>/dev/null || echo "  (no result)"; echo
      echo "  snapshot: $TMP/selftest.png" ;;
  esac
done
