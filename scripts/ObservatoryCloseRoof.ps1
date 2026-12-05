# --- Configuration ---
$EspIp = "192.168.8.153"

Invoke-RestMethod -Uri "http://$EspIp/close" -Method Get -TimeoutSec 5
