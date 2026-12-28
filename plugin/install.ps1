# ============================================================
# GTA6 中文语音插件（zh-voice）· 社区版安装脚本 v3
#
# 用法（PowerShell）：
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live
#       正式启用：复制配音包、写入 vicki-voice.ini（dry_run=0）并打开注入门控
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#       只装"配置 + 配音包"，dry_run=1（试运行，不改写任何语音）
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
#       卸载并恢复安装前的 protagonist-swap.ini
#
# 可选参数：
#   -Archive <path>   本机 story000.rpf 路径；不填则自动探测常见目录
#   -ModsDir <path>   手动指定 VODKA mods 目录（默认 %LOCALAPPDATA%\vodka\mods）
#   -PackPath <path>  手动指定 zh-voice.pack 路径（默认找脚本同目录）
#   -NoSwap           -Live 时只写 vicki-voice.ini，不改 protagonist-swap.ini
#   -Interactive      找不到 story000.rpf 时在控制台提示输入路径
# ============================================================
param(
    [switch]$Live,
    [switch]$Uninstall,
    [switch]$NoSwap,
    [switch]$Interactive,
    [string]$Archive = '',
    [string]$ModsDir = '',
    [string]$PackPath = ''
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

if ([string]::IsNullOrWhiteSpace($ModsDir)) {
    $ModsDir = Join-Path $env:LOCALAPPDATA 'vodka\mods'
}
$mods = $ModsDir
$bak  = Join-Path $mods '_zhvoice_backup'
$psIni = Join-Path $mods 'protagonist-swap.ini'
$vvIni = Join-Path $mods 'vicki-voice.ini'

function Restore-Pswap {
    $b = Join-Path $bak 'protagonist-swap.ini.old'
    if ((Test-Path -LiteralPath $b) -and (Test-Path -LiteralPath $psIni)) {
        Copy-Item -LiteralPath $b -Destination $psIni -Force
        Write-Host "已恢复 protagonist-swap.ini（$b）"
    } elseif (Test-Path -LiteralPath $b) {
        Write-Host "提示：发现门控备份 $b，但当前 mods 目录没有 protagonist-swap.ini，请手动确认。"
    }
}

if (-not (Test-Path -LiteralPath $mods)) {
    if ($Uninstall) {
        Write-Host "未找到 VODKA mods 目录，无需卸载：$mods"
        exit 0
    }
    throw "找不到 VODKA mods 目录：$mods`n请先确认已用 Americas Launcher / VODKA 运行过游戏，或用 -ModsDir 指定目录。"
}

if ($Uninstall) {
    foreach ($f in 'vicki-voice.ini', 'zh-voice.pack', 'zh-voice-audio.pack', 'zh-voice.pack.tmp') {
        $p = Join-Path $mods $f
        if (Test-Path -LiteralPath $p) {
            Remove-Item -LiteralPath $p -Force
            Write-Host "已移除 $p"
        }
    }
    Restore-Pswap
    Write-Host '已卸载中文语音插件（protagonist-swap.dll 原样保留，备份目录 _zhvoice_backup 保留）。'
    exit 0
}

# ---------- 1) 注入模块 host（不替换、不修改它） ----------
$hostDll = Join-Path $mods 'protagonist-swap.dll'
if (-not (Test-Path -LiteralPath $hostDll)) {
    throw "未找到注入模块 host：$hostDll`n请先安装 protagonist-swap 模组并把 protagonist-swap.dll 放进 mods 目录，再安装本插件。"
}

# ---------- 2) 定位配音包 ----------
if (-not [string]::IsNullOrWhiteSpace($PackPath)) {
    $srcPack = $PackPath
} else {
    $srcPack = Join-Path $here 'zh-voice.pack'
    if (-not (Test-Path -LiteralPath $srcPack)) {
        $parentPack = Join-Path (Split-Path -Parent $here) 'zh-voice.pack'
        if (Test-Path -LiteralPath $parentPack) { $srcPack = $parentPack }
    }
}
if (-not (Test-Path -LiteralPath $srcPack)) {
    throw "找不到配音包 zh-voice.pack：$srcPack`n请把配音包放在 install.ps1 同目录，或用 -PackPath 指定路径。"
}
$srcPack = (Resolve-Path -LiteralPath $srcPack).Path

# 读取 VVPK 头（校验格式并显示 pack_id）
$fs = [System.IO.File]::OpenRead($srcPack)
try {
    $hdr = New-Object byte[] 128
    $read = $fs.Read($hdr, 0, 128)
} finally {
    $fs.Close()
}
if ($read -lt 128) { throw "配音包文件不完整（不足 128 字节）：$srcPack" }
$magic = [System.Text.Encoding]::ASCII.GetString($hdr, 0, 4)
if ($magic -ne 'VVPK') { throw "不是有效的 zh-voice.pack（VVPK 文件头不匹配）：$srcPack" }
$packId = ([BitConverter]::ToUInt32($hdr, 0x7C)).ToString('x8')
$packSize = (Get-Item -LiteralPath $srcPack).Length

# ---------- 3) 复制配音包 ----------
$dstPack = Join-Path $mods 'zh-voice.pack'
$tmpPack = "$dstPack.tmp"
Copy-Item -LiteralPath $srcPack -Destination $tmpPack -Force
Move-Item -LiteralPath $tmpPack -Destination $dstPack -Force
Write-Host ("已复制配音包 → {0}（{1:N0} 字节，pack_id={2}）" -f $dstPack, $packSize, $packId)

# 可选 audio.rpf 第二配音包（存在才复制；ini 未配置 audio_archive/audio_pack 时不会启用）
$srcAudioPack = Join-Path $here 'zh-voice-audio.pack'
if (Test-Path -LiteralPath $srcAudioPack) {
    $dstAudioPack = Join-Path $mods 'zh-voice-audio.pack'
    Copy-Item -LiteralPath $srcAudioPack -Destination $dstAudioPack -Force
    Write-Host ("已复制 audio.rpf 试点包 → {0}（{1:N0} 字节）" -f $dstAudioPack, (Get-Item -LiteralPath $dstAudioPack).Length)
}

# ---------- 4) 定位 story000.rpf ----------
function Find-StoryRpf {
    $skipNames = @('Windows', 'Program Files', 'Program Files (x86)', 'ProgramData', 'AppData',
                   'MSOCache', '$Recycle.Bin', 'System Volume Information', 'PerfLogs', 'Recovery',
                   'node_modules', '.git', '.venv', 'venv', 'Windows.old')
    $roots = @()
    foreach ($d in (Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue)) {
        if ($d.Root -match '^[A-Za-z]:\\$') { $roots += $d.Root }
    }
    foreach ($root in $roots) {
        $queue = New-Object System.Collections.Queue
        $queue.Enqueue(@($root, 0))
        $seen = 0
        while ($queue.Count -gt 0 -and $seen -lt 9000) {
            $item = $queue.Dequeue()
            $dir = $item[0]; $depth = [int]$item[1]
            $seen++
            $direct = Join-Path $dir 'story000.rpf'
            if (Test-Path -LiteralPath $direct -PathType Leaf) { return $direct }
            if ($depth -ge 9) { continue }
            try {
                $subDirs = Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue
            } catch { continue }
            foreach ($sd in $subDirs) {
                if ($skipNames -contains $sd.Name) { continue }
                if ($sd.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
                $queue.Enqueue(@($sd.FullName, ($depth + 1)))
            }
        }
    }
    return $null
}

$arcPath = ''
if (-not [string]::IsNullOrWhiteSpace($Archive)) {
    $arcPath = $Archive.Trim().Trim('"')
} else {
    # 优先复用旧 vicki-voice.ini 里可用的 archive=
    if (Test-Path -LiteralPath $vvIni) {
        $oldIni = Get-Content -LiteralPath $vvIni -Raw -Encoding UTF8
        $m = [regex]::Match($oldIni, '(?m)^archive=(.+)$')
        if ($m.Success) {
            $oldArc = $m.Groups[1].Value.Trim().Trim('"')
            if ($oldArc -ne '' -and (Test-Path -LiteralPath $oldArc -PathType Leaf)) { $arcPath = $oldArc }
        }
    }
    if ($arcPath -eq '') {
        Write-Host '正在自动探测 story000.rpf，请稍候...'
        $found = Find-StoryRpf
        if ($found) { $arcPath = $found }
    }
    if ($arcPath -eq '' -and $Interactive) {
        Write-Host ''
        Write-Host '没有自动找到 story000.rpf。'
        $inputPath = Read-Host '请粘贴 story000.rpf 的完整路径（例如 D:\GTA6\...\pack\story000\story000.rpf）'
        if (-not [string]::IsNullOrWhiteSpace($inputPath)) {
            $arcPath = $inputPath.Trim().Trim('"')
        }
    }
}
if ($arcPath -eq '' -or -not (Test-Path -LiteralPath $arcPath -PathType Leaf)) {
    throw "没有找到 story000.rpf：$arcPath`n请用 -Archive 指定本机路径后重试，例如：`n  powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live -Archive 'D:\...\story000.rpf'"
}
Write-Host ("story000.rpf 已确认：{0}（{1:N0} 字节）" -f $arcPath, (Get-Item -LiteralPath $arcPath).Length)

# ---------- 5) 写入 vicki-voice.ini ----------
$tplPath = Join-Path $here 'vicki-voice.ini.template'
if (-not (Test-Path -LiteralPath $tplPath)) { throw "缺少配置模板：$tplPath" }
if (-not (Test-Path -LiteralPath $bak)) { New-Item -ItemType Directory -Force -Path $bak | Out-Null }
if ((Test-Path -LiteralPath $vvIni) -and -not (Test-Path -LiteralPath (Join-Path $bak 'vicki-voice.ini.old'))) {
    Copy-Item -LiteralPath $vvIni -Destination (Join-Path $bak 'vicki-voice.ini.old') -Force
}
$tpl = Get-Content -LiteralPath $tplPath -Raw -Encoding UTF8
$tpl = [regex]::Replace($tpl, '(?m)^archive=.*$', { param($m) "archive=$arcPath" })
$tpl = [regex]::Replace($tpl, '(?m)^dry_run=\d+', $(if ($Live) { 'dry_run=0' } else { 'dry_run=1' }))
Set-Content -LiteralPath $vvIni -Value $tpl -Encoding UTF8 -NoNewline
Write-Host ("已写入 {0}（dry_run={1}）" -f $vvIni, $(if ($Live) { 0 } else { 1 }))

# ---------- 6) 门控：protagonist-swap.ini ----------
if ($Live -and -not $NoSwap) {
    if (-not (Test-Path -LiteralPath $psIni)) {
        Write-Warning "未找到 $psIni，跳过自动开启门控。请先让 protagonist-swap 初始化，或手动在游戏菜单里开启 vicki_voice。"
    } else {
        $old = Get-Content -LiteralPath $psIni -Raw -Encoding UTF8
        $new = $old
        $new = [regex]::Replace($new, '(?m)^vicki_voice\s*=.*$', 'vicki_voice = on')
        $new = [regex]::Replace($new, '(?m)^mod\s*=.*$', 'mod = on')
        $new = [regex]::Replace($new, '(?m)^lucia\s*=.*$', 'lucia = vicki')
        $new = [regex]::Replace($new, '(?m)^lucia_look\s*=.*$', 'lucia_look = 0')
        if ($new -ne $old) {
            $psBak = Join-Path $bak 'protagonist-swap.ini.old'
            if (-not (Test-Path -LiteralPath $psBak)) {
                Copy-Item -LiteralPath $psIni -Destination $psBak -Force
            }
            Set-Content -LiteralPath $psIni -Value $new -Encoding UTF8 -NoNewline
            Write-Host '已打开注入模块门控：vicki_voice = on, lucia = vicki（原文件已备份，-Uninstall 可恢复）'
        } else {
            Write-Host 'protagonist-swap.ini 门控已是打开状态'
        }
    }
}

Write-Host ''
Write-Host '安装完成。请重启游戏（通过 Americas Launcher / VODKA）。'
Write-Host '日志：%LOCALAPPDATA%\vodka\mods\vicki-voice.log'
Write-Host '  期望看到：PACK OK ... / GUARD OK 64/64 / RANGES n/n original CRC ok / GATE ON / SPLICE（dry_run 下为 DRYRUN）'
Write-Host '卸载：powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall'