#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$ROOT_DIR/src/dist"
MANIFEST_FILE="$ROOT_DIR/src/manifest.json"
BROWSERS=("chrome" "edge" "firefox")

if ! command -v zip >/dev/null 2>&1; then
  echo "Error: 'zip' command not found. Please install zip first (e.g. sudo apt install zip)." >&2
  exit 1
fi

if [[ ! -d "$DIST_DIR" ]]; then
  echo "Error: $DIST_DIR does not exist. Run 'npm run build' first." >&2
  exit 1
fi

VERSION=""
if [[ -f "$MANIFEST_FILE" ]] && command -v node >/dev/null 2>&1; then
  VERSION="$(node -e "const fs=require('fs'); console.log(JSON.parse(fs.readFileSync(process.argv[1],'utf8')).version || '');" "$MANIFEST_FILE")"
fi

SUFFIX=""
if [[ -n "$VERSION" ]]; then
  SUFFIX="-v$VERSION"
fi

echo "Packaging extension builds from $DIST_DIR..."

for browser in "${BROWSERS[@]}"; do
  browser_dir="$DIST_DIR/$browser"
  if [[ ! -d "$browser_dir" ]]; then
    echo "Warning: skipping '$browser' (directory not found: $browser_dir)" >&2
    continue
  fi

  zip_name="${browser}${SUFFIX}.zip"
  zip_path="$DIST_DIR/$zip_name"

  rm -f "$zip_path"
  (
    cd "$browser_dir"
    zip -r -q "$zip_path" . -x "*.zip" "*.xpi"
  )

  echo "Created: $zip_path"
done
