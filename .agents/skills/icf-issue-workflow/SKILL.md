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

## 2. 커밋 규칙

- 한국어 또는 간결한 Conventional Commits 형식 사용 + 이슈 번호 참조:
  - 예: `feat(schedule): 대회 일정 필터 및 CRUD 모달 구현 (#6)`
  - 예: `fix(tactics): 모바일 세로 모드 토큰 드래그 좌표 보정 (#9)`
  - 예: `chore(harness): 라이프사이클 훅 스크립트 보완 (#2)`

## 3. PR 생성 및 이슈 종료

1. `icf-qa-verifier` 검증 완료 후 브랜치 푸시:
   ```powershell
   git push -u origin feat/issue-<번호>-<짧은-영문-슬러그>
   ```
2. `flutter` 브랜치를 타겟(`--base flutter`)으로 PR 생성:
   ```powershell
   gh pr create --base flutter --title "<제목>" --body "Closes #<번호>`n`n## 변경 사항`n- ...`n`n## 검증 결과`n- flutter analyze 통과`n- flutter test 통과"
   ```
3. 주의: **절대로 `--base main`으로 PR을 열지 마세요** (최종 전환 완료 전까지 모든 PR은 `flutter` 브랜치로 머지합니다).
