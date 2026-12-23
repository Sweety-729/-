param(
    [Parameter(Mandatory=$true)][int]$Port,
    [string]$CommandsFile,
    [string]$OutFile,
    [int]$IdleMs = 2500,
    [int]$TotalTimeoutSec = 600
)

$out = New-Object System.IO.MemoryStream
$b = New-Object byte[] 4096
$c = New-Object System.Net.Sockets.TcpClient
$ar = $c.BeginConnect('127.0.0.1', $Port, $null, $null)
if (-not $ar.AsyncWaitHandle.WaitOne(5000)) { Write-Host 'connect timeout'; exit 1 }
$c.EndConnect($ar)
$s = $c.GetStream()

function Drain([int]$idleMs) {
    $last = Get-Date
    while (((Get-Date) - $last).TotalMilliseconds -lt $idleMs) {
        if ($s.DataAvailable) {
            $n = $s.Read($b, 0, 4096)
            if ($n -gt 0) { $out.Write($b, 0, $n); $script:lastRx = Get-Date }
        } else { Start-Sleep -Milliseconds 80 }
    }
}

function SendBytes($bytes) { $s.Write($bytes, 0, $bytes.Length); $s.Flush() }
function Send([string]$line) { SendBytes([System.Text.Encoding]::ASCII.GetBytes($line + "`r`n")) }

Drain 800
Send ''
Drain 1500

$cmds = @()
if ($CommandsFile) { $cmds = @(Get-Content $CommandsFile | Where-Object { $_ -ne $null }) }
$sw = [System.Diagnostics.Stopwatch]::StartNew()
foreach ($line in $cmds) {
    if ($sw.Elapsed.TotalSeconds -gt $TotalTimeoutSec) { break }
    $plain = $line.TrimEnd()
    if ($plain -eq '') { continue }
    if ($plain.StartsWith('#')) {
        $p = $plain.Substring(1).Trim()
        if ($p -match '^\d+$') { Start-Sleep -Milliseconds ([int]$p * 1000) }
        continue
    }
    $mark = $out.Length
    Drain 300
    if ($out.Length -gt $mark) {
        $preTxt = [System.Text.Encoding]::UTF8.GetString($out.ToArray(), $mark, $out.Length - $mark)
        if ($preTxt -match '\[Y/N\]\s*$') { Send 'y'; Drain $IdleMs; continue }
    }
    # if device is silent, press space then Enter to wake
    if ($out.Length -eq 0) { SendBytes([System.Text.Encoding]::ASCII.GetBytes(' ')); Drain 500 }
    Send $plain
    Drain $IdleMs
    $arr = $out.ToArray()
    $tailStr = [System.Text.Encoding]::UTF8.GetString($arr, [Math]::Max(0,$arr.Length-300), [Math]::Min(300,$arr.Length))
    if ($tailStr -match '\[Y/N\]:\s*$') { Send 'y'; Drain $IdleMs }
    $guard = 0
    while ($guard -lt 120) {
        $arr = $out.ToArray()
        $t2 = [System.Text.Encoding]::UTF8.GetString($arr, [Math]::Max(0,$arr.Length-40), [Math]::Min(40,$arr.Length))
        if ($t2 -match '-+\s*More\s*-+\s*$') {
            SendBytes([System.Text.Encoding]::ASCII.GetBytes(' '))
            Drain 1200
            $guard++
        } else { break }
    }
}
Drain 1200
$c.Close()
$arr = $out.ToArray()
$txt = [System.Text.Encoding]::UTF8.GetString($arr) -replace "`r", ''
$txt = [regex]::Replace($txt, [char]0x1B + '\[[0-9;?]*[A-Za-z]', '')
$txt = [regex]::Replace($txt, '[\x00-\x08\x0B\x0C\x0E-\x1F]', '')
if ($OutFile) { Set-Content -Path $OutFile -Value $txt -Encoding UTF8 }
Write-Host ("chars: " + $txt.Length)
