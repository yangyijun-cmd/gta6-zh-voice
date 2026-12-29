# ============================================================
# GTA6 中文语音插件（zh-voice）· 发布打包脚本
#
# 用法（在仓库根目录或 scripts 目录均可）：
#   powershell -ExecutionPolicy Bypass -File .\scripts\package-release.ps1 `
#       -PackPath "..\..\..\plugin\zh-voice.pack"
#
# 作用：
#   1. 校验 zh-voice.pack 的 SHA-256 与 plugin/version.json 一致
#   2. 组装冻结发布目录 release/<版本>_社区分享版/
#   3. 生成 SHA256SUMS.txt 并用 7-Zip LZMA2 极限无损压缩为
#      release/GTA6-zh-voice_<版本>_community.7z（单附件 < 2GB）
# ============================================================
param(
    [string]$PackPath = '',
    [string]$Version = '',
    [string]$OutDir = '',
    [string]$SevenZip = '',
    [int]$Threads = 8,
    [switch]$SkipVerify
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$projectRoot = Split-Path -Parent (Split-Path -Parent $repo)
if ([string]::IsNullOrWhiteSpace($Version)) {
    $verJson = Get-Content -LiteralPath (Join-Path $repo 'plugin\version.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $Version = $verJson.release_tag
}
$verNo = $Version.TrimStart('v')
$verJsonPath = Join-Path $repo 'plugin\version.json'
$ver = Get-Content -LiteralPath $verJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json

if ([string]::IsNullOrWhiteSpace($PackPath)) {
    $PackPath = Join-Path $projectRoot 'plugin\zh-voice.pack'
}
if (-not (Test-Path -LiteralPath $PackPath)) { throw "找不到配音包：$PackPath" }
$PackPath = (Resolve-Path -LiteralPath $PackPath).Path

# 1) 校验 pack
$hash = (Get-FileHash -LiteralPath $PackPath -Algorithm SHA256).Hash.ToUpperInvariant()
if (-not $SkipVerify) {
    if ($hash -ne $ver.pack.sha256.ToUpperInvariant()) {
        throw "zh-voice.pack SHA-256 不匹配！`n实际：$hash`n版本清单：$($ver.pack.sha256)`n如果确实要发布新包，请先更新 plugin/version.json 与 release/manifest_$Version.json。"
    }
}
$fs = [System.IO.File]::OpenRead($PackPath)
try {
    $hdr = New-Object byte[] 128
    $read = $fs.Read($hdr, 0, 128)
} finally { $fs.Close() }
if ($read -lt 128 -or [System.Text.Encoding]::ASCII.GetString($hdr, 0, 4) -ne 'VVPK') { throw "不是有效的 VVPK 配音包：$PackPath" }
$packId = ([BitConverter]::ToUInt32($hdr, 0x7C)).ToString('x8')
if ($packId -ne $ver.pack.pack_id) { throw "pack_id 不匹配：实际 $packId，清单 $($ver.pack.pack_id)" }
Write-Host "配音包校验通过：$PackPath"
Write-Host "  pack_id=$packId  size=$((Get-Item -LiteralPath $PackPath).Length)  sha256=$hash"

# 2) 组装发布目录
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $projectRoot "release\${Version}_社区分享版"
}
if (Test-Path -LiteralPath $OutDir) { Remove-Item -LiteralPath $OutDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $OutDir 'docs') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $OutDir 'samples') | Out-Null

Copy-Item -LiteralPath $PackPath -Destination (Join-Path $OutDir 'zh-voice.pack') -Force
foreach ($f in 'install.ps1', 'uninstall.ps1', 'vicki-voice.ini.template', '一键安装.bat', '一键卸载.bat', 'version.json') {
    Copy-Item -LiteralPath (Join-Path $repo "plugin\$f") -Destination (Join-Path $OutDir $f) -Force
}
Copy-Item -LiteralPath (Join-Path $repo 'scripts\verify-package.ps1') -Destination (Join-Path $OutDir 'verify-package.ps1') -Force
foreach ($f in 'LICENSE', 'LICENSE-CONTENT.md') {
    Copy-Item -LiteralPath (Join-Path $repo $f) -Destination (Join-Path $OutDir $f) -Force
}
$manifestSrc = Join-Path $repo "release\manifest_${Version}.json"
if (Test-Path -LiteralPath $manifestSrc) {
    Copy-Item -LiteralPath $manifestSrc -Destination (Join-Path $OutDir "manifest_${Version}.json") -Force
}
$notesSrc = Join-Path $repo "release\发布说明_${Version}.md"
if (Test-Path -LiteralPath $notesSrc) {
    Copy-Item -LiteralPath $notesSrc -Destination (Join-Path $OutDir '发布说明.md') -Force
}
$docs = @('安装指南.md', '常见问题.md', '已知问题.md')
foreach ($d in $docs) {
    $src = Join-Path $repo "docs\$d"
    if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $OutDir "docs\$d") -Force }
}
if (Test-Path -LiteralPath (Join-Path $repo 'samples')) {
    Get-ChildItem -LiteralPath (Join-Path $repo 'samples') -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $OutDir "samples\$($_.Name)") -Force
    }
}
# 生成 release 使用说明（简短版）
$quick = @"
# GTA6 中文语音插件 · ${Version} 社区分享版

1. 解压本目录到任意位置；
2. 双击 `一键安装.bat`，或运行：
   `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live`
3. 自动找不到 story000.rpf 时，用 `-Archive "你的路径\story000.rpf"` 指定；
4. 重启游戏（Americas Launcher / VODKA），查看 `%LOCALAPPDATA%\vodka\mods\vicki-voice.log`；
5. 卸载：`powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall`。

详细说明见 `发布说明.md` 与 `docs\` 目录。仅限非商业用途，详见 `LICENSE-CONTENT.md`。
"@
Set-Content -LiteralPath (Join-Path $OutDir 'README.md') -Value $quick -Encoding UTF8

# 3) 生成 SHA256SUMS.txt（相对路径，统一用 /）
$all = Get-ChildItem -LiteralPath $OutDir -Recurse -File | Where-Object { $_.Name -ne 'SHA256SUMS.txt' } | Sort-Object FullName
$sums = New-Object System.Collections.Generic.List[string]
foreach ($f in $all) {
    $rel = $f.FullName.Substring($OutDir.Length).TrimStart('\').Replace('\', '/')
    $h = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToUpperInvariant()
    $sums.Add("$h  $rel")
}
[System.IO.File]::WriteAllText((Join-Path $OutDir 'SHA256SUMS.txt'), ($sums -join "`n") + "`n", (New-Object System.Text.UTF8Encoding -ArgumentList $false))

# 4) 用 7-Zip LZMA2 极限无损压缩（2.3GB 原始包可压到 2GB 以内，适配 GitHub Release 单附件限制）
if ([string]::IsNullOrWhiteSpace($SevenZip)) {
    $candidates = @(
        (Join-Path $env:ProgramFiles '7-Zip\7z.exe'),
        (Join-Path ${env:ProgramFiles(x86)} '7-Zip\7z.exe'),
        'C:\Program Files\7-Zip\7z.exe'
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
    if ($candidates) { $SevenZip = $candidates[0] }
    else {
        $cmd = Get-Command 7z -ErrorAction SilentlyContinue
        if ($cmd) { $SevenZip = $cmd.Source }
    }
}
if ([string]::IsNullOrWhiteSpace($SevenZip) -or -not (Test-Path -LiteralPath $SevenZip)) {
    throw '找不到 7-Zip（7z.exe）。请安装 7-Zip 或用 -SevenZip 指定 7z.exe 路径。'
}
$archive = Join-Path $projectRoot "release\GTA6-zh-voice_${Version}_community.7z"
if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -Force }
$sevenArgs = @(
    'a', '-t7z', $archive, $OutDir,
    '-mx=9', '-ms=on',
    '-m0=lzma2:d=512m:fb=273:lc=4:lp=0:pb=2',
    "-mmt=$Threads",
    '-bso0', '-bsp0'
)
& $SevenZip @sevenArgs
if ($LASTEXITCODE -ne 0) { throw "7-Zip 压缩失败，退出码 $LASTEXITCODE" }
$archiveHash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToUpperInvariant()
Write-Host ''
Write-Host "发布目录：$OutDir"
Write-Host "分享压缩包：$archive"
Write-Host "  size=$((Get-Item -LiteralPath $archive).Length)  sha256=$archiveHash"
Write-Host '完成。'