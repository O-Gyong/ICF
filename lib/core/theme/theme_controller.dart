import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 라이트/다크 모드 상태 관리 및 `SharedPreferences` 영속화 컨트롤러.
/// 기존 웹 앱(`localStorage['icf-theme']`)과 동일한 키와 값(`light`/`dark`)을 사용합니다.
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeMode initialMode = ThemeMode.light})
    : _themeMode = initialMode;

  static const String storageKey = 'icf-theme';

  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  /// 로컬 저장소에서 저장된 테마 설정을 불러옵니다.
  Future<void> load([SharedPreferences? prefs]) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    final saved = store.getString(storageKey);
    final nextMode = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
    if (nextMode != _themeMode) {
      _themeMode = nextMode;
      notifyListeners();
    }
  }

  /// 라이트 ↔ 다크 테마를 전환하고 로컬 저장소에 저장합니다.
  Future<void> toggle([SharedPreferences? prefs]) async {
    await setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark, prefs);
  }

  /// 특정 테마 모드를 설정하고 로컬 저장소에 저장합니다.
  Future<void> setThemeMode(ThemeMode mode, [SharedPreferences? prefs]) async {
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    if (_themeMode != normalized) {
      _themeMode = normalized;
      notifyListeners();
    }
    final store = prefs ?? await SharedPreferences.getInstance();
    await store.setString(
      storageKey,
      normalized == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
