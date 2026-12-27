# qmh 的小站（069612.xyz）

个人主页 + 博客，Hugo（主题 PaperMod）静态站。

- 线上地址：<https://069612.xyz/>
- 仓库：<https://github.com/qq-24/homepage>（公开）

## 目录

| 路径 | 说明 |
|---|---|
| `hugo.yaml` | 站点配置（标题、菜单、首页 profile、搜索等） |
| `content/posts/` | 文章（Markdown） |
| `content/about.md` | 关于页 |
| `content/search.md` / `content/archives.md` | 搜索页 / 归档页 |
| `layouts/_partials/comments.html` | 评论区（自托管 Artalk，`comment.069612.xyz`） |
| `layouts/_partials/extend_footer.html` | 访问统计（自托管 GoatCounter，`stats.069612.xyz`） |
| `themes/PaperMod/` | 主题（直接随仓库携带） |
| `tools/hugo.exe` | 本地 Hugo（不进 git） |

## 写文章

### 最省事：双击「写新文章.cmd」

1. 双击 `写新文章.cmd`，在黑框里输入文章标题并回车；
2. 自动在 `content/posts/` 生成当天日期的 Markdown 文件（元数据已填好），并用系统默认程序打开；
3. 写完保存，双击 `发布网站.cmd` 一键上线（构建 → 上传服务器 → git 提交并推送）。

也可以继续手动新建 `content/posts/xxx.md`，格式参考 `content/posts/hello-world.md`：

```markdown
---
title: "标题"
date: 2026-12-27T20:00:00+08:00
draft: false
tags: ["日常"]
summary: "摘要"
---

正文……
```

文章页自动带评论区（`comments: false` 可单独关闭）。

## 本地预览

```powershell
.\tools\hugo.exe server -D
# 打开 http://localhost:1313/
```

## 部署

双击 `发布网站.cmd`，或命令行：

```powershell
pwsh -File .\deploy.ps1
```

做的事：`hugo --minify` 构建到 `public/` → 打包 scp 到服务器 → 解压到 `/mnt/hdd2/homepage/public`（Caddy :8082 服务，cloudflared 隧道曝光为 `069612.xyz` 根域）。

`发布网站.cmd` 比 `deploy.ps1` 多做了 `git add/commit/push`（提交信息用纯英文自动生成，并会自动补推本地未推送的提交）；只部署不提交则直接跑 `deploy.ps1`。

## 服务器上的配套服务

| 地址 | 服务 | 端口 | 数据 |
|---|---|---|---|
| `https://069612.xyz/` | Hugo 静态站（Caddy :8082） | 127.0.0.1:8082 | `/mnt/hdd2/homepage/public` |
| `https://wordle.069612.xyz/` | Wordle 四六级版（Caddy :8083） | 127.0.0.1:8083 | `/mnt/hdd2/wordle/site` |
| `https://comment.069612.xyz/` | Artalk 评论（systemd `artalk.service`） | 127.0.0.1:23366 | `/mnt/hdd2/artalk/` |
| `https://stats.069612.xyz/` | GoatCounter 统计（systemd `goatcounter.service`） | 127.0.0.1:18091 | `/mnt/hdd2/goatcounter/goatcounter-data/` |

旧地址 `069612.xyz/wordle/...` 会 301 跳到 `wordle.069612.xyz/...`（Caddy :8080）。

服务器配置：`/etc/cloudflared/config.yml`、`/etc/caddy/Caddyfile`（改前都留有 `.bak-20261227-*` 备份）。