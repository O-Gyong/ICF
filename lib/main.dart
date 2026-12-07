import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:icf_app/core/layout/nav_tab.dart';
import 'package:icf_app/core/layout/responsive_shell.dart';
import 'package:icf_app/core/theme/app_colors.dart';
import 'package:icf_app/core/theme/app_theme.dart';
import 'package:icf_app/core/theme/theme_controller.dart';
import 'package:icf_app/core/widgets/icf_badge.dart';
import 'package:icf_app/core/widgets/icf_card.dart';
import 'package:icf_app/firebase_options.dart';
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

  runApp(
    IcfApp(
      themeController: themeController,
      dataStore: dataStore,
    ),
  );
}

class IcfApp extends StatefulWidget {
  const IcfApp({
    super.key,
    this.themeController,
    this.dataStore,
    this.today,
  });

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
    if (_currentTab == tab) return;
    setState(() {
      _currentTab = tab;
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
            child: _TabPlaceholderView(
              tab: _currentTab,
              dataStore: _dataStore,
              onSelectTab: _selectTab,
            ),
          ),
        );
      },
    );
  }
}

class _TabPlaceholderView extends StatelessWidget {
  const _TabPlaceholderView({
    required this.tab,
    required this.dataStore,
    required this.onSelectTab,
  });

  final IcfTab tab;
  final IcfDataStore dataStore;
  final ValueChanged<IcfTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final c = context.icfColors;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IcfCard(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.heroGradientStart, c.heroGradientEnd],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    IcfBadge(
                      label: tab == IcfTab.dashboard
                          ? 'ICF DATA SYNC'
                          : tab.navLabel,
                      variant: IcfBadgeVariant.accent,
                      icon: tab.activeIcon,
                    ),
                    IcfBadge(
                      label: dataStore.isRemoteConnected
                          ? 'Firestore 실시간 연결됨'
                          : '로컬 캐시 모드',
                      variant: dataStore.isRemoteConnected
                          ? IcfBadgeVariant.success
                          : IcfBadgeVariant.neutral,
                      icon: dataStore.isRemoteConnected
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tab.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  tab.subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: c.textSecondary),
                ),
                if (tab == IcfTab.dashboard) ...[
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton(
                        onPressed: () => onSelectTab(IcfTab.tactics),
                        child: const Text('전술 확인하기'),
                      ),
                      OutlinedButton(
                        onPressed: () => onSelectTab(IcfTab.schedule),
                        child: const Text('일정 등록하기'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          IcfCard(
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                IcfBadge(
                  label: '일정 ${dataStore.schedule.length}건',
                  variant: IcfBadgeVariant.accent,
                ),
                IcfBadge(
                  label: '전술 ${dataStore.tactics.length}건',
                  variant: IcfBadgeVariant.cyan,
                ),
                IcfBadge(
                  label: '스킬 ${dataStore.skills.length}건',
                  variant: IcfBadgeVariant.success,
                ),
                IcfBadge(
                  label: '규칙 ${dataStore.rules.length}건',
                  variant: IcfBadgeVariant.neutral,
                ),
                IcfBadge(
                  label: '로스터 ${dataStore.roster.length}명',
                  variant: IcfBadgeVariant.cyan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
