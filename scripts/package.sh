#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(tr -d '\r\n' < "$ROOT/VERSION")
EXE="$ROOT/_build/native/release/build/cmd/moonnest/moonnest"
if [ ! -f "$EXE" ]; then
  echo "Native release executable not found. Run moon build cmd/moonnest --target native --release first." >&2
  exit 1
fi
OUT=${1:-"$ROOT/dist"}
STAGE="$OUT/moonnest-$VERSION-native"
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp "$EXE" "$STAGE/moonnest"
cp "$ROOT/README.mbt.md" "$STAGE/README.md"
cp "$ROOT/CHANGELOG.md" "$STAGE/CHANGELOG.md"
cp "$ROOT/VERSION" "$STAGE/VERSION"
cp "$ROOT/LICENSE" "$STAGE/LICENSE"
cp "$ROOT/THIRD_PARTY_NOTICES.txt" "$STAGE/THIRD_PARTY_NOTICES.txt"
cp -R "$ROOT/examples" "$STAGE/examples"
ARCHIVE="$OUT/moonnest-$VERSION-native.zip"
rm -f "$ARCHIVE"
(cd "$STAGE" && zip -qr "$ARCHIVE" .)
echo "$ARCHIVE"
