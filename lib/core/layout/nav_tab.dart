import 'package:material_ui/material_ui.dart';

/// ICF 앱의 6개 메인 탭 정의 (원본 `index.html` / `js/ui.js` 1:1 매핑).
enum IcfTab {
  dashboard(
    id: 'dashboard',
    navLabel: '대시보드',
    title: '대시보드',
    subtitle: 'ICF 농구 대회 준비 및 활동 요약',
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
  ),
  schedule(
    id: 'schedule',
    navLabel: '대회 일정',
    title: '대회 일정 관리',
    subtitle: '다가오는 경기 시간, 장소 및 결과 기록',
    icon: Icons.calendar_today_outlined,
    activeIcon: Icons.calendar_today_rounded,
  ),
  tactics(
    id: 'tactics',
    navLabel: '전술',
    title: '전술',
    subtitle: '포지션 배치와 상세 공격/수비 작전 수립',
    icon: Icons.sports_basketball_outlined,
    activeIcon: Icons.sports_basketball_rounded,
  ),
  skills(
    id: 'skills',
    navLabel: '스킬',
    title: '스킬',
    subtitle: '농구 스킬관련 정리',
    icon: Icons.check_circle_outline_rounded,
    activeIcon: Icons.check_circle_rounded,
  ),
  rules(
    id: 'rules',
    navLabel: '경기 규칙',
    title: '경기 규칙',
    subtitle: '기본적인 농구 규정과 대회용 로컬 룰 요약',
    icon: Icons.menu_book_outlined,
    activeIcon: Icons.menu_book_rounded,
  ),
  roster(
    id: 'roster',
    navLabel: '팀 로스터',
    title: '팀 로스터',
    subtitle: '목록 및 주요 포지션 관리',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
  );

  const IcfTab({
    required this.id,
    required this.navLabel,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.activeIcon,
  });

  final String id;
  final String navLabel;
  final String title;
  final String subtitle;
  final IconData icon;
  final IconData activeIcon;
}
