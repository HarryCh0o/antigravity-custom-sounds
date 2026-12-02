<#
.SYNOPSIS
    Install Antigravity Custom Notification Sounds as a global Antigravity plugin on Windows.

.PARAMETER StopSound
    Optional path to a custom .wav file for conversation completion (Stop hook).

.PARAMETER AskSound
    Optional path to a custom .wav file for user choice prompts (ask_question hook).

.EXAMPLE
    .\scripts\install.ps1

.EXAMPLE
    .\scripts\install.ps1 -StopSound "C:\path\to\done.wav" -AskSound "C:\path\to\ask.wav"
#>

[CmdletBinding()]
param(
    [string]$StopSound,
    [string]$AskSound
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$pluginName = 'antigravity-custom-sounds'
$targetDir = Join-Path $HOME ".gemini\config\plugins\$pluginName"

Write-Host "Installing $pluginName to $targetDir ..." -ForegroundColor Cyan

New-Item -ItemType Directory -Path (Join-Path $targetDir 'sounds') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $targetDir 'assets') -Force | Out-Null

Copy-Item (Join-Path $repoRoot 'plugin.json') (Join-Path $targetDir 'plugin.json') -Force
Copy-Item (Join-Path $repoRoot 'hooks.json') (Join-Path $targetDir 'hooks.json') -Force
Copy-Item (Join-Path $repoRoot 'assets\logo.svg') (Join-Path $targetDir 'assets\logo.svg') -Force

$stopSource = if ($StopSound) { (Resolve-Path $StopSound).Path } else { Join-Path $repoRoot 'sounds\codex_notification.wav' }
$askSource  = if ($AskSound)  { (Resolve-Path $AskSound).Path  } else { Join-Path $repoRoot 'sounds\cut2-request.wav' }

Copy-Item $stopSource (Join-Path $targetDir 'sounds\codex_notification.wav') -Force
Copy-Item $askSource  (Join-Path $targetDir 'sounds\cut2-request.wav') -Force

# Warn if standalone global hooks.json also defines custom-sounds
$globalHooksPath = Join-Path $HOME '.gemini\config\hooks.json'
if (Test-Path $globalHooksPath) {
    $rawGlobal = Get-Content $globalHooksPath -Raw
    if ($rawGlobal -match 'custom-sounds') {
        Write-Warning "Detected an existing 'custom-sounds' entry in $globalHooksPath. Remove or disable it to avoid playing notification sounds twice."
    }
}

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host "  Plugin folder : $targetDir"
Write-Host "  Stop sound    : codex_notification.wav"
Write-Host "  Choice sound  : cut2-request.wav"
Write-Host ""
Write-Host "Tip: Disable Antigravity's built-in notification sound in Settings -> Notifications to avoid overlapping audio." -ForegroundColor Yellow
