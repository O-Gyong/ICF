[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'SilentlyContinue'

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Write-Output '{}'
        exit 0
    }

    $payload = $raw | ConvertFrom-Json
    $toolName = if ($payload.toolCall -and $payload.toolCall.name) { [string]$payload.toolCall.name } else { '' }
    $agentsDir = Split-Path -Parent $PSScriptRoot
    $stateDir = Join-Path $agentsDir '.state'
    $flagPath = Join-Path $stateDir 'needs-verify.flag'

    if ($toolName -eq 'write_file' -or $toolName -eq 'edit_file') {
        $targetPath = ''
        if ($payload.toolCall.args.Path) {
            $targetPath = [string]$payload.toolCall.args.Path
        } elseif ($payload.toolCall.args.path) {
            $targetPath = [string]$payload.toolCall.args.path
        }

        if ($targetPath -and $targetPath.ToLowerInvariant().EndsWith('.dart')) {
            if (-not (Test-Path $stateDir)) {
                New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
            }
            Set-Content -Path $flagPath -Value $targetPath -Encoding UTF8

            if ((Get-Command dart -ErrorAction SilentlyContinue) -and (Test-Path $targetPath)) {
                & dart format $targetPath 2>&1 | Out-Null
            }
        }
    } elseif ($toolName -eq 'run_command') {
        $cmd = ''
        if ($payload.toolCall.args.CommandLine) {
            $cmd = [string]$payload.toolCall.args.CommandLine
        } elseif ($payload.toolCall.args.commandLine) {
            $cmd = [string]$payload.toolCall.args.commandLine
        }

        $hasError = -not [string]::IsNullOrWhiteSpace([string]$payload.error)
        if (-not $hasError -and $cmd -match '(?i)flutter\s+(analyze|test)\b') {
            if (Test-Path $flagPath) {
                Remove-Item -Force $flagPath -ErrorAction SilentlyContinue
            }
        }
    }
} catch {
    # Never fail the tool loop on post-edit hook error
}

Write-Output '{}'
