param(
    [ValidateSet('Release', 'Debug')]
    [string]$Configuration = 'Release',
    [string]$JLink = 'C:\Program Files\SEGGER\JLink\JLink.exe',
    [int]$SpeedkHz = 1000,
    [switch]$NoErase
)

# Flash via Intel HEX: the local J-Link DLL (V7.58) cannot parse ELF files
# ("File is of unknown / supported format"), while .hex works.
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root "build\$Configuration"
$elf = Join-Path $build 'framework.elf'
$hex = Join-Path $build 'framework.hex'

if (-not (Test-Path $elf)) {
    Write-Host "missing $elf - build first: cmake --build --preset $Configuration" -ForegroundColor Red
    exit 1
}

$objcopy = (Get-Command arm-none-eabi-objcopy -ErrorAction SilentlyContinue).Source
if (-not $objcopy) { $objcopy = 'D:\14.3 rel1\bin\arm-none-eabi-objcopy.exe' }
& $objcopy -O ihex $elf $hex
Write-Host "hex: $hex ($((Get-Item $hex).Length) bytes)"

$script = Join-Path $env:TEMP 'framework_flash.jlink'
$body = @('si SWD', "speed $SpeedkHz", 'device STM32F407ZG', 'connect')
if (-not $NoErase) { $body += 'erase' }
$body += @(('loadfile ' + ($hex -replace '\\', '/')), 'r', 'go', 'exit')
$body -join "`n" | Set-Content -LiteralPath $script -Encoding ascii

$output = & $JLink '-device' 'STM32F407ZG' '-if' 'SWD' '-speed' "$SpeedkHz" '-autoconnect' '1' '-CommanderScript' $script 2>&1
$output | Where-Object { $_ -match 'Erasing done|Downloading|O\.K\.|ERROR|timeout' } | ForEach-Object { Write-Host $_ }
Remove-Item $script -Force -ErrorAction SilentlyContinue

if ($output -match 'O\.K\.') {
    Write-Host "flash done: $Configuration" -ForegroundColor Green
    exit 0
}
Write-Host "flash failed" -ForegroundColor Red
exit 1
