@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "PS=%ProgramFiles%\PowerShell\7\pwsh.exe"
if exist "%PS%" (
  "%PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0系统\scripts\new-post.ps1" %*
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0系统\scripts\new-post.ps1" %*
)
if errorlevel 1 pause