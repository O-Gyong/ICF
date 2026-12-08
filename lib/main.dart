import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:icf_app/core/layout/nav_tab.dart';
import 'package:icf_app/core/layout/responsive_shell.dart';
import 'package:icf_app/core/theme/app_colors.dart';
import 'package:icf_app/core/theme/app_theme.dart';
import 'package:icf_app/core/theme/theme_controller.dart';
import 'package:icf_app/core/widgets/icf_badge.dart';
import 'package:icf_app/core/widgets/icf_card.dart';
import 'package:icf_app/data/data.dart';
import 'package:icf_app/domain/domain.dart';
import 'package:icf_app/features/dashboard/dashboard.dart';
import 'package:icf_app/features/roster/roster.dart';
import 'package:icf_app/features/rules/rules.dart';
import 'package:icf_app/features/schedule/schedule.dart';
import 'package:icf_app/features/skills/skills.dart';
import 'package:icf_app/firebase_options.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeController = ThemeController();
  await themeController.load();

  IcfRemoteDataSource? remoteDataSource;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    remoteDataSource = FirestoreRemoteDataSource();
  } catch (e) {
    debugPrint('Firebase 초기화 실패 — 로컬 캐시 모드로 동작합니다: $e');
  }

  final repository = IcfRepositoryImpl(remoteDataSource: remoteDataSource);
  await repository.loadCache();
  unawaited(repository.initialize());

  final mediaStorageRepository = FirebaseMediaStorageRepository();

  runApp(
    IcfApp(
      themeController: themeController,
      repository: repository,
      mediaStorageRepository: mediaStorageRepository,
    ),
  );
}

class IcfApp extends StatefulWidget {
  const IcfApp({
    super.key,
    this.themeController,
    this.repository,
    this.mediaStorageRepository,
    this.today,
  });

  final ThemeController? themeController;
  final IcfRepository? repository;
  final MediaStorageRepository? mediaStorageRepository;
  final DateTime? today;

  @override
  State<IcfApp> createState() => _IcfAppState();
}

class _IcfAppState extends State<IcfApp> {
  late final ThemeController _themeController;
  late final bool _ownsThemeController;
  late final IcfRepository _repository;
  late final bool _ownsRepository;
  late final MediaStorageRepository _mediaStorageRepository;

  IcfTab _currentTab = IcfTab.dashboard;
  String? _selectedTacticId;

  @override
  void initState() {
    super.initState();
    _ownsThemeController = widget.themeController == null;
    _themeController = widget.themeController ?? ThemeController();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? IcfRepositoryImpl();
    _mediaStorageRepository =
        widget.mediaStorageRepository ?? FirebaseMediaStorageRepository();
  }

  @override
  void dispose() {
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    if (_ownsRepository) {
      unawaited(_repository.dispose());
    }
    super.dispose();
  }

  void _selectTab(IcfTab tab) {
    if (_currentTab == tab && tab != IcfTab.tactics) return;
    setState(() {
      if (tab != IcfTab.tactics) {
        _selectedTacticId = null;
      }
      _currentTab = tab;
    });
  }

  void _openTactic(String tacticId) {
    setState(() {
      _selectedTacticId = tacticId;
      _currentTab = IcfTab.tactics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IcfRepository>.value(value: _repository),
        RepositoryProvider<MediaStorageRepository>.value(
          value: _mediaStorageRepository,
        ),
      ],
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: 'ICF 대회준비',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeController.themeMode,
            home: ResponsiveShell(
              currentTab: _currentTab,
              onTabSelected: _selectTab,
              isDark: _themeController.isDark,
              onToggleTheme: _themeController.toggle,
              today: widget.today,
              child: _buildActiveTab(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveTab() {
    if (_currentTab == IcfTab.dashboard) {
      return DashboardPage(
        onSelectTab: _selectTab,
        onOpenTactic: _openTactic,
        now: widget.today,
      );
    }

    if (_currentTab == IcfTab.schedule) {
      return SchedulePage(now: widget.today);
    }

    if (_currentTab == IcfTab.skills) {
      return const SkillsPage();
    }

    if (_currentTab == IcfTab.rules) {
      return const RulesPage();
    }

    if (_currentTab == IcfTab.roster) {
      return const RosterPage();
    }

    TacticItem? selectedTactic;
    if (_currentTab == IcfTab.tactics && _selectedTacticId != null) {
      for (final t in _repository.currentSnapshot.tactics) {
        if (t.id == _selectedTacticId) {
          selectedTactic = t;
          break;
        }
      }
    }

    return _TabPlaceholderView(
      tab: _currentTab,
      selectedTactic: selectedTactic,
    );
  }
}

class _TabPlaceholderView extends StatelessWidget {
  const _TabPlaceholderView({required this.tab, this.selectedTactic});

  final IcfTab tab;
  final TacticItem? selectedTactic;

  @override
  Widget build(BuildContext context) {
    final c = context.icfColors;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (selectedTactic != null) ...[
            IcfCard(
              leftAccentColor: c.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IcfBadge(
                    label: '선택된 전술',
                    variant: IcfBadgeVariant.accent,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    selectedTactic!.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (selectedTactic!.desc.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      selectedTactic!.desc,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          IcfCard(
            child: IcfEmptyState(
              icon: tab.icon,
              message: '${tab.navLabel} 탭은 다음 마일스톤 이슈에서 구현됩니다.',
            ),
          ),
        ],
      ),
    );
  }
}
