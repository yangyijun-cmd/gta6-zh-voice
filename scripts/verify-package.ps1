# ============================================================
# GTA6 中文语音插件（zh-voice）· 发布包 / 仓库清单校验脚本
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File .\verify-package.ps1
#   powershell -ExecutionPolicy Bypass -File .\verify-package.ps1 -Dir "D:\...\v1.0.1_社区分享版"
#
# 检查：
#   - SHA256SUMS.txt 内所有文件哈希
#   - zh-voice.pack 的 VVPK 头、pack_id、大小、SHA-256 与 manifest 一致
# ============================================================
param(
    [string]$Dir = '.'
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($Dir) -or $Dir -eq '.') { $Dir = $scriptDir }
$dirPath = (Resolve-Path -LiteralPath $Dir).Path
$sumsPath = Join-Path $dirPath 'SHA256SUMS.txt'
if (-not (Test-Path -LiteralPath $sumsPath)) { throw "找不到 SHA256SUMS.txt：$sumsPath" }
$lines = [System.IO.File]::ReadAllLines($sumsPath, [System.Text.Encoding]::UTF8) | Where-Object { $_.Trim() -ne '' }
$bad = 0; $n = 0
foreach ($line in $lines) {
    if ($line -notmatch '^([0-9A-Fa-f]{64})\s{2}(.+)$') {
        Write-Warning "无法解析行：$line"; $bad++; continue
    }
    $expected = $Matches[1].ToUpperInvariant()
    $rel = $Matches[2].Trim().Replace('/', '\')
    $p = Join-Path $dirPath $rel
    if (-not (Test-Path -LiteralPath $p)) { Write-Host "MISSING $rel"; $bad++; continue }
    $actual = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($actual -ne $expected) { Write-Host "FAIL $rel`n  expected $expected`n  actual   $actual"; $bad++ }
    else { Write-Host "OK   $rel" }
    $n++
}
# 校验 manifest 与 zh-voice.pack 头部
$manifests = Get-ChildItem -LiteralPath $dirPath -Filter 'manifest_v*.json' -File -ErrorAction SilentlyContinue
$packPath = Join-Path $dirPath 'zh-voice.pack'
if ($manifests -and (Test-Path -LiteralPath $packPath)) {
    $man = Get-Content -LiteralPath $manifests[0].FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    $fs = [System.IO.File]::OpenRead($packPath)
    try { $hdr = New-Object byte[] 128; $read = $fs.Read($hdr, 0, 128) } finally { $fs.Close() }
    if ($read -lt 128 -or [System.Text.Encoding]::ASCII.GetString($hdr, 0, 4) -ne 'VVPK') { Write-Host 'FAIL pack header'; $bad++ }
    else {
        $packId = ([BitConverter]::ToUInt32($hdr, 0x7C)).ToString('x8')
        if ($packId -ne $man.pack.pack_id) { Write-Host "FAIL pack_id: $packId != $($man.pack.pack_id)"; $bad++ }
        else { Write-Host "OK   pack_id $packId" }
    }
    $size = (Get-Item -LiteralPath $packPath).Length
    if ($size -ne [int64]$man.pack.size_bytes) { Write-Host "FAIL pack size: $size != $($man.pack.size_bytes)"; $bad++ }
    else { Write-Host "OK   pack size $size" }
    $packHash = (Get-FileHash -LiteralPath $packPath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($packHash -ne $man.pack.sha256.ToUpperInvariant()) { Write-Host 'FAIL pack sha256 vs manifest'; $bad++ }
    else { Write-Host 'OK   pack sha256 vs manifest' }
}
if ($bad -gt 0) {
    Write-Host ''
    Write-Host "VERIFY FAILED：$bad 项异常 / 共 $n 个文件"
    exit 1
}
Write-Host ''
Write-Host "VERIFY OK：$n 个文件"
exit 0