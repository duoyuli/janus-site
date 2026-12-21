# Janus 官网

default:
    @just --list

# 生成 dist/（英文在根目录，中文在 /zh/）
build:
    python3 build.py

# 本地预览：http://localhost:8765
serve: build
    python3 -m http.server 8765 -d dist

# 从 Janus 仓库同步图标、截图、演示动图、微信示意图和架构图（默认 ../Janus）
sync-assets path="../Janus":
    scripts/sync-assets.sh {{path}}

# 构建并发布到服务器
deploy:
    deploy/deploy.sh

# 安装或更新服务器上的 nginx 配置
setup-server:
    deploy/setup-server.sh
