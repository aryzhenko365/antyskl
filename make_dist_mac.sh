#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

APP_NAME="Antiskleroznik"
APP_DIR="${APP_NAME}.app"

if [[ ! -d "$APP_DIR" ]]; then
  echo "Не знайдено ${APP_DIR}. Спочатку виконайте ./package_macos_app.sh"
  exit 1
fi

rm -rf "dist/macOS/${APP_DIR}"
cp -R "$APP_DIR" "dist/macOS/${APP_DIR}"

echo "OK: dist/macOS/${APP_DIR}"

