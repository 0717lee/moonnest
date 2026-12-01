#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(tr -d '\r\n' < "$ROOT/VERSION")
EXE="$ROOT/_build/native/release/build/cmd/moonnest/moonnest"
if [ ! -f "$EXE" ]; then
  EXE="$EXE.exe"
fi
if [ ! -f "$EXE" ]; then
  echo "Native release executable not found. Run moon build cmd/moonnest --target native --release first." >&2
  exit 1
fi
OUT=${1:-"$ROOT/dist"}
case "$(uname -s)" in
  Linux) PLATFORM=linux ;;
  Darwin) PLATFORM=macos ;;
  *) PLATFORM=native ;;
esac
case "$(uname -m)" in
  x86_64|amd64) ARCH=x86_64 ;;
  arm64|aarch64) ARCH=aarch64 ;;
  *) ARCH=$(uname -m) ;;
esac
STAGE="$OUT/moonnest-$VERSION-$PLATFORM-$ARCH"
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp "$EXE" "$STAGE/moonnest"
cp "$ROOT/README.mbt.md" "$STAGE/README.md"
cp "$ROOT/README.zh-CN.mbt.md" "$STAGE/README.zh-CN.md"
sed -i.bak 's/README\.zh-CN\.mbt\.md/README.zh-CN.md/g' "$STAGE/README.md"
sed -i.bak 's/README\.mbt\.md/README.md/g' "$STAGE/README.zh-CN.md"
rm "$STAGE/README.md.bak" "$STAGE/README.zh-CN.md.bak"
cp "$ROOT/CHANGELOG.md" "$STAGE/CHANGELOG.md"
cp "$ROOT/VERSION" "$STAGE/VERSION"
cp "$ROOT/LICENSE" "$STAGE/LICENSE"
cp "$ROOT/THIRD_PARTY_NOTICES.txt" "$STAGE/THIRD_PARTY_NOTICES.txt"
cp -R "$ROOT/examples" "$STAGE/examples"
"$STAGE/moonnest" version
ARCHIVE="$OUT/moonnest-$VERSION-$PLATFORM-$ARCH.zip"
rm -f "$ARCHIVE"
(cd "$STAGE" && zip -qr "$ARCHIVE" .)
echo "$ARCHIVE"
