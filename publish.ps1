param(
    [switch]$NoDeploy
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $root

if (-not $NoDeploy) {
    Write-Host '==> 1/3 构建并部署网站'
    & (Join-Path $root 'deploy.ps1')
    if ($LASTEXITCODE -ne 0) {
        throw "deploy.ps1 失败（退出码 $LASTEXITCODE）"
    }
} else {
    Write-Host '==> 1/3 已跳过部署（-NoDeploy）'
}

Write-Host ''
Write-Host '==> 2/3 提交 Git 改动'
$status = & git status --porcelain
if ($LASTEXITCODE -ne 0) {
    throw 'git status 失败，请确认 git 可用'
}
if ([string]::IsNullOrWhiteSpace(($status -join ''))) {
    Write-Host '没有需要提交的改动。'
} else {
    & git add -A
    if ($LASTEXITCODE -ne 0) {
        throw 'git add 失败'
    }
    $msg = '更新站点：' + (Get-Date -Format 'yyyy-MM-dd HH:mm')
    & git commit -m $msg
    if ($LASTEXITCODE -ne 0) {
        throw 'git commit 失败'
    }

    Write-Host ''
    Write-Host '==> 3/3 推送到 GitHub'
    & git push origin HEAD
    if ($LASTEXITCODE -ne 0) {
        Write-Host '警告：推送到 GitHub 失败，但网站已经部署成功。请检查网络后手动执行 git push。' -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host '全部完成：https://069612.xyz/' -ForegroundColor Green