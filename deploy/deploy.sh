#!/usr/bin/env bash
# 构建并发布到服务器：上传到 releases/<时间>-<提交>，再原子地切换 current，保留最近 5 次。
set -euo pipefail
cd "$(dirname "$0")/.."
HOST="${JANUS_SITE_HOST:-ubuntu@150.158.40.82}"
DIR=/var/www/janus-site

python3 build.py

rev="$(git rev-parse --short HEAD 2>/dev/null || echo nogit)"
[ -z "$(git status --porcelain 2>/dev/null)" ] || rev="$rev-dirty"
release="$(date -u +%Y%m%dT%H%M%SZ)-$rev"

COPYFILE_DISABLE=1 tar --no-xattrs -C dist -czf - . | ssh "$HOST" "set -e
  sudo mkdir -p $DIR/releases/$release
  sudo tar -C $DIR/releases/$release -xzf - --no-same-owner
  sudo find $DIR/releases/$release -type d -exec chmod 755 {} +
  sudo find $DIR/releases/$release -type f -exec chmod 644 {} +
  sudo ln -sfn $DIR/releases/$release $DIR/current.next
  sudo mv -T $DIR/current.next $DIR/current
  cd $DIR/releases && ls -1t | tail -n +6 | xargs -r sudo rm -rf"

echo "已发布 $release"
echo "https://janus.liduoyu.site/"
