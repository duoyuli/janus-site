#!/usr/bin/env bash
# 从本机的 Janus 仓库同步图标和截图，截图转成 WebP。
# 用法：scripts/sync-assets.sh [Janus 仓库路径]，默认 ../Janus
set -euo pipefail
cd "$(dirname "$0")/.."
src="${1:-../Janus}/docs/assets"
[ -d "$src/screenshots" ] || { echo "找不到 $src/screenshots" >&2; exit 1; }
command -v cwebp >/dev/null || { echo "需要 cwebp（brew install webp）" >&2; exit 1; }

mkdir -p assets/shots
rm -f assets/shots/*
for f in "$src"/screenshots/*.png; do
  cwebp -quiet -q 86 -m 6 "$f" -o "assets/shots/$(basename "${f%.png}").webp"
done
cp "$src/icon.png" assets/icon.png
sips -z 64 64 assets/icon.png --out assets/favicon.png >/dev/null
sips -z 180 180 assets/icon.png --out assets/apple-touch-icon.png >/dev/null
for lang in en zh; do
  sips --resampleWidth 1200 "$src/screenshots/delivery-$lang-light.png" --out "assets/og-$lang.png" >/dev/null
done
du -sh assets
