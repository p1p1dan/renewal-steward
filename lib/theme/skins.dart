import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

enum AppSkin { editorial, console, swiss, glass, sticker }

extension AppSkinX on AppSkin {
  String get label => switch (this) {
    AppSkin.editorial => '静奢编辑',
    AppSkin.console => '暗夜指挥',
    AppSkin.swiss => '瑞士极简',
    AppSkin.glass => '柔光浮岛',
    AppSkin.sticker => '奶油贴纸',
  };

  String get description => switch (this) {
    AppSkin.editorial => '纸感留白，安静可信',
    AppSkin.console => '固定深色，专注监控',
    AppSkin.swiss => '强网格，理性直接',
    AppSkin.glass => '柔色景深，轻盈亲和',
    AppSkin.sticker => '奶油描边，软萌贴纸',
  };

  bool get fixedDark => this == AppSkin.console;
}

AppSkin appSkinFromName(String? raw) {
  for (final skin in AppSkin.values) {
    if (skin.name == raw) return skin;
  }
  return AppSkin.editorial;
}

@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({
    required this.skin,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.borderWidth,
    required this.cardElevation,
    required this.shadowColor,
    required this.sidebarAccent,
    required this.onSidebarAccent,
    required this.compact,
    required this.sticker,
  });

  final AppSkin skin;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double borderWidth;
  final double cardElevation;
  final Color shadowColor;
  final Color sidebarAccent;
  final Color onSidebarAccent;
  final bool compact;
  final bool sticker;

  static const fallback = AppStyle(
    skin: AppSkin.editorial,
    radiusSm: 10,
    radiusMd: 16,
    radiusLg: 24,
    radiusXl: 32,
    borderWidth: 1,
    cardElevation: 0,
    shadowColor: Color(0x00000000),
    sidebarAccent: Color(0xFFF2FBF7),
    onSidebarAccent: Color(0xFF123B36),
    compact: false,
    sticker: false,
  );

  static AppStyle of(BuildContext context) {
    return Theme.of(context).extension<AppStyle>() ?? fallback;
  }

  @override
  AppStyle copyWith({
    AppSkin? skin,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? borderWidth,
    double? cardElevation,
    Color? shadowColor,
    Color? sidebarAccent,
    Color? onSidebarAccent,
    bool? compact,
    bool? sticker,
  }) {
    return AppStyle(
      skin: skin ?? this.skin,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusXl: radiusXl ?? this.radiusXl,
      borderWidth: borderWidth ?? this.borderWidth,
      cardElevation: cardElevation ?? this.cardElevation,
      shadowColor: shadowColor ?? this.shadowColor,
      sidebarAccent: sidebarAccent ?? this.sidebarAccent,
      onSidebarAccent: onSidebarAccent ?? this.onSidebarAccent,
      compact: compact ?? this.compact,
      sticker: sticker ?? this.sticker,
    );
  }

  @override
  AppStyle lerp(ThemeExtension<AppStyle>? other, double t) {
    if (other is! AppStyle) return this;
    return AppStyle(
      skin: t < .5 ? skin : other.skin,
      radiusSm: _lerpDouble(radiusSm, other.radiusSm, t),
      radiusMd: _lerpDouble(radiusMd, other.radiusMd, t),
      radiusLg: _lerpDouble(radiusLg, other.radiusLg, t),
      radiusXl: _lerpDouble(radiusXl, other.radiusXl, t),
      borderWidth: _lerpDouble(borderWidth, other.borderWidth, t),
      cardElevation: _lerpDouble(cardElevation, other.cardElevation, t),
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      sidebarAccent: Color.lerp(sidebarAccent, other.sidebarAccent, t)!,
      onSidebarAccent: Color.lerp(onSidebarAccent, other.onSidebarAccent, t)!,
      compact: t < .5 ? compact : other.compact,
      sticker: t < .5 ? sticker : other.sticker,
    );
  }
}

double _lerpDouble(double a, double b, double t) => a + (b - a) * t;

class AppSkinSpec {
  const AppSkinSpec({
    required this.lightColors,
    required this.darkColors,
    required this.lightStyle,
    required this.darkStyle,
    required this.fontFamily,
    required this.displayFontFamily,
    required this.fontFamilyFallback,
    required this.displayFontFamilyFallback,
  });

  final AppColors lightColors;
  final AppColors darkColors;
  final AppStyle lightStyle;
  final AppStyle darkStyle;
  final String fontFamily;
  final String displayFontFamily;
  final List<String> fontFamilyFallback;
  final List<String> displayFontFamilyFallback;

  AppColors colors(Brightness brightness) =>
      brightness == Brightness.dark ? darkColors : lightColors;

  AppStyle style(Brightness brightness) =>
      brightness == Brightness.dark ? darkStyle : lightStyle;
}

const _cjkFallback = <String>[
  'Noto Sans SC',
  'PingFang SC',
  'Hiragino Sans GB',
  'Microsoft YaHei',
  'Noto Sans CJK SC',
  'Source Han Sans SC',
  'WenQuanYi Micro Hei',
];
const _sansFallback = <String>[
  ..._cjkFallback,
  'Roboto',
  'sans-serif',
];
const _serifFallback = <String>[
  'Songti SC',
  'STSong',
  'SimSun',
  'Noto Serif CJK SC',
  'serif',
];
const _groteskFallback = <String>[
  // CJK before the Latin substitutes. Arial and Liberation Sans have no
  // Simplified Chinese, and a later Latin face can claim 本/水 with a blank box.
  ..._cjkFallback,
  'Helvetica Neue',
  'Liberation Sans',
  'Roboto',
  'sans-serif',
];

const _consoleColors = AppColors(
  ink: Color(0xFF45E6C3),
  signal: Color(0xFF45E6C3),
  paper: Color(0xFF0D111A),
  body: Color(0xFFE7F2F1),
  muted: Color(0xFF8B9AA3),
  divider: Color(0xFF27323D),
  due: Color(0xFFFFB84D),
  overdue: Color(0xFFFF7272),
  surfaceRaised: Color(0xFF141B25),
  onInk: Color(0xFF071210),
  deep: Color(0xFF10161F),
  onDeep: Color(0xFFE7F2F1),
  tint: Color(0xFF12332F),
);
const _swissLight = AppColors(
  ink: Color(0xFF2450D6),
  signal: Color(0xFFFFE45C),
  paper: Color(0xFFF3F3F0),
  body: Color(0xFF111111),
  muted: Color(0xFF666666),
  divider: Color(0xFF171717),
  due: Color(0xFF8A5200),
  overdue: Color(0xFFD92D20),
  surfaceRaised: Color(0xFFFFFFFF),
  onInk: Color(0xFFFFFFFF),
  deep: Color(0xFF050505),
  onDeep: Color(0xFFFFFFFF),
  tint: Color(0xFFE8ECFF),
);
const _swissDark = AppColors(
  ink: Color(0xFF8FA7FF),
  signal: Color(0xFFFFE45C),
  paper: Color(0xFF101010),
  body: Color(0xFFF5F5F2),
  muted: Color(0xFFABABAB),
  divider: Color(0xFFE5E5DE),
  due: Color(0xFFFFC56E),
  overdue: Color(0xFFFF8A80),
  surfaceRaised: Color(0xFF181818),
  onInk: Color(0xFF101010),
  deep: Color(0xFF050505),
  onDeep: Color(0xFFFFFFFF),
  tint: Color(0xFF1F2A57),
);
const _glassLight = AppColors(
  ink: Color(0xFF6D5CE7),
  signal: Color(0xFF8D8CF4),
  paper: Color(0xFFF3F2FC),
  body: Color(0xFF292644),
  muted: Color(0xFF716D88),
  divider: Color(0xFFDCD8F0),
  due: Color(0xFF9A520E),
  overdue: Color(0xFFC43D64),
  surfaceRaised: Color(0xFFFFFFFF),
  onInk: Color(0xFFFFFFFF),
  deep: Color(0xFFEDEAFF),
  onDeep: Color(0xFF3B3560),
  tint: Color(0xFFEAE6FF),
);
const _glassDark = AppColors(
  ink: Color(0xFFB5A9FF),
  signal: Color(0xFF9B92F4),
  paper: Color(0xFF171525),
  body: Color(0xFFF0EDFF),
  muted: Color(0xFFB0A9C5),
  divider: Color(0xFF403958),
  due: Color(0xFFF2BC75),
  overdue: Color(0xFFFF91AB),
  surfaceRaised: Color(0xFF242038),
  onInk: Color(0xFF211939),
  deep: Color(0xFF211D36),
  onDeep: Color(0xFFF0EDFF),
  tint: Color(0xFF31294F),
);
const _stickerLight = AppColors(
  ink: Color(0xFF4F8B32),
  signal: Color(0xFFF5A9A2),
  paper: Color(0xFFFFFAEF),
  body: Color(0xFF382F2A),
  muted: Color(0xFF7B6C62),
  divider: Color(0xFF4B3E35),
  due: Color(0xFF8B5700),
  overdue: Color(0xFFD65545),
  surfaceRaised: Color(0xFFFFFEFE),
  onInk: Color(0xFFFFFFFF),
  deep: Color(0xFFFFFAEF),
  onDeep: Color(0xFF382F2A),
  tint: Color(0xFFE3F3D4),
);
const _stickerDark = AppColors(
  ink: Color(0xFFB9E491),
  signal: Color(0xFFF5A9A2),
  paper: Color(0xFF28231F),
  body: Color(0xFFFFF4E4),
  muted: Color(0xFFC8B9AA),
  divider: Color(0xFFF0D8C2),
  due: Color(0xFFF1BF5E),
  overdue: Color(0xFFFF9587),
  surfaceRaised: Color(0xFF382F29),
  onInk: Color(0xFF243315),
  deep: Color(0xFF28231F),
  onDeep: Color(0xFFFFF4E4),
  tint: Color(0xFF3D4D30),
);

AppSkinSpec appSkinSpec(AppSkin skin) {
  final style = switch (skin) {
    AppSkin.editorial => (
      light: AppStyle.fallback,
      dark: AppStyle.fallback.copyWith(
        shadowColor: const Color(0x33000000),
        sidebarAccent: const Color(0xFF5EEAD4),
        onSidebarAccent: const Color(0xFF0B1C19),
      ),
    ),
    AppSkin.console => (
      light: const AppStyle(
        skin: AppSkin.console,
        radiusSm: 6,
        radiusMd: 10,
        radiusLg: 14,
        radiusXl: 18,
        borderWidth: 1,
        cardElevation: 0,
        shadowColor: Color(0x66000000),
        sidebarAccent: Color(0xFF45E6C3),
        onSidebarAccent: Color(0xFF071210),
        compact: true,
        sticker: false,
      ),
      dark: const AppStyle(
        skin: AppSkin.console,
        radiusSm: 6,
        radiusMd: 10,
        radiusLg: 14,
        radiusXl: 18,
        borderWidth: 1,
        cardElevation: 0,
        shadowColor: Color(0x66000000),
        sidebarAccent: Color(0xFF45E6C3),
        onSidebarAccent: Color(0xFF071210),
        compact: true,
        sticker: false,
      ),
    ),
    AppSkin.swiss => (
      light: const AppStyle(
        skin: AppSkin.swiss,
        radiusSm: 0,
        radiusMd: 0,
        radiusLg: 0,
        radiusXl: 0,
        borderWidth: 2,
        cardElevation: 0,
        shadowColor: Color(0x00000000),
        sidebarAccent: Color(0xFF2450D6),
        onSidebarAccent: Color(0xFFFFFFFF),
        compact: false,
        sticker: false,
      ),
      dark: const AppStyle(
        skin: AppSkin.swiss,
        radiusSm: 0,
        radiusMd: 0,
        radiusLg: 0,
        radiusXl: 0,
        borderWidth: 2,
        cardElevation: 0,
        shadowColor: Color(0x00000000),
        sidebarAccent: Color(0xFF8FA7FF),
        onSidebarAccent: Color(0xFF101010),
        compact: false,
        sticker: false,
      ),
    ),
    AppSkin.glass => (
      light: const AppStyle(
        skin: AppSkin.glass,
        radiusSm: 14,
        radiusMd: 22,
        radiusLg: 30,
        radiusXl: 40,
        borderWidth: 1,
        cardElevation: 1.5,
        shadowColor: Color(0x146D5CE7),
        sidebarAccent: Color(0xFF6D5CE7),
        onSidebarAccent: Color(0xFFFFFFFF),
        compact: false,
        sticker: false,
      ),
      dark: const AppStyle(
        skin: AppSkin.glass,
        radiusSm: 14,
        radiusMd: 22,
        radiusLg: 30,
        radiusXl: 40,
        borderWidth: 1,
        cardElevation: 1.5,
        shadowColor: Color(0x66000000),
        sidebarAccent: Color(0xFFB5A9FF),
        onSidebarAccent: Color(0xFF211939),
        compact: false,
        sticker: false,
      ),
    ),
    AppSkin.sticker => (
      light: const AppStyle(
        skin: AppSkin.sticker,
        radiusSm: 16,
        radiusMd: 22,
        radiusLg: 30,
        radiusXl: 38,
        borderWidth: 2,
        cardElevation: 2.5,
        shadowColor: Color(0x244B3E35),
        sidebarAccent: Color(0xFFF5A9A2),
        onSidebarAccent: Color(0xFF382F2A),
        compact: false,
        sticker: true,
      ),
      dark: const AppStyle(
        skin: AppSkin.sticker,
        radiusSm: 16,
        radiusMd: 22,
        radiusLg: 30,
        radiusXl: 38,
        borderWidth: 2,
        cardElevation: 2.5,
        shadowColor: Color(0x66000000),
        sidebarAccent: Color(0xFFF5A9A2),
        onSidebarAccent: Color(0xFF382F2A),
        compact: false,
        sticker: true,
      ),
    ),
  };
  final colors = switch (skin) {
    AppSkin.editorial => (light: AppColors.light, dark: AppColors.dark),
    AppSkin.console => (light: _consoleColors, dark: _consoleColors),
    AppSkin.swiss => (light: _swissLight, dark: _swissDark),
    AppSkin.glass => (light: _glassLight, dark: _glassDark),
    AppSkin.sticker => (light: _stickerLight, dark: _stickerDark),
  };
  // Avenir Next Rounded and Arial Rounded MT Bold are commercial and are not
  // bundled. Nunito (OFL) is the rounded stand-in. Editorial display is the
  // bundled Noto Serif SC face. Console uses Inter. Swiss Latin stays on
  // Arial; missing glyphs, including CJK, use the bundled Noto Sans SC.
  final font = switch (skin) {
    AppSkin.editorial => (
      body: 'Noto Sans SC',
      display: 'Noto Serif SC',
      bodyFallback: _sansFallback,
      displayFallback: _serifFallback,
    ),
    AppSkin.console => (
      body: 'Inter',
      display: 'Inter',
      bodyFallback: _sansFallback,
      displayFallback: _sansFallback,
    ),
    AppSkin.swiss => (
      body: 'Arial',
      display: 'Arial',
      bodyFallback: _groteskFallback,
      displayFallback: _groteskFallback,
    ),
    AppSkin.glass || AppSkin.sticker => (
      body: 'Nunito',
      display: 'Nunito',
      bodyFallback: _sansFallback,
      displayFallback: _sansFallback,
    ),
  };
  return AppSkinSpec(
    lightColors: colors.light,
    darkColors: colors.dark,
    lightStyle: style.light,
    darkStyle: style.dark,
    fontFamily: font.body,
    displayFontFamily: font.display,
    fontFamilyFallback: font.bodyFallback,
    displayFontFamilyFallback: font.displayFallback,
  );
}
