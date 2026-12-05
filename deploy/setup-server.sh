#!/usr/bin/env bash
# 一次性：在服务器上安装 nginx 站点配置并重新加载。之后改了 deploy/nginx.conf 也用它。
# DNS 的 A 记录 janus.liduoyu.site -> 服务器 IP 要先加好（DNSPod）。
set -euo pipefail
cd "$(dirname "$0")/.."
HOST="${JANUS_SITE_HOST:-ubuntu@150.158.40.82}"

ssh "$HOST" 'sudo tee /etc/nginx/sites-available/janus-site >/dev/null' < deploy/nginx.conf
ssh "$HOST" 'set -e
  sudo mkdir -p /var/www/janus-site/releases
  sudo ln -sfn /etc/nginx/sites-available/janus-site /etc/nginx/sites-enabled/janus-site
  sudo nginx -t
  sudo systemctl reload nginx'
echo "nginx 已加载 janus-site"
