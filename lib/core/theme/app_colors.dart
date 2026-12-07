import 'package:material_ui/material_ui.dart';

/// ICF 디자인 시스템 컬러 토큰 (원본 `styles.css` 라이트/다크 변수 1:1 매핑).
@immutable
class IcfColors extends ThemeExtension<IcfColors> {
  const IcfColors({
    required this.bg,
    required this.bgSoft,
    required this.surface,
    required this.surfaceSolid,
    required this.surfaceHover,
    required this.border,
    required this.borderStrong,
    required this.primary,
    required this.primaryHover,
    required this.primaryLight,
    required this.secondary,
    required this.secondaryLight,
    required this.success,
    required this.successLight,
    required this.danger,
    required this.dangerLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.shadowColor,
  });

  final Color bg;
  final Color bgSoft;
  final Color surface;
  final Color surfaceSolid;
  final Color surfaceHover;
  final Color border;
  final Color borderStrong;
  final Color primary;
  final Color primaryHover;
  final Color primaryLight;
  final Color secondary;
  final Color secondaryLight;
  final Color success;
  final Color successLight;
  final Color danger;
  final Color dangerLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color shadowColor;

  /// Premium Light — clean fintech (Toss / Apple) tone.
  static const light = IcfColors(
    bg: Color(0xFFF5F6F8),
    bgSoft: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceSolid: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFF2F4F7),
    border: Color(0xFFECEEF2),
    borderStrong: Color(0xFFDFE3EA),
    primary: Color(0xFFFF6B00),
    primaryHover: Color(0xFFF25C00),
    primaryLight: Color(0x1AFF6B00),
    secondary: Color(0xFF0EA5C4),
    secondaryLight: Color(0x1A0EA5C4),
    success: Color(0xFF12B886),
    successLight: Color(0x1A12B886),
    danger: Color(0xFFF03E5E),
    dangerLight: Color(0x1AF03E5E),
    textPrimary: Color(0xFF16191F),
    textSecondary: Color(0xFF5C636E),
    textMuted: Color(0xFF9AA1AD),
    heroGradientStart: Color(0xFFFFFFFF),
    heroGradientEnd: Color(0xFFFFF7F1),
    shadowColor: Color(0x12101828),
  );

  /// Neon Court Dark — `[data-theme="dark"]` 1:1 mapping.
  static const dark = IcfColors(
    bg: Color(0xFF07090F),
    bgSoft: Color(0xFF0B0E16),
    surface: Color(0xEB141A26),
    surfaceSolid: Color(0xFF141A26),
    surfaceHover: Color(0xFF202A3C),
    border: Color(0x14FFFFFF),
    borderStrong: Color(0x24FFFFFF),
    primary: Color(0xFFFF6B00),
    primaryHover: Color(0xFFFF8A3D),
    primaryLight: Color(0x26FF6B00),
    secondary: Color(0xFF22D3EE),
    secondaryLight: Color(0x2422D3EE),
    success: Color(0xFF34E29B),
    successLight: Color(0x1F34E29B),
    danger: Color(0xFFFF4D6D),
    dangerLight: Color(0x1FFF4D6D),
    textPrimary: Color(0xFFF4F6FB),
    textSecondary: Color(0xFFA4ADBE),
    textMuted: Color(0xFF6B7587),
    heroGradientStart: Color(0xFF1A2233),
    heroGradientEnd: Color(0xFF11151F),
    shadowColor: Color(0x66000000),
  );

  LinearGradient get primaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A3D), Color(0xFFFF6B00)],
  );

  LinearGradient get secondaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [const Color(0xFF22C3DE), secondary],
  );

  @override
  IcfColors copyWith({
    Color? bg,
    Color? bgSoft,
    Color? surface,
    Color? surfaceSolid,
    Color? surfaceHover,
    Color? border,
    Color? borderStrong,
    Color? primary,
    Color? primaryHover,
    Color? primaryLight,
    Color? secondary,
    Color? secondaryLight,
    Color? success,
    Color? successLight,
    Color? danger,
    Color? dangerLight,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? shadowColor,
  }) {
    return IcfColors(
      bg: bg ?? this.bg,
      bgSoft: bgSoft ?? this.bgSoft,
      surface: surface ?? this.surface,
      surfaceSolid: surfaceSolid ?? this.surfaceSolid,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryLight: primaryLight ?? this.primaryLight,
      secondary: secondary ?? this.secondary,
      secondaryLight: secondaryLight ?? this.secondaryLight,
      success: success ?? this.success,
      successLight: successLight ?? this.successLight,
      danger: danger ?? this.danger,
      dangerLight: dangerLight ?? this.dangerLight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  IcfColors lerp(ThemeExtension<IcfColors>? other, double t) {
    if (other is! IcfColors) return this;
    return IcfColors(
      bg: Color.lerp(bg, other.bg, t)!,
      bgSoft: Color.lerp(bgSoft, other.bgSoft, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSolid: Color.lerp(surfaceSolid, other.surfaceSolid, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryLight: Color.lerp(secondaryLight, other.secondaryLight, t)!,
      success: Color.lerp(success, other.success, t)!,
      successLight: Color.lerp(successLight, other.successLight, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerLight: Color.lerp(dangerLight, other.dangerLight, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      heroGradientStart: Color.lerp(
        heroGradientStart,
        other.heroGradientStart,
        t,
      )!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension IcfColorsContext on BuildContext {
  IcfColors get icfColors {
    final ext = Theme.of(this).extension<IcfColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? IcfColors.dark
        : IcfColors.light;
  }
}
