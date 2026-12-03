[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'Stop'

function Emit-Result {
    param(
        [string]$Decision,
        [string]$Reason = ''
    )
    $obj = [ordered]@{ decision = $Decision }
    if ($Reason) { $obj.reason = $Reason }
    Write-Output ($obj | ConvertTo-Json -Compress)
    exit 0
}

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Emit-Result -Decision 'allow'
    }

    $payload = $raw | ConvertFrom-Json
    $toolName = ''
    if ($payload.toolCall -and $payload.toolCall.name) {
        $toolName = [string]$payload.toolCall.name
    }

    if ($toolName -eq 'write_file' -or $toolName -eq 'edit_file') {
        $targetPath = ''
        if ($payload.toolCall.args.Path) {
            $targetPath = [string]$payload.toolCall.args.Path
        } elseif ($payload.toolCall.args.path) {
            $targetPath = [string]$payload.toolCall.args.path
        }

        if ($targetPath) {
            $normalized = ($targetPath -replace '\\', '/').ToLowerInvariant()
            if ($normalized -match '^c:/ai project/icf(/|$)') {
                Emit-Result -Decision 'deny' -Reason '원본 웹 워크트리(c:\AI Project\ICF, main 브랜치)는 읽기 전용입니다. 모든 파일 수정은 c:\AI Project\ICF-flutter 워크트리에서 진행하세요.'
            }
        }
    }

    if ($toolName -eq 'run_command') {
        $cmd = ''
        if ($payload.toolCall.args.CommandLine) {
            $cmd = [string]$payload.toolCall.args.CommandLine
        } elseif ($payload.toolCall.args.commandLine) {
            $cmd = [string]$payload.toolCall.args.commandLine
        }

        if ($cmd) {
            if ($cmd -match '(?i)git\s+push\s+.*(--force|-f)\b') {
                Emit-Result -Decision 'force_ask' -Reason '강제 푸시(git push --force)가 감지되었습니다. 계속 진행할지 확인이 필요합니다.'
            }
            if ($cmd -match '(?i)git\s+reset\s+--hard\b') {
                Emit-Result -Decision 'force_ask' -Reason 'git reset --hard 명령이 감지되었습니다. 작업 내용이 삭제될 수 있으므로 확인이 필요합니다.'
            }
            if ($cmd -match '(?i)git\s+push\s+\S+\s+main\b') {
                Emit-Result -Decision 'force_ask' -Reason '운영 웹 브랜치(main)로의 푸시가 감지되었습니다. 확인 후 진행하세요.'
            }
            if ($cmd -match '(?i)firebase\s+deploy\b') {
                Emit-Result -Decision 'force_ask' -Reason 'Firebase 배포 명령(firebase deploy)이 감지되었습니다. 확인 후 진행하세요.'
            }
        }
    }

    Emit-Result -Decision 'allow'
} catch {
    Emit-Result -Decision 'allow'
}
