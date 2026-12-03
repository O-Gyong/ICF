---
name: icf-tactics-board
description: >-
  Use this skill when designing, implementing, debugging, or verifying the
  interactive basketball tactics board feature (court rendering, token drag,
  route drawing, eraser, rotation, fullscreen, court zones drawer) in Flutter.
---

# ICF Interactive Tactics Board Guide

전술보드(`lib/features/tactics/`)는 ICF 앱에서 가장 복잡한 인터랙티브 화면입니다.  
원본 레퍼런스 `c:\AI Project\ICF\js\board.js`, `c:\AI Project\ICF\js\data.js`, `c:\AI Project\ICF\index.html`, `c:\AI Project\ICF\styles.css`를 반드시 기준으로 삼으세요.

## 1. 좌표계 및 데이터 호환 계약 (절대 유지)

- 모든 토큰(`tokens`)과 경로(`routes`) 좌표는 코트 기준 **`0.0 ~ 100.0` 퍼센트 정규화 좌표**로 저장합니다.
- **코트 뷰 (`courtView`)**:
  - `"half"`: 논리 종횡비 `400 : 500` (가로 0~400, 세로 0~500)
  - `"full"`: 논리 종횡비 `800 : 500` (가로 0~800, 세로 0~500)
- **하프 ↔ 풀 전환 공식** (클램핑 없이 순수 배수 변환하여 왕복 시 위치 손실 방지):
  - `full -> half`: `x = x * 2`
  - `half -> full`: `x = x / 2`
- **세로 보기(Portrait) 회전 변환**:
  - 가로 모드: `x% = (dx / width) * 100`, `y% = (dy / height) * 100`
  - 세로 모드 (반시계 90도 회전 기준 원본 `board.js` 매핑):
    - `x% = 100 - (dy / height) * 100`
    - `y% = (dx / width) * 100`
  - 회전 시 토큰 숫자/아이콘이 거꾸로 보이지 않도록 토큰 자체 역회전 처리를 확인합니다.

## 2. 필수 기능 목록

1. **코트 렌더링 (`CustomPainter`)**: 외곽선, 하프라인/센터서클, 페인트존(키), 자유투 반원(실선/점선), 백보드, 오렌지 림(`#FF6B00`), 3점 라인.
2. **토큰 (총 11개)**:
   - 공격 1~5 (`type: "offense"`, 오렌지), 수비 1~5 (`type: "defense"`, 시안/블루), 볼 (`type: "ball"`, 🏀).
   - 위치 범위: 드래그 시 `2% ~ 98%`로 클램핑.
3. **조작 모드 3종**:
   - `move` (토큰 이동): 토큰 히트테스트 후 드래그.
   - `draw` (경로 그리기): 드래그 포인트 간 거리 임계값(`> 2.5%`) 초과 시 포인트 추가, 선 종류(`arrow` / `line`), 5가지 색상(`#08541c`, `#d32f2f`, `#1976d2`, `#f57c00`, `#262F40`).
   - `erase` (경로 지우개): 탭/클릭 지점에서 각 경로 세그먼트까지의 최단 거리를 계산해 일정 반경(예: `14px` 상당) 이내의 경로를 삭제.
4. **보조 기능**:
   - 토큰 위치 초기화, 모든 경로 지우기, 세로 보기 전환, 전체화면 모드, 코트 구역 명칭 안내 서랍(`assets/images/court-zones.png`).
   - 전술 노트(제목/설명), 참고 링크(복수 유튜브 링크), 참고 사진(업로드/라이트박스), 저장된 전술 목록 불러오기/수정/삭제.

## 3. 모바일 & 웹 제스처 충돌 방지

- 모바일에서 코트 위를 드래그할 때 상위 `SingleChildScrollView`가 세로 스크롤을 가로채지 않도록, 보드 영역의 `GestureDetector` / `Listener`가 포인터 이벤트를 선점하거나 드래그 중 스크롤 물리(`NeverScrollableScrollPhysics`)를 제어해야 합니다.
- 웹에서는 마우스 드래그와 hover 커서가 자연스럽게 동작하도록 `MouseRegion`을 적용합니다.

## 4. 필수 테스트

- `half <-> full` 좌표 왕복 변환 단위 테스트
- 세로/가로 좌표 역변환 단위 테스트
- 구버전 경로 포맷(`startX/startY/endX/endY`)과 신규 포맷(`points: [{x, y}]`) 모두 파싱 가능한지 테스트
- 점-선분 최단거리 지우개 히트테스트 단위 테스트
