#!/usr/bin/env bash
set -euo pipefail

if ! command -v lazbuild >/dev/null 2>&1; then
  echo "lazbuild не знайдено у PATH. Встановіть Lazarus або додайте lazbuild у PATH."
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

lazbuild "Antiskleroznik.lpi"

echo
echo "Готово. Виконуваний файл у цій папці (або в папці output Lazarus)."
echo "Не забудьте покласти assets/content.txt поряд з програмою."

