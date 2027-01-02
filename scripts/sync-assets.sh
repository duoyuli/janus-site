#!/usr/bin/env bash
# 从本机的 Janus 仓库同步图标、截图、演示动图、聊天示意图和架构图，都转成 WebP。
# 用法：scripts/sync-assets.sh [Janus 仓库路径]，默认 ../Janus
set -euo pipefail
cd "$(dirname "$0")/.."
src="${1:-../Janus}/docs/assets"
[ -d "$src/screenshots" ] || { echo "找不到 $src/screenshots" >&2; exit 1; }
command -v cwebp >/dev/null && command -v gif2webp >/dev/null || { echo "需要 cwebp 和 gif2webp（brew install webp）" >&2; exit 1; }

mkdir -p assets/shots
rm -f assets/shots/*
for f in "$src"/screenshots/*.png; do
  cwebp -quiet -q 86 -m 6 "$f" -o "assets/shots/$(basename "${f%.png}").webp"
done
cp "$src/icon.png" assets/icon.png
sips -z 64 64 assets/icon.png --out assets/favicon.png >/dev/null
sips -z 180 180 assets/icon.png --out assets/apple-touch-icon.png >/dev/null
for lang in en zh; do
  # 分享图：交付页的上半部分，裁成 1200×630。偏移写 1，写 0 时 sips 会改成居中裁
  sips --resampleWidth 1200 "$src/screenshots/delivery-$lang-light.png" --out "assets/og-$lang.png" >/dev/null
  sips --cropToHeightWidth 630 1200 --cropOffset 1 0 "assets/og-$lang.png" >/dev/null
done
# 演示动图：首屏用，转成无损的动态 WebP，文字清楚，比 GIF 小一半。每张要转半分钟，同时转
mkdir -p assets/demo
rm -f assets/demo/*
pids=()
for f in "$src"/demo/*.gif; do
  gif2webp -quiet -q 100 -m 6 "$f" -o "assets/demo/$(basename "${f%.gif}").webp" &
  pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid"; done
# 微信、飞书、Telegram 示意图：管家一节「它怎么替你办事」用。圆角外面是透明的，靠 WebP 的透明通道留住
mkdir -p assets/channels
rm -f assets/channels/*
for f in "$src"/channels/*.png; do
  cwebp -quiet -q 86 -m 6 "$f" -o "assets/channels/$(basename "${f%.png}").webp"
done
# 架构图：常见问题里「怎么实现」用，宽 2400 够看清字
for lang in en zh; do
  cwebp -quiet -q 88 -m 6 -resize 2400 0 "$src/architecture/architecture-$lang.png" -o "assets/architecture-$lang.webp"
done
du -sh assets
