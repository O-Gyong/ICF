import 'package:icf_app/core/layout/nav_tab.dart';
import 'package:icf_app/core/layout/responsive_shell.dart';
import 'package:icf_app/core/theme/app_colors.dart';
import 'package:icf_app/core/theme/app_theme.dart';
import 'package:icf_app/core/theme/theme_controller.dart';
import 'package:icf_app/core/widgets/icf_badge.dart';
import 'package:icf_app/core/widgets/icf_card.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = ThemeController();
  await themeController.load();
  runApp(IcfApp(themeController: themeController));
}

class IcfApp extends StatefulWidget {
  const IcfApp({
    super.key,
    this.themeController,
    this.today,
  });

  final ThemeController? themeController;
  final DateTime? today;

  @override
  State<IcfApp> createState() => _IcfAppState();
}

class _IcfAppState extends State<IcfApp> {
  late final ThemeController _themeController;
  late final bool _ownsController;
  IcfTab _currentTab = IcfTab.dashboard;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.themeController == null;
    _themeController = widget.themeController ?? ThemeController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _themeController.dispose();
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
            child: _TabPlaceholderView(
              tab: _currentTab,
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
    required this.onSelectTab,
  });

  final IcfTab tab;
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
                IcfBadge(
                  label: tab == IcfTab.dashboard ? 'ICF DESIGN SYSTEM' : tab.navLabel,
                  variant: IcfBadgeVariant.accent,
                  icon: tab.activeIcon,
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
            child: IcfEmptyState(
              icon: tab.icon,
              message: '${tab.navLabel} 기능은 Firebase 연동(#5) 후 순차적으로 연결됩니다.',
            ),
          ),
        ],
      ),
    );
  }
}
