$ErrorActionPreference = 'Stop'
$target = 'GoldenIdolBilingual'
$hashes = @{ 'mod.cfg' = '@CFG@'; 'mod.zip' = '@ZIP@' }

function Assert-PlainPath($path) {
    if ((Test-Path -LiteralPath $path) -and ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "检测到链接目录或文件，请手动检查 $path"
    }
}

function Get-PayloadHash($path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($path)
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','') }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Test-Payload($folder) {
    foreach ($file in $hashes.Keys) {
        $path = Join-Path $folder $file
        Assert-PlainPath $path
        if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-PayloadHash $path) -ne $hashes[$file]) { return $false }
    }
    return $true
}

function Test-KnownMod($folder, $name) {
    $cfg = Join-Path $folder 'mod.cfg'
    Assert-PlainPath $cfg
    if (!(Test-Path -LiteralPath $cfg -PathType Leaf)) { return $false }
    $info = @{}
    foreach ($line in (Get-Content -LiteralPath $cfg -Encoding UTF8)) {
        if ($line -match '^\s*(name|script|author)\s*=\s*"([^"]+)"\s*$') { $info[$Matches[1]] = $Matches[2] }
    }
    if ($name -eq '1') {
        return ($info.name -eq 'mod' -and $info.author -in 'waitch','waiitch' -and $info.script -eq 'res://addons/mod.gd' -and [IO.File]::Exists((Join-Path $folder 'mod.pck')))
    }
    $entry = if ($name -eq 'IdolType') { 'idol_type.gd' } else { 'locale_refresh.gd' }
    return ($info.name -eq $name -and $info.script -eq "res://$entry")
}

try {
    if (!$env:APPDATA) { throw '无法定位当前用户的应用数据目录。' }
    if (Get-Process -Name game -ErrorAction SilentlyContinue | Where-Object { !$_.Path -or $_.Path -like '*\The Rise of the Golden Idol\game.exe' }) {
        throw '请先退出游戏再安装。'
    }
    $root = Join-Path $env:APPDATA 'The Rise of the Golden Idol'
    $mods = Join-Path $root 'mods'
    $dest = Join-Path $mods $target
    $source = Join-Path $PSScriptRoot $target
    $backups = Join-Path $root 'GoldenIdolBilingual-backups'
    foreach ($path in $root,$mods,$backups,$source) { Assert-PlainPath $path }
    if (!(Test-Payload $source)) { throw '安装文件缺失或校验失败。请完整解压下载的 ZIP，再运行安装程序。' }
    $old = @()
    foreach ($name in $target,'IdolType','LocaleRefresh','1') {
        $path = Join-Path $mods $name
        if (!(Test-Path -LiteralPath $path)) { continue }
        Assert-PlainPath $path
        if (Test-KnownMod $path $name) { $old += $name }
        elseif ($name -eq $target) { throw "同名目录内容无法识别，已停止安装。请检查 $path" }
    }
    $current = ($old -contains $target) -and (Test-Payload $dest)
    if ($current) { $old = @($old | Where-Object { $_ -ne $target }) }
    [void][IO.Directory]::CreateDirectory($mods)
    $id = (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $backup = Join-Path $backups $id
    $stage = Join-Path $root "GoldenIdolBilingual-stage-$id"
    $moved = @()
    try {
        if (!$current) {
            [void][IO.Directory]::CreateDirectory($stage)
            foreach ($file in $hashes.Keys) { [IO.File]::Copy((Join-Path $source $file),(Join-Path $stage $file)) }
            if (!(Test-Payload $stage)) { throw '复制后校验失败。' }
        }
        if ($old.Count) {
            [void][IO.Directory]::CreateDirectory($backup)
            Write-Host "旧版备份位置 $backup"
        }
        foreach ($name in $old) {
            [IO.Directory]::Move((Join-Path $mods $name),(Join-Path $backup $name))
            $moved += $name
        }
        if (!$current) { [IO.Directory]::Move($stage,$dest) }
    } catch {
        foreach ($name in $moved) {
            try { [IO.Directory]::Move((Join-Path $backup $name),(Join-Path $mods $name)) }
            catch { Write-Warning "无法自动还原 $name，请从 $backup 手动恢复。" }
        }
        throw
    } finally {
        if ([IO.Directory]::Exists($stage)) {
            foreach ($file in $hashes.Keys) { [IO.File]::Delete((Join-Path $stage $file)) }
            [IO.Directory]::Delete($stage)
        }
    }
    Write-Host '字体与中英切换补丁已安装。请先装好简体中文汉化，游戏语言选「繁體中文」，按 Q 切换中英文。' -ForegroundColor Green
} catch {
    Write-Host "安装失败。$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
exit 0
