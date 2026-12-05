# --- Configuration ---
$EspIp = "192.168.8.153"
$StatusUrl = "http://$EspIp/status"
$SafetyFile = "C:\ObservatoryScripts\safety_status.txt"
$PollIntervalSeconds = 10

while ($true) {
    $isSafe = $false
    try {
        $response = Invoke-RestMethod -Uri $StatusUrl -Method Get -TimeoutSec 5
        if ($response.emergency -ne $true -and $response.aborted -ne $true) {
            $isSafe = $true
        }
    }
    catch {
        $isSafe = $false
    }

    $stateText = if ($isSafe) { "SAFE" } else { "UNSAFE" }
    Set-Content -Path $SafetyFile -Value $stateText -Encoding ASCII -NoNewline

    Start-Sleep -Seconds $PollIntervalSeconds
}