[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'SilentlyContinue'

function Allow-Stop {
    Write-Output '{"decision":"allow"}'
    exit 0
}

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Allow-Stop
    }

    $payload = $raw | ConvertFrom-Json
    if ($payload.terminationReason -and $payload.terminationReason -ne 'NO_TOOL_CALL') {
        Allow-Stop
    }
    if ($payload.continuationActive -eq $true) {
        Allow-Stop
    }
    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
        Allow-Stop
    }

    $agentsDir = Split-Path -Parent $PSScriptRoot
    $flagPath = Join-Path (Join-Path $agentsDir '.state') 'needs-verify.flag'

    if (Test-Path $flagPath) {
        $out = [ordered]@{
            decision = 'continue'
            reason   = 'Dart 파일이 수정되었으나 아직 flutter analyze / flutter test 검증이 실행되지 않았습니다. 마무리 전에 검증을 실행해 주세요.'
        }
        Write-Output ($out | ConvertTo-Json -Compress)
        exit 0
    }

    Allow-Stop
} catch {
    Allow-Stop
}
