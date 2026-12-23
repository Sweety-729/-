param(
    [Parameter(Mandatory=$true)][string]$Ports,
    [string]$CommandsFile,
    [string]$OutFile,
    [int]$IdleMs = 2500,
    [int]$TotalTimeoutSec = 600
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

function Send-Line($stream, $line) {
    $bytes = [System.Text.Encoding]::ASCII.GetBytes($line + "`r`n")
    $stream.Write($bytes, 0, $bytes.Length); $stream.Flush()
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
    Send-Line $s 'screen-length 0 temporary'
    Read-UntilIdle $s $log 1500
    Send-Line $s ''
    $script:gotData = $false
    Read-UntilIdle $s $log 2000
    if (-not $script:gotData) { Send-Line $s ''; Read-UntilIdle $s $log 2000 }

    foreach ($line in $cmds) {
        if ($sw.Elapsed.TotalSeconds -gt $TotalTimeoutSec) { break }
        $plain = $line.TrimEnd()
        if ($plain -eq '') { continue }
        if ($plain.StartsWith('#')) {
            $p = $plain.Substring(1).Trim()
            if ($p -match '^\d+$') { Start-Sleep -Milliseconds ([int]$p * 1000) }
            continue
        }
        # drain any pending before sending (e.g. leftover prompts)
        $pre = New-Object System.Text.StringBuilder
        Read-UntilIdle $s $pre 300
        if ($pre.Length -gt 0) {
            $preTxt = $pre.ToString()
            $log.Append($preTxt) | Out-Null
            if ($preTxt -match '\[Y/N\]\s*$' -or $preTxt -match "\[Y/N\]:\s*$") {
                Send-Line $s 'y'
                Read-UntilIdle $s $log $IdleMs
                continue
            }
        }
        Send-Line $s $plain
        $script:gotData = $false
        Read-UntilIdle $s $log $IdleMs
        $tail = $log.ToString()
        $recent = $tail.Substring([Math]::Max(0, $tail.Length - 300))
        if ($recent -match 'Continue\?\[Y/N\]:\s*$' -or $recent -match '\[Y/N\]:\s*$' -or $recent -match "pressing 'Enter'\. \[Y/N\]:\s*$") {
            Send-Line $s 'y'
            Read-UntilIdle $s $log $IdleMs
        }
        # handle ---- More ---- paging: send space until prompt returns
        $guard = 0
        while ($guard -lt 60) {
            $t2 = $log.ToString()
            if ($t2 -match '---- More ----\s*$') {
                $sp = [System.Text.Encoding]::ASCII.GetBytes(' ')
                $s.Write($sp, 0, 1); $s.Flush()
                Read-UntilIdle $s $log 1200
                $guard++
            } else { break }
        }
    }
    # final drain with a couple of Enter presses to clear any pending prompt
    for ($i = 0; $i -lt 2; $i++) {
        $pre = New-Object System.Text.StringBuilder
        Read-UntilIdle $s $pre 300
        if ($pre.ToString() -match '\[Y/N\]\s*$') { Send-Line $s 'y'; Read-UntilIdle $s $log $IdleMs }
        else { break }
    }
    Start-Sleep -Milliseconds 800
    $b2 = New-Object byte[] 4096
    while ($s.DataAvailable) { $n = $s.Read($b2, 0, 4096); if ($n -gt 0) { $log.Append([System.Text.Encoding]::ASCII.GetString($b2, 0, $n)) | Out-Null } }
    $c.Close()
    $clean = ($log.ToString() -replace "`r", '')
    $null = $allLog.AppendLine("########## PORT $port ##########")
    $null = $allLog.AppendLine($clean)
    Write-Host ("received {0} chars" -f $clean.Length)
}
if ($OutFile) { Set-Content -Path $OutFile -Value $allLog.ToString() -Encoding UTF8 }
