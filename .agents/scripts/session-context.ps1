[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'SilentlyContinue'

try {
    $null = [Console]::In.ReadToEnd()
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $repoRoot = Split-Path -Parent $repoRoot

    $branch = (git -C $repoRoot rev-parse --abbrev-ref HEAD 2>$null)
    if (-not $branch) { $branch = 'unknown' }

    $hasFlutter = [bool](Get-Command flutter -ErrorAction SilentlyContinue)
    $hasGh = [bool](Get-Command gh -ErrorAction SilentlyContinue)

    $flutterStatus = if ($hasFlutter) { 'installed' } else { 'not installed' }
    $ghStatus = if ($hasGh) { 'installed' } else { 'not installed' }

    $msg = "[ICF Harness] Worktree: c:\AI Project\ICF-flutter (branch: $branch) | Legacy reference (read-only): c:\AI Project\ICF (main) | Flutter SDK: $flutterStatus | gh CLI: $ghStatus"

    $out = @{
        injectSteps = @(
            @{
                systemMessage = @{
                    systemMessage = $msg
                }
            }
        )
    }

    Write-Output ($out | ConvertTo-Json -Depth 5 -Compress)
} catch {
    Write-Output '{}'
}
