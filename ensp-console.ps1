param(
    [Parameter(Mandatory=$true)][string]$Ports,
    [string]$CommandsFile,
    [string]$OutFile,
    [int]$IdleMs = 2500,
    [int]$TotalTimeoutSec = 180
)

function Read-UntilIdle($stream, $sb, $idleMs) {
    $b = New-Object byte[] 4096
    $last = Get-Date
    while (((Get-Date) - $last).TotalMilliseconds -lt $idleMs) {
        if ($stream.DataAvailable) {
            $n = $stream.Read($b, 0, 4096)
            if ($n -gt 0) {
                $txt = [System.Text.Encoding]::ASCII.GetString($b, 0, $n)
                $sb.Append($txt) | Out-Null
                $script:gotData = $true
                $last = Get-Date
            }
        } else { Start-Sleep -Milliseconds 100 }
    }
}

$allLog = New-Object System.Text.StringBuilder
$cmds = @()
if ($CommandsFile) { $cmds = @(Get-Content $CommandsFile | Where-Object { $_ -ne $null }) }

foreach ($port in ($Ports -split '[,;]' | ForEach-Object { [int]$_ })) {
    Write-Host "=== PORT $port ==="
    $c = New-Object System.Net.Sockets.TcpClient
    $ar = $c.BeginConnect('127.0.0.1', $port, $null, $null)
    if (-not $ar.AsyncWaitHandle.WaitOne(5000)) { $c.Close(); Write-Host "connect timeout"; continue }
    $c.EndConnect($ar)
    $s = $c.GetStream()
    $s.ReadTimeout = 3000
    $sw = [System.Diagnostics.Stopwatch]::StartNew()

    $log = New-Object System.Text.StringBuilder
    # wake up
    $nl = [System.Text.Encoding]::ASCII.GetBytes("`r`n")
    $s.Write($nl, 0, 2); $s.Flush()
    $script:gotData = $false
    Read-UntilIdle $s $log 2000
    if (-not $script:gotData) { $s.Write($nl, 0, 2); $s.Flush(); Read-UntilIdle $s $log 2000 }

    foreach ($line in $cmds) {
        if ($sw.Elapsed.TotalSeconds -gt $TotalTimeoutSec) { break }
        $plain = $line.TrimEnd()
        if ($plain -eq '') { continue }
        $waitMs = $IdleMs
        if ($plain.StartsWith('#')) {
            $p = $plain.Substring(1).Trim()
            if ($p -match '^\d+$') { Start-Sleep -Milliseconds ([int]$p * 1000); continue }
        }
        $bytes = [System.Text.Encoding]::ASCII.GetBytes($plain + "`r`n")
        $s.Write($bytes, 0, $bytes.Length); $s.Flush()
        # yes-prompt handling: read; if ends with [Y/N] answer y
        $script:gotData = $false
        Read-UntilIdle $s $log $waitMs
        $tail = $log.ToString()
        if ($tail -match '\[Y/N\]\s*$' -or $tail -match 'Continue\?\[Y/N\]') {
            $yb = [System.Text.Encoding]::ASCII.GetBytes("y`r`n")
            $s.Write($yb, 0, 3); $s.Flush()
            Read-UntilIdle $s $log $waitMs
        }
    }
    Start-Sleep -Milliseconds 500
    # final drain
    $b2 = New-Object byte[] 4096
    while ($s.DataAvailable) { $n = $s.Read($b2, 0, 4096); if ($n -gt 0) { $log.Append([System.Text.Encoding]::ASCII.GetString($b2, 0, $n)) | Out-Null } }
    $c.Close()
    $text = $log.ToString()
    $clean = ($text -replace "`r", '' )
    # strip the echoed commands lines? keep raw for review
    $null = $allLog.AppendLine("########## PORT $port ##########")
    $null = $allLog.AppendLine($clean)
    Write-Host ("received {0} chars" -f $text.Length)
}
if ($OutFile) { Set-Content -Path $OutFile -Value $allLog.ToString() -Encoding UTF8 }
