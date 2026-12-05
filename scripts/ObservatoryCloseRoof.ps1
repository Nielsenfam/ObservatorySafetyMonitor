$EspIp = "192.168.8.153"
$TimeoutSec = 90
$Elapsed = 0

# 1. Trigger roof close
Invoke-RestMethod -Uri "http://$EspIp/close" -Method Get -TimeoutSec 5 | Out-Null

# 2. Wait until the closed reed switch confirms the roof is shut
while ($Elapsed -lt $TimeoutSec) {
    Start-Sleep -Seconds 2
    $Elapsed += 2
    $status = Invoke-RestMethod -Uri "http://$EspIp/status" -Method Get -TimeoutSec 5
    if ($status.roof_closed -eq $true) {
        # 3. Safe to switch monitor to IDLE once confirmed closed
        Invoke-RestMethod -Uri "http://$EspIp/idle" -Method Get -TimeoutSec 5 | Out-Null
        exit 0
    }
}

Write-Error "Timed out waiting for roof_closed confirmation; leaving monitor ACTIVE."
exit 1
