---
name: icf-issue-workflow
description: >-
  Use this skill when starting work from a GitHub Issue, creating a feature
  branch, committing changes with issue references, or opening a Pull Request
  targeting the flutter branch in O-Gyong/ICF.
---

# ICF GitHub Issue & PR Workflow

`O-Gyong/ICF` 저장소의 `flutter` 전환 작업을 이슈 단위로 추적하기 위한 표준 워크플로우입니다.

## 1. 작업 착수

1. 열려 있는 이슈 목록 확인:
   ```powershell
   gh issue list --label flutter --state open
   ```
2. 착수할 이슈 상세 확인:
   ```powershell
   gh issue view <번호>
   ```
3. `flutter` 브랜치에서 작업 브랜치 생성:
   ```powershell
   git checkout flutter
   git checkout -b feat/issue-<번호>-<짧은-영문-슬러그>
   ```

## 2. 커밋 규칙 (커밋 전 사용자 승인 필수)

- **자동 커밋 금지**: 구현과 검증이 끝나더라도 에이전트가 임의로 `git commit` / `git push`를 실행하지 않습니다.
- 먼저 변경 사항 요약과 아래 형식의 **추천 커밋 문구**를 제시하고 사용자의 확인(또는 직접 커밋)을 기다립니다.
- 추천 커밋 문구 형식은 `<type>: [<scope>] <요약>` (이슈 작업 시 끝에 `(#번호)`)을 사용합니다:
  - 예: `feat: [schedule] 대회 일정 필터 및 CRUD 모달 구현 (#7)`
  - 예: `fix: [tactics] 모바일 세로 모드 토큰 드래그 좌표 보정 (#10)`
  - 예: `chore: [harness] 자동 커밋 금지 및 커밋 문구 추천 대기 규칙 추가`

## 3. PR 생성 및 이슈 종료

1. `icf-qa-verifier` 검증 완료 후, 추천 커밋 문구 제시 및 사용자 승인(또는 사용자 커밋 완료) 뒤에 브랜치를 푸시합니다:
   ```powershell
   git push -u origin feat/issue-<번호>-<짧은-영문-슬러그>
   ```
2. `flutter` 브랜치를 타겟(`--base flutter`)으로 PR 생성:
   ```powershell
   gh pr create --base flutter --title "<제목>" --body "Closes #<번호>`n`n## 변경 사항`n- ...`n`n## 검증 결과`n- flutter analyze 통과`n- flutter test 통과"
   ```
3. 주의: **절대로 `--base main`으로 PR을 열지 마세요** (최종 전환 완료 전까지 모든 PR은 `flutter` 브랜치로 머지합니다).
