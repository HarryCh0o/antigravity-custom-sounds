<#
.SYNOPSIS
    Test the packaged hooks.json commands (Stop and PreToolUse ask_question) on Windows.
#>

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$hooksPath = Join-Path $repoRoot 'hooks.json'

$cfg = Get-Content $hooksPath -Raw | ConvertFrom-Json
$stopCmd = $cfg.'antigravity-custom-sounds'.Stop[0].command
$askCmd  = $cfg.'antigravity-custom-sounds'.PreToolUse[0].hooks[0].command

Push-Location $repoRoot
try {
    Write-Host "1) Testing Stop hook with NO_TOOL_CALL (plays codex_notification.wav)..." -ForegroundColor Cyan
    $out1 = '{"terminationReason":"NO_TOOL_CALL"}' | cmd /c $stopCmd
    Write-Host "   Output: $out1"
    if ($out1.Trim() -ne '{"decision":"stop"}') { throw "Unexpected Stop output: $out1" }

    Write-Host "2) Testing Stop hook with USER_CANCELED (should stay silent)..." -ForegroundColor Cyan
    $out2 = '{"terminationReason":"USER_CANCELED"}' | cmd /c $stopCmd
    Write-Host "   Output: $out2"
    if ($out2.Trim() -ne '{"decision":"stop"}') { throw "Unexpected USER_CANCELED output: $out2" }

    Write-Host "3) Testing PreToolUse ask_question hook (plays cut2-request.wav)..." -ForegroundColor Cyan
    $out3 = '{"toolCall":{"name":"ask_question"}}' | cmd /c $askCmd
    Write-Host "   Output: $out3"
    if ($out3.Trim() -ne '{"decision":"allow"}') { throw "Unexpected PreToolUse output: $out3" }

    Write-Host ""
    Write-Host "All hook tests passed!" -ForegroundColor Green
} finally {
    Pop-Location
}
