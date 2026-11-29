param(
    [int]$Percent = 50,
    [string]$Port = 'COM7',
    [switch]$Sweep,
    [int]$Step = 10,
    [int]$DelayMs = 600
)

# CRC-8/SMBUS (poly 0x07, init 0x00) over the ASCII payload, e.g. "S50".
function Get-Crc8([string]$text) {
    $crc = 0
    foreach ($b in [Text.Encoding]::ASCII.GetBytes($text)) {
        $crc = ($crc -bxor $b) -band 0xFF
        for ($i = 0; $i -lt 8; $i++) {
            if ($crc -band 0x80) {
                $crc = (($crc -shl 1) -bxor 0x07) -band 0xFF
            } else {
                $crc = ($crc -shl 1) -band 0xFF
            }
        }
    }
    return $crc
}

function Send-Position($serial, [int]$position) {
    if ($position -lt 0 -or $position -gt 100) {
        throw "position must be 0..100"
    }
    $payload = "S$position"
    $frame = '{0}*{1:X2}' -f $payload, (Get-Crc8 $payload)
    $bytes = [Text.Encoding]::ASCII.GetBytes("$frame`r`n")
    $serial.Write($bytes, 0, $bytes.Length)
    Write-Host ("  -> {0}" -f $frame)
}

$serial = New-Object System.IO.Ports.SerialPort($Port, 115200, [System.IO.Ports.Parity]::None, 8, [System.IO.Ports.StopBits]::One)
try {
    $serial.Open()
} catch {
    Write-Host "Cannot open $Port : $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Close any other serial tool first." -ForegroundColor Yellow
    return
}

if ($Sweep) {
    Write-Host "Sweep 0..100 step $Step"
    for ($p = 0; $p -le 100; $p += $Step) {
        Send-Position $serial $p
        Start-Sleep -Milliseconds $DelayMs
    }
    for ($p = 100; $p -ge 0; $p -= $Step) {
        Send-Position $serial $p
        Start-Sleep -Milliseconds $DelayMs
    }
} else {
    Send-Position $serial $Percent
}

$serial.Close()
