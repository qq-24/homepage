param(
    [switch]$NoDeploy
)

$ErrorActionPreference = 'Stop'

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
} catch {
}

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location -LiteralPath $root

if (-not $NoDeploy) {
    Write-Host '==> 1/3 构建并部署网站'
    & (Join-Path $root '系统\scripts\deploy.ps1')
    if ($LASTEXITCODE -ne 0) {
        throw "deploy.ps1 失败（退出码 $LASTEXITCODE）"
    }
} else {
    Write-Host '==> 1/3 已跳过部署（-NoDeploy）'
}

Write-Host ''
Write-Host '==> 2/3 提交 Git 改动'
$before = (& git rev-parse HEAD 2>$null)
if ($LASTEXITCODE -ne 0) {
    throw 'git rev-parse 失败，请确认 git 可用'
}
$before = ($before | Out-String).Trim()

$status = & git status --porcelain
if ($LASTEXITCODE -ne 0) {
    throw 'git status 失败，请确认 git 可用'
}
if (-not (($status -join '').Trim())) {
    Write-Host '没有需要提交的改动。'
} else {
    & git add -A
    if ($LASTEXITCODE -ne 0) {
        throw 'git add 失败'
    }
    # 提交信息用纯英文，避免 Windows 控制台编码导致 git 输出异常
    $msg = 'site update: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm')
    $commitOutput = & git commit -m $msg 2>&1
    $commitExit = $LASTEXITCODE
    $commitOutput | ForEach-Object { Write-Host $_ }
    $after = (& git rev-parse HEAD 2>$null)
    $after = ($after | Out-String).Trim()
    if ($after -eq $before) {
        throw 'git commit 失败'
    }
    if ($commitExit -ne 0) {
        Write-Host '提示：git commit 返回非零退出码，但提交已成功生成。' -ForegroundColor Yellow
    }
    Write-Host '已生成本地提交。'
}

Write-Host ''
Write-Host '==> 3/3 同步到 GitHub'
$aheadText = (& git rev-list --count '@{u}..HEAD' 2>$null)
if ($LASTEXITCODE -ne 0 -or $null -eq $aheadText) {
    $ahead = 1
} else {
    $ahead = [int](($aheadText | Out-String).Trim())
}
if ($ahead -gt 0) {
    Write-Host ("本地有 " + $ahead + " 个提交未推送到 GitHub，正在推送……")
    & git push origin HEAD
    if ($LASTEXITCODE -ne 0) {
        Write-Host '警告：推送到 GitHub 失败，但网站已经部署成功、本地提交已保存。稍后重新运行即可补推。' -ForegroundColor Yellow
        exit 1
    }
    Write-Host '已推送到 GitHub。' -ForegroundColor Green
} else {
    Write-Host 'GitHub 已经是最新，无需推送。'
}

Write-Host ''
Write-Host '全部完成：https://069612.xyz/' -ForegroundColor Green