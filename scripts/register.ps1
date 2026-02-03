$ErrorActionPreference = "Stop"

$projectRoot = Resolve-Path "$PSScriptRoot\.."
$distPath = Join-Path $projectRoot "dist\index.js"
$nodePath = "node"

if (-not (Test-Path $distPath)) {
    Write-Error "dist/index.js not found. Please run 'npm run build' first."
}

$mcpDir = "$env:USERPROFILE\.opencode\mcp-servers"
if (-not (Test-Path $mcpDir)) {
    New-Item -ItemType Directory -Force -Path $mcpDir | Out-Null
}

$config = @{
    mcpServers = @{
        clickup = @{
            command = $nodePath
            args = @($distPath)
            env = @{}
        }
    }
}

$json = $config | ConvertTo-Json -Depth 5
$destPath = Join-Path $mcpDir "clickup.json"

$json | Set-Content -Path $destPath

Write-Host "Registered ClickUp MCP server at $destPath"
Write-Host "Configuration:"
Write-Host $json
