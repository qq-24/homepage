param(
    [string]$Title,
    [switch]$NoOpen
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$postsDir = Join-Path $root '系统\content\posts'
if (-not (Test-Path -LiteralPath $postsDir)) {
    throw "找不到文章目录：$postsDir（请确认脚本放在 个人主页 文件夹里）"
}

if ([string]::IsNullOrWhiteSpace($Title)) {
    Write-Host ''
    Write-Host '=========================================='
    Write-Host '  写新文章 - qmh 的小站'
    Write-Host '=========================================='
    Write-Host ''
    while ([string]::IsNullOrWhiteSpace($Title)) {
        $Title = Read-Host '请输入文章标题'
        if ($null -ne $Title) {
            $Title = ($Title -replace '[\r\n]+', ' ').Trim()
        }
        if ([string]::IsNullOrWhiteSpace($Title)) {
            Write-Host '标题不能为空，请重新输入。' -ForegroundColor Yellow
        }
    }
}

$now = Get-Date
$dateStr = $now.ToString('yyyy-MM-ddTHH:mm:sszzz')

# 生成文件名：英文/数字标题用 slug，中文标题用日期+时间
$slug = ($Title.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
if ([string]::IsNullOrEmpty($slug)) {
    $baseName = $now.ToString('yyyy-MM-dd-HHmm')
} else {
    if ($slug.Length -gt 40) {
        $slug = $slug.Substring(0, 40).Trim('-')
    }
    $baseName = $now.ToString('yyyy-MM-dd') + '-' + $slug
}

$fileName = $baseName + '.md'
$filePath = Join-Path $postsDir $fileName
$n = 2
while (Test-Path -LiteralPath $filePath) {
    $fileName = $baseName + '-' + $n + '.md'
    $filePath = Join-Path $postsDir $fileName
    $n++
}

$safeTitle = $Title.Replace('\', '\\').Replace('"', '\"')
$content = @"
---
title: "$safeTitle"
date: $dateStr
draft: false
tags: []
---

<!-- 从这里开始写正文，写完保存即可 -->
"@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($filePath, $content + "`n", $utf8NoBom)

$postSlug = $fileName -replace '\.md$', ''
Write-Host ''
Write-Host ("已创建：" + $filePath) -ForegroundColor Green
Write-Host ("发布后的地址：https://069612.xyz/posts/" + $postSlug + "/")
Write-Host '写完后保存，双击「发布网站.cmd」即可上线。'
Write-Host ''

if (-not $NoOpen) {
    Write-Host '正在用系统默认程序打开……'
    try {
        Start-Process -FilePath $filePath | Out-Null
    } catch {
        Write-Host '默认程序打开失败，改用记事本打开。' -ForegroundColor Yellow
        Start-Process -FilePath 'notepad.exe' -ArgumentList ('"' + $filePath + '"')
    }
}