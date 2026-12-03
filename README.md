# 🏀 ICF 대회준비 (Flutter Web & Android)

ICF 농구팀 대회 준비 앱의 **Flutter 멀티플랫폼(Web + Android)** 전환 브랜치(`flutter`)입니다.  
기존 HTML/JS 웹 앱(`main` 브랜치, `c:\AI Project\ICF`)의 모든 기능과 Firebase(`icf-inchangfriend`) 데이터 구조를 100% 호환 유지하면서 웹과 안드로이드 앱을 단일 코드베이스로 제공합니다.

## 워크트리 구조

- `c:\AI Project\ICF` (`main`): 기존 HTML/CSS/JS 웹 앱 (운영 배포 및 읽기 전용 레퍼런스)
- `c:\AI Project\ICF-flutter` (`flutter`): Flutter 프로젝트 루트 및 에이전트 하네스

## 하네스 구성

- `AGENTS.md`: 프로젝트 핵심 규칙, Firebase 호환 계약, 반응형/테마 기준
- `.agents/skills/`: 기능 포팅(`icf-feature-port`), 전술보드(`icf-tactics-board`), QA(`icf-qa-verifier`), 이슈 워크플로우(`icf-issue-workflow`)
- `.agents/hooks.json`: 원본 폴더 보호, 위험 명령 가드, 세션 컨텍스트 주입, 분석/검증 게이트
- `.github/`: 이슈 템플릿 및 Flutter CI 워크플로우

## 주요 실행 명령어 (Flutter SDK 설치 후)

```powershell
# 의존성 설치
flutter pub get

# 정적 분석 & 테스트
flutter analyze
flutter test

# Web 실행 (Chrome)
flutter run -d chrome

# Android 실행 / APK 빌드
flutter run -d android
flutter build apk --release
```
