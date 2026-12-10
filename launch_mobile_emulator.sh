#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_BIN="$PROJECT_DIR/build/linux/x64/release/bundle/fcc_revtrack"
FLUTTER_BIN="${FLUTTER_BIN:-/home/osmandb/development/flutter/bin/flutter}"

if [[ ! -x "$BUNDLE_BIN" ]]; then
  echo "Building FCC RevTrack Mobile Emulator (Linux release)..."
  cd "$PROJECT_DIR"
  "$FLUTTER_BIN" build linux --release
fi

echo "Launching FCC RevTrack Mobile Emulator..."
exec "$BUNDLE_BIN" "$@"
