#!/usr/bin/env bash
set -euo pipefail

if ! command -v lazbuild >/dev/null 2>&1; then
  echo "lazbuild не знайдено у PATH. Встановіть Lazarus або додайте lazbuild у PATH."
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

APP_NAME="Antiskleroznik"
APP_DIR="${APP_NAME}.app"

echo "Building project..."
lazbuild "Antiskleroznik.lpi"

BIN_PATH="${ROOT_DIR}/${APP_NAME}"
if [[ ! -f "$BIN_PATH" ]]; then
  echo "Не знайдено зібраний бінарник: $BIN_PATH"
  echo "Перевірте Project Options -> Compiler -> Target filename."
  exit 1
fi

echo "Creating app bundle..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/$APP_NAME"
chmod +x "$APP_DIR/Contents/MacOS/$APP_NAME"

cat > "$APP_DIR/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Antiskleroznik</string>
  <key>CFBundleDisplayName</key><string>Antiskleroznik</string>
  <key>CFBundleIdentifier</key><string>local.antiskleroznik.app</string>
  <key>CFBundleExecutable</key><string>Antiskleroznik</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>10.13</string>
</dict>
</plist>
EOF

echo "Done: $APP_DIR"
echo "Можна запускати подвійним кліком у Finder."

