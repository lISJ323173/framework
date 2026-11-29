param(
    [ValidateSet('Release', 'Debug')]
    [string]$Configuration = 'Release',
    [string]$JLink = '',
    [int]$SpeedkHz = 1000,
    [switch]$NoErase
)

# Pick the newest J-Link installation by folder name (SEGGER installs side by side:
# JLink, JLink_V794k, ...). Version 7.94+ programs ELF directly; 7.58 does not.
if (-not $JLink) {
    $JLink = Get-ChildItem 'C:\Program Files\SEGGER' -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like 'JLink*' } |
        Sort-Object Name -Descending |
        ForEach-Object { Join-Path $_.FullName 'JLink.exe' } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1
}
if (-not $JLink -or -not (Test-Path $JLink)) { Write-Host "J-Link not found" -ForegroundColor Red; exit 1 }

$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root "build\$Configuration"
$elf = Join-Path $build 'framework.elf'
if (-not (Test-Path $elf)) {
    Write-Host "missing $elf - build first: cmake --build --preset $Configuration" -ForegroundColor Red
    exit 1
}

$script = Join-Path $env:TEMP 'framework_flash.jlink'
$body = @('si SWD', "speed $SpeedkHz", 'device STM32F407ZG', 'connect')
if (-not $NoErase) { $body += 'erase' }
$body += @(('loadfile ' + ($elf -replace '\\', '/')), 'r', 'go', 'exit')
$body -join "`n" | Set-Content -LiteralPath $script -Encoding ascii

Write-Host "J-Link: $JLink"
$output = (& $JLink '-device' 'STM32F407ZG' '-if' 'SWD' '-speed' "$SpeedkHz" '-autoconnect' '1' '-CommanderScript' $script 2>&1) -join "`n"
$output -split "`n" | Where-Object { $_ -match 'Erasing done|Downloading|O\.K\.|ERROR|timeout|format' } | ForEach-Object { Write-Host $_.Trim() }
Remove-Item $script -Force -ErrorAction SilentlyContinue

$ok = ($output -match 'O\.K\.') -and ($output -notmatch 'unknown|ERROR|timeout|failed')
if ($ok) {
    Write-Host "flash done: $Configuration" -ForegroundColor Green
    exit 0
}
Write-Host "flash failed" -ForegroundColor Red
exit 1
