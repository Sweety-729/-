param([int]$Port,[int]$WaitSec=3)
$c = New-Object System.Net.Sockets.TcpClient("127.0.0.1",$Port)
$s = $c.GetStream()
$b = New-Object byte[] 4096
$nl = [System.Text.Encoding]::ASCII.GetBytes("`r`n")
$s.Write($nl,0,2); $s.Flush()
$acc = ''
$end = (Get-Date).AddSeconds($WaitSec)
while ((Get-Date) -lt $end) {
  if ($s.DataAvailable) { $n = $s.Read($b,0,4096); if ($n -gt 0) { $acc += [System.Text.Encoding]::UTF8.GetString($b,0,$n) } }
  else { Start-Sleep -Milliseconds 100 }
}
$c.Close()
Write-Host ("PORT {0}: [{1}]" -f $Port, ($acc -replace "`r|`n",' | '))
