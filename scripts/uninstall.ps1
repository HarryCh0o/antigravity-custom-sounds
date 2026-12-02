<#
.SYNOPSIS
    Uninstall the Antigravity Custom Notification Sounds plugin on Windows.
#>

$ErrorActionPreference = 'Stop'

$pluginName = 'antigravity-custom-sounds'
$targetDir = Join-Path $HOME ".gemini\config\plugins\$pluginName"

if (Test-Path $targetDir) {
    Remove-Item -Path $targetDir -Recurse -Force
    Write-Host "Uninstalled $pluginName from $targetDir" -ForegroundColor Green
} else {
    Write-Host "Plugin directory not found: $targetDir (already uninstalled)" -ForegroundColor Yellow
}
