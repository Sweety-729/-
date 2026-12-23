param(
    [Parameter(Mandatory=$true)][int]$Port
)

$c = New-Object System.Net.Sockets.TcpClient
$ar = $c.BeginConnect('127.0.0.1', $Port, $null, $null)
if (-not $ar.AsyncWaitHandle.WaitOne(5000)) { Write-Host 'connect timeout'; exit 1 }
$c.EndConnect($ar)
$s = $c.GetStream()
$b = New-Object byte[] 8192

function DrainMs([int]$ms) {
    $acc = ''
    $last = Get-Date
    while (((Get-Date) - $last).TotalMilliseconds -lt $ms) {
        if ($s.DataAvailable) {
            $n = $s.Read($b, 0, 8192)
            if ($n -gt 0) { $acc += [System.Text.Encoding]::UTF8.GetString($b, 0, $n); $last = Get-Date }
        } else { Start-Sleep -Milliseconds 80 }
    }
    return $acc
}
function Send([string]$line) {
    $bytes = [System.Text.Encoding]::ASCII.GetBytes($line + "`r`n")
    $s.Write($bytes, 0, $bytes.Length); $s.Flush()
}

DrainMs 500
Send ''
DrainMs 1500
Send 'save'
DrainMs 2500
# now at [Y/N] or already at filename
Send 'y'
DrainMs 2500
# now at filename prompt -> send bare Enter to accept default
$nl = [System.Text.Encoding]::ASCII.GetBytes("`r`n")
$s.Write($nl, 0, 2); $s.Flush()
DrainMs 4000
$c.Close()
Write-Host ("SAVE RESULT on port {0}" -f $Port)