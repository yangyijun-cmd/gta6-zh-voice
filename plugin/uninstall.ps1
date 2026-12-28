# GTA6 中文语音插件（zh-voice）· 一键卸载
# 用法：powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
param(
    [string]$ModsDir = ''
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$installer = Join-Path $here 'install.ps1'
if (-not (Test-Path -LiteralPath $installer)) { throw "缺少 install.ps1：$installer" }
if ([string]::IsNullOrWhiteSpace($ModsDir)) {
    & $installer -Uninstall
} else {
    & $installer -Uninstall -ModsDir $ModsDir
}