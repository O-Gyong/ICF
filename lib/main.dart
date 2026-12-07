import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:icf_app/core/layout/nav_tab.dart';
import 'package:icf_app/core/layout/responsive_shell.dart';
import 'package:icf_app/core/theme/app_colors.dart';
import 'package:icf_app/core/theme/app_theme.dart';
import 'package:icf_app/core/theme/theme_controller.dart';
import 'package:icf_app/core/widgets/icf_badge.dart';
import 'package:icf_app/core/widgets/icf_card.dart';
import 'package:icf_app/features/dashboard/dashboard.dart';
import 'package:icf_app/firebase_options.dart';
import 'package:icf_app/models/models.dart';
import 'package:icf_app/services/services.dart';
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

  final dataStore = IcfDataStore(remoteDataSource: remoteDataSource);
  await dataStore.loadCache();
  unawaited(dataStore.initialize());

  runApp(IcfApp(themeController: themeController, dataStore: dataStore));
}

class IcfApp extends StatefulWidget {
  const IcfApp({super.key, this.themeController, this.dataStore, this.today});

  final ThemeController? themeController;
  final IcfDataStore? dataStore;
  final DateTime? today;

  @override
  State<IcfApp> createState() => _IcfAppState();
}

class _IcfAppState extends State<IcfApp> {
  late final ThemeController _themeController;
  late final bool _ownsThemeController;
  late final IcfDataStore _dataStore;
  late final bool _ownsDataStore;
  IcfTab _currentTab = IcfTab.dashboard;
  String? _selectedTacticId;

  @override
  void initState() {
    super.initState();
    _ownsThemeController = widget.themeController == null;
    _themeController = widget.themeController ?? ThemeController();
    _ownsDataStore = widget.dataStore == null;
    _dataStore = widget.dataStore ?? IcfDataStore();
  }

  @override
  void dispose() {
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    if (_ownsDataStore) {
      _dataStore.dispose();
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
    return ListenableBuilder(
      listenable: Listenable.merge([_themeController, _dataStore]),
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
    );
  }

  Widget _buildActiveTab() {
    if (_currentTab == IcfTab.dashboard) {
      return DashboardTab(
        dataStore: _dataStore,
        onSelectTab: _selectTab,
        onOpenTactic: _openTactic,
        now: widget.today,
      );
    }

    TacticItem? selectedTactic;
    if (_currentTab == IcfTab.tactics && _selectedTacticId != null) {
      for (final t in _dataStore.tactics) {
        if (t.id == _selectedTacticId) {
          selectedTactic = t;
          break;
        }
      }
    }

    return _TabPlaceholderView(
      tab: _currentTab,
      dataStore: _dataStore,
      selectedTactic: selectedTactic,
    );
  }
}

class _TabPlaceholderView extends StatelessWidget {
  const _TabPlaceholderView({
    required this.tab,
    required this.dataStore,
    this.selectedTactic,
  });

  final IcfTab tab;
  final IcfDataStore dataStore;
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
