#!/bin/bash
# Oyunun web dosyalarını (deponun kökü ya da web-deploy klasörü) ios/oyun içine kopyalar, sonra Xcode projesini üretir.
set -euo pipefail
cd "$(dirname "$0")"
K="${1:-..}"
rm -rf oyun && mkdir oyun
cp "$K/oyun.js" oyun/ && cp -R "$K/a" "$K/assets" oyun/
cp oyun-index.html oyun/index.html
xcodegen generate
