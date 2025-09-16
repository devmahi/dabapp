# Move to the DAB project directory
Set-Location "C:\Users\Administrator\Desktop\DAB Project"

$port = 8090

# Check if port is in use
$tcpConnections = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue

if ($tcpConnections) {
    Write-Host "Port $port is in use. Killing process(es)..."

    foreach ($conn in $tcpConnections) {
    $processId = $conn.OwningProcess
    Write-Host "Killing PID $processId..."
    try {
        Stop-Process -Id $processId -Force -ErrorAction Stop
        Write-Host "Successfully killed PID $processId"
    } catch {
        Write-Warning "Failed to kill PID ${processId}: $_"
    }
}

}
else {
    Write-Host "Port $port is free."
}

# Set ASP.NET binding to all interfaces on port 8090
$env:ASPNETCORE_URLS = "http://0.0.0.0:$port"

# Start DAB in a new background process without opening a new window
Start-Process -NoNewWindow -FilePath "dab.exe" -ArgumentList "start"

Write-Host "dab.exe started on port $port"
