
$ErrorActionPreference = "Stop"

$serverPath = Resolve-Path "dist/index.js"
if (-not (Test-Path $serverPath)) {
    Write-Error "Server build not found at $serverPath. Run 'npm run build' first."
}

# Create a dummy input to keep it alive for a moment or fetch tools
# JSON-RPC "initialize" or similar? MCP uses JSON-RPC over stdio.
# We'll write a simple initialize payload.
$initJson = @{
    jsonrpc = "2.0"
    id      = 1
    method  = "initialize"
    params  = @{
        minProtocolVersion = "2024-11-05"
        protocolVersion    = "2024-11-05"
        clientInfo         = @{
            name    = "PowerShellTest"
            version = "1.0"
        }
        capabilities       = @{}
    }
} | ConvertTo-Json -Depth 5 -Compress

Set-Content -Path "get_tools_input.json" -Value $initJson

Write-Host "Starting ClickUp MCP Server for testing..."
$process = Start-Process -FilePath "node" -ArgumentList "$serverPath" -PassThru -NoNewWindow -RedirectStandardInput "get_tools_input.json" -RedirectStandardOutput "server_output.txt"

Write-Host "Sending initialization request..."
# In a real test we'd need to pipe this stream properly. 
# Generic 'node' might exit if stdin closes immediately, but Start-Process might handle RedirectStandardInput file correctly.

Start-Sleep -Seconds 2

if ($process.HasExited) {
    Write-Error "Server process exited prematurely. Exit Code: $($process.ExitCode)"
    Get-Content "server_output.txt"
}
else {
    Write-Host "Server is running (PID: $($process.Id))."
    Stop-Process -Id $process.Id -Force
    Write-Host "Test Passed: Server started successfully."
}

if (Test-Path "server_output.txt") {
    Write-Host "Server Output:"
    Get-Content "server_output.txt" | Select-Object -First 10
}
