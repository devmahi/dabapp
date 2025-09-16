# Read the JSON file
$entities = Get-Content -Raw -Path ".\entities.json" | ConvertFrom-Json
$logFile = ".\add-entities-errors.log"
if (Test-Path $logFile) { Remove-Item $logFile }

foreach ($entity in $entities) {
    $name = $entity.'name'
    $realName = $entity.'real-name'
    $addCmd = "dab add $name --source `"$realName`" --permissions `"anonymous:read`""
    $updateCmd = "dab update $name --source `"$realName`" --permissions `"anonymous:read`""
    Write-Host "Running: $addCmd"
    try {
        Invoke-Expression $addCmd 2>&1 | Tee-Object -Variable output
        if ($output -match "already exists") {
            Write-Host "Entity $name already exists. Trying update..."
            Invoke-Expression $updateCmd 2>&1 | Tee-Object -Variable updateOutput
            if ($LASTEXITCODE -ne 0) {
                $updateOutput | Out-File -Append $logFile
                Write-Host "Update failed for $name. Logged error."
            }
        } elseif ($LASTEXITCODE -ne 0) {
            $output | Out-File -Append $logFile
            Write-Host "Add failed for $name. Logged error."
        }
    } catch {
        $_ | Out-File -Append $logFile
        Write-Host "Exception for $name. Logged error."
    }
}
Write-Host "Done. Check $logFile for any errors."