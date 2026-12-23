param(
    [Parameter(Mandatory=$true)][int]$Port,
    [string]$CommandsFile,
    [string]$OutFile,
    [int]$IdleMs = 2500,
    [int]$TotalTimeoutSec = 600
)

$out = New-Object System.IO.MemoryStream
$b = New-Object byte[] 8192
$c = New-Object System.Net.Sockets.TcpClient
$ar = $c.BeginConnect('127.0.0.1', $Port, $null, $null)
if (-not $ar.AsyncWaitHandle.WaitOne(5000)) { Write-Host 'connect timeout'; exit 1 }
$c.EndConnect($ar)
$s = $c.GetStream()

function DrainMs([int]$ms) {
    $last = Get-Date
    while (((Get-Date) - $last).TotalMilliseconds -lt $ms) {
        if ($s.DataAvailable) {
            $n = $s.Read($b, 0, 8192)
            if ($n -gt 0) { $out.Write($b, 0, $n); $last = Get-Date }
        } else { Start-Sleep -Milliseconds 80 }
    }
}

function SendBytes($bytes) { $s.Write($bytes, 0, $bytes.Length); $s.Flush() }
function SendLine([string]$line) { SendBytes([System.Text.Encoding]::ASCII.GetBytes($line + "`r`n")) }

DrainMs 1000
# wake: space then enter (console server may wait for keypress)
SendBytes([System.Text.Encoding]::ASCII.GetBytes(' '))
DrainMs 400
SendLine ''
DrainMs 2000
$probe = [System.Text.Encoding]::UTF8.GetString($out.ToArray())
if ($probe -notmatch '<|]' -and $probe -match '##|\$|#\s*$') {
    # shell-like prompt: send a newline again and try to detect
    SendLine ''
    DrainMs 1500
}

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
    DrainMs 300
    if ($out.Length -gt $mark) {
        $preTxt = [System.Text.Encoding]::UTF8.GetString($out.ToArray(), $mark, $out.Length - $mark)
        if ($preTxt -match '\[Y/N\]\s*$') { SendLine 'y'; DrainMs $IdleMs; continue }
    }
    SendLine $plain
    DrainMs $IdleMs
    $arr = $out.ToArray()
    $tailStr = [System.Text.Encoding]::UTF8.GetString($arr, [Math]::Max(0,$arr.Length-300), [Math]::Min(300,$arr.Length))
    if ($tailStr -match '\[Y/N\]:\s*$') { SendLine 'y'; DrainMs $IdleMs }
    $guard = 0
    while ($guard -lt 120) {
        $arr = $out.ToArray()
        $t2 = [System.Text.Encoding]::UTF8.GetString($arr, [Math]::Max(0,$arr.Length-40), [Math]::Min(40,$arr.Length))
        if ($t2 -match '-+\s*More\s*-+\s*$') {
            SendBytes([System.Text.Encoding]::ASCII.GetBytes(' '))
            DrainMs 1200
            $guard++
        } else { break }
    }
}
DrainMs 1200
$c.Close()
$arr = $out.ToArray()
$txt = [System.Text.Encoding]::UTF8.GetString($arr) -replace "`r", ''
$txt = [regex]::Replace($txt, [char]0x1B + '\[[0-9;?]*[A-Za-z]', '')
$txt = [regex]::Replace($txt, '[\x00-\x08\x0B\x0C\x0E-\x1F]', '')
if ($OutFile) { Set-Content -Path $OutFile -Value $txt -Encoding UTF8 }
Write-Host ("chars: " + $txt.Length)
