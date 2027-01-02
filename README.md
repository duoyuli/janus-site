# Janus 官网

[Janus](https://github.com/duoyuli/Janus) 的官方网站，线上地址 <https://janus.liduoyu.site/>，中文在 `/zh/`。

纯静态页，不依赖 Node：一份模板加两份文案，由 Python 标准库脚本生成。

```
src/index.html      页面模板，{{key}} 换成文案
src/style.css       样式（跟随系统深浅色，可手动切换）
src/site.js         主题切换、语言记忆、下载按钮、首屏拱门打开
i18n/en.json        英文文案
i18n/zh.json        中文文案
assets/             图标、截图和演示动图（从 Janus 仓库同步，转成 WebP）
build.py            生成 dist/
deploy/             nginx 配置和发布脚本
```

## 常用命令

```sh
just serve          # 构建并在 http://localhost:8765 预览
just sync-assets    # 从 ../Janus 同步图标、截图、演示动图、聊天示意图和架构图
just deploy         # 构建并发布到服务器
just setup-server   # 安装或更新服务器上的 nginx 配置
```

## 改文案

文案在 `i18n/*.json`，值里可以写 HTML（链接、`<code>`、`<br>`）。两种语言的键必须一致：模板用到却缺的键、文案里多出来的键，`build.py` 都会报错。文案跟着 Janus 的 README 走，产品行为变了先改 README，再同步到这里。

截图是 Janus 仓库 `docs/assets/screenshots/` 里的真实界面（`just screenshots` 重拍），中英文、深浅色各一套。Janus 重拍后在这里运行 `just sync-assets` 再发布。

下载按钮没有写死版本号：打开页面时由 `src/site.js` 问 GitHub 最新版本里的安装包，问不到就去最新版本的发布页。安装包改名时，那里的匹配规则一起改。

## 部署

服务器 `ubuntu@150.158.40.82`（可用 `JANUS_SITE_HOST` 换），nginx 用服务器上共用的 `*.liduoyu.site` 泛域名证书，见服务器上的 `/etc/nginx/https-auto-cert-multi-site.md`。

- DNS：DNSPod 上 `janus` 的 A 记录指向服务器。
- nginx：`deploy/nginx.conf` 装到 `/etc/nginx/sites-available/janus-site`（`just setup-server`）。
- 发布：`just deploy` 把 `dist/` 放进 `/var/www/janus-site/releases/<时间>-<提交>`，再把 `current` 切过去，保留最近 5 次。回滚就把 `current` 指回上一个目录。
