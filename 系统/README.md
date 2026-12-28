# qmh 的小站（069612.xyz）

> 线上地址：<https://069612.xyz/> ｜ 仓库：<https://github.com/qq-24/homepage>（公开）

个人主页 + 博客，Hugo（主题 PaperMod）静态站。

## 根目录怎么用

```
个人主页\
├─ 写新文章.cmd      双击：输入标题 → 自动建文章并用 VS Code 打开
├─ 发布网站.cmd      双击：构建 → 上传服务器 → git 提交并推送
├─ 文章\             常用：所有文章（.md），实际指向 系统\content\posts
├─ 图片\             常用：放图片，实际指向 系统\static\images
├─ 关于我.lnk        改「关于」页面时双击（打开 系统\content\about.md）
└─ 系统\             内部文件（默认隐藏，平时不用管）
```

- `系统\` 默认设了 Windows 隐藏属性；需要看它时，在文件资源管理器勾选“显示隐藏的项目”，或地址栏输入 `系统` 进入。
- `文章`、`图片` 是指向真实目录的文件夹链接，在里面新建、删除、重命名都会直接作用到真实文件；它们和 `关于我.lnk` 只是本机入口，已加入 `.gitignore`，不会进 Git。

## 系统目录（一般不用动）

| 路径 | 说明 |
|---|---|
| `系统/content/posts/` | 文章（Markdown），通过根目录 `文章\` 访问 |
| `系统/content/about.md` 等 | 关于 / 归档 / 搜索页 |
| `系统/static/images/` | 图片，通过根目录 `图片\` 访问；文章里直接写文件名（如 `浴室.png`）即可 |
| `系统/layouts/_partials/` | 评论区（Artalk）、统计（GoatCounter）、favicon 注入 |
| `系统/layouts/_markup/render-image.html` | 图片渲染模板：把正文里的裸文件名自动映射到 `/images/` |
| `系统/themes/PaperMod/` | 主题（随仓库携带） |
| `系统/tools/hugo.exe` | 本地 Hugo（不进 git） |
| `系统/scripts/` | `new-post.ps1` / `deploy.ps1` / `publish.ps1` |
| `系统/public/`、`系统/resources/` | Hugo 构建产物与缓存（不进 git） |
| `系统/.secrets/admin.md` | 评论/统计后台凭据（不进 git） |
| `hugo.yaml`（根目录） | 站点配置，目录位置也在这里配置 |

## 写文章

### 最省事：双击「写新文章.cmd」

1. 双击 `写新文章.cmd`，在黑框里输入文章标题并回车；
2. 自动在 `系统/content/posts/` 生成当天日期的 Markdown 文件（元数据已填好），并用系统默认程序打开；
3. 写完保存，双击 `发布网站.cmd` 一键上线（构建 → 上传服务器 → git 提交并推送）。

也可以手动在 `文章\` 里新建 `xxx.md`，格式参考 `hello-world.md`：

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

### 插入图片

1. 把图片放进 `图片\`（即 `系统\static\images\`），例如 `浴室.png`；
2. 文章里单独一行写：`![浴室](浴室.png)`（只写文件名即可，不用写 `/images/` 路径；原来的 `![浴室](/images/浴室.png)` 也仍然兼容）；
3. 双击 `发布网站.cmd` 上线；图片公网地址是 `https://069612.xyz/images/浴室.png`。

## 本地预览

在 `个人主页` 根目录运行：

```powershell
.\系统\tools\hugo.exe server -D
# 打开 http://localhost:1313/
```

## 部署

双击 `发布网站.cmd`，或：

```powershell
pwsh -File .\系统\scripts\deploy.ps1   # 只构建并上传服务器
pwsh -File .\系统\scripts\publish.ps1  # 构建上传 + git 自动提交推送
```

`publish.ps1` 会：`hugo --minify` 构建到 `系统/public/` → 打包 scp 到服务器 `/mnt/hdd2/homepage/public`（Caddy :8082，cloudflared 隧道暴露为 `069612.xyz`）→ `git add/commit/push`（英文提交信息，自动补推未推送提交）。加 `-NoDeploy` 可跳过部署只做 git。

## 服务器上的配套服务

| 地址 | 服务 | 端口 | 数据 |
|---|---|---|---|
| `https://069612.xyz/` | Hugo 静态站（Caddy :8082） | 127.0.0.1:8082 | `/mnt/hdd2/homepage/public` |
| `https://wordle.069612.xyz/` | Wordle 四六级版（Caddy :8083） | 127.0.0.1:8083 | `/mnt/hdd2/wordle/site` |
| `https://comment.069612.xyz/` | Artalk 评论（systemd `artalk.service`） | 127.0.0.1:23366 | `/mnt/hdd2/artalk/` |
| `https://stats.069612.xyz/` | GoatCounter 统计（systemd `goatcounter.service`） | 127.0.0.1:18091 | `/mnt/hdd2/goatcounter/goatcounter-data/` |

旧地址 `069612.xyz/wordle/...` 会 301 跳到 `wordle.069612.xyz/...`（Caddy :8080）。

服务器配置：`/etc/cloudflared/config.yml`、`/etc/caddy/Caddyfile`（改前都留有 `.bak-20261227-*` 备份）。