# --- Configuration ---
$EspIp = "192.168.8.153"

Invoke-RestMethod -Uri "http://<ESP_IP>/close" -Method Get -TimeoutSec 5