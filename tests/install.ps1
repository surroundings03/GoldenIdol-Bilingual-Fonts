param([Parameter(Mandatory)][string]$Package)
$ErrorActionPreference='Stop'
$path = (Resolve-Path -LiteralPath $Package).Path
$dir = Join-Path $env:TEMP ("GoldenIdol 测试 " + [guid]::NewGuid())
$env:APPDATA = Join-Path $dir 'user'
$game = Join-Path $env:APPDATA 'The Rise of the Golden Idol'
$mods = Join-Path $game 'mods'
$dest = Join-Path $mods 'GoldenIdolBilingual'
$backup = Join-Path $game 'GoldenIdolBilingual-backups'
$unpack = Join-Path $dir 'package'
Expand-Archive -LiteralPath $path -DestinationPath $unpack
Set-Location -LiteralPath $unpack
function Invoke-Setup([int]$expected) {
    $output = cmd.exe /d /c 'echo. | install.cmd'
    if ($LASTEXITCODE -ne $expected) { throw "$output" }
    Write-Host $output[0]
}
function Add-Fixture($name,$cfg) {
    $folder = Join-Path $mods $name
    [void][IO.Directory]::CreateDirectory($folder)
    Set-Content -LiteralPath "$folder\mod.cfg" -Value $cfg
}
Invoke-Setup 0
Invoke-Setup 0
if (!(Test-Path "$dest/mod.zip") -or (Test-Path $backup)) {throw 'Repeated install'}
Add-Fixture '1' 'name="unrelated"'
Add-Fixture 'Other' 'name="other"'
Add-Fixture 'IdolType' @('name="IdolType"','script="res://idol_type.gd"')
Add-Fixture 'LocaleRefresh' @('name="LocaleRefresh"','script="res://locale_refresh.gd"')
Set-Content "$game/save.dat" 'save'
Set-Content "$dest/mod.zip" 'previous'
$lock = [IO.File]::OpenRead("$mods/LocaleRefresh/mod.cfg")
try { Invoke-Setup 1 } finally { $lock.Dispose() }
if ((Get-Content "$dest/mod.zip") -ne 'previous' -or !(Test-Path "$mods/IdolType/mod.cfg")) {throw 'Rollback'}
Invoke-Setup 0
if (!(Test-Path "$mods/1/mod.cfg") -or (Test-Path "$mods/IdolType") -or (Test-Path "$mods/LocaleRefresh") -or !(Test-Path "$backup/*/GoldenIdolBilingual/mod.zip")) {throw 'Migration'}
Add-Fixture '1' @('name="mod"','author="waitch"','script="res://addons/mod.gd"')
Set-Content "$mods/1/mod.pck" 'fixture'
Invoke-Setup 0
if ((Test-Path "$mods/1") -or !(Test-Path "$backup/*/1/mod.pck")) {throw 'Legacy'}
Set-Content "$dest/mod.cfg" 'name="other"'
Invoke-Setup 1
if ((Get-Content "$dest/mod.cfg") -ne 'name="other"') {throw 'Unknown target'}
Set-Content 'GoldenIdolBilingual/mod.zip' 'broken'
Invoke-Setup 1
if (!(Test-Path "$mods/Other/mod.cfg") -or (Get-Content "$game/save.dat") -ne 'save') {throw 'Unrelated files'}
Write-Host 'INSTALL PASS'
