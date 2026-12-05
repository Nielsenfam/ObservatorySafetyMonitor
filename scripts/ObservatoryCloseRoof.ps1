$EspIp = "192.168.8.153"
$TimeoutSec = 90
$Elapsed = 0

Invoke-RestMethod -Uri "http://$EspIp/close" -Method Get -TimeoutSec 10 | Out-Null

while ($Elapsed -lt $TimeoutSec) {
    Start-Sleep -Seconds 10
    $Elapsed += 2
    try {
        $status = Invoke-RestMethod -Uri "http://$EspIp/status" -Method Get -TimeoutSec 15
        if ($status.roof_closed -eq $true) {
            Invoke-RestMethod -Uri "http://$EspIp/idle" -Method Get -TimeoutSec 10 | Out-Null
            exit 0
        }
    }
    catch {
        Write-Warning "Status poll timed out or failed (elapsed ${Elapsed}s): $($_.Exception.Message)"
    }
}

Write-Error "Timed out waiting for roof_closed confirmation."
exit 1
