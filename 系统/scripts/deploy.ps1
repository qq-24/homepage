# 构建并部署 069612.xyz 到服务器
# 通常由 publish.ps1 调用，也可运行：pwsh -File .\系统\scripts\deploy.ps1
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$hugo = Join-Path $root '系统\tools\hugo.exe'
$outDir = Join-Path $root '系统\public'
$server = 'qmh@100.109.227.56'
$remote = '/mnt/hdd2/homepage'
$tgz = Join-Path $env:TEMP 'homepage-public.tgz'

Write-Host '==> hugo build'
& $hugo --source $root --destination $outDir --gc --minify
if ($LASTEXITCODE -ne 0) { throw "hugo build failed ($LASTEXITCODE)" }

Write-Host '==> pack & upload'
tar.exe -C $outDir -czf $tgz .
if ($LASTEXITCODE -ne 0) { throw "tar pack failed ($LASTEXITCODE)" }
scp -q $tgz "${server}:/tmp/homepage-public.tgz"
if ($LASTEXITCODE -ne 0) { throw "scp upload failed ($LASTEXITCODE)" }

Write-Host '==> swap on server'
ssh $server "set -e; mkdir -p $remote; rm -rf $remote/public.new; mkdir -p $remote/public.new; tar -xzf /tmp/homepage-public.tgz -C $remote/public.new; rm -rf $remote/public.old; mv $remote/public $remote/public.old; mv $remote/public.new $remote/public; rm -rf $remote/public.old"
if ($LASTEXITCODE -ne 0) { throw "remote swap failed ($LASTEXITCODE)" }

Write-Host '==> done: https://069612.xyz/'