
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

TextTheme _textTheme(TextTheme base, Color typeColor) {
  TextStyle? sized(TextStyle? s, double size, FontWeight weight, {double? letter}) {
    return s?.copyWith(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letter,
      color: typeColor,
      height: 1.35,
    );
  }

  return base.copyWith(
    headlineLarge: sized(base.headlineLarge, 28, FontWeight.w600, letter: -0.3),
    headlineMedium: sized(base.headlineMedium, 24, FontWeight.w600, letter: -0.2),
    headlineSmall: sized(base.headlineSmall, 20, FontWeight.w600),
    titleLarge: sized(base.titleLarge, 20, FontWeight.w600, letter: -0.2),
    titleMedium: sized(base.titleMedium, 16, FontWeight.w600),
    titleSmall: sized(base.titleSmall, 14, FontWeight.w600),
    bodyLarge: sized(base.bodyLarge, 16, FontWeight.w400),
    bodyMedium: sized(base.bodyMedium, 16, FontWeight.w400),
    bodySmall: sized(base.bodySmall, 14, FontWeight.w400),
    labelLarge: sized(base.labelLarge, 14, FontWeight.w500),
    labelMedium: sized(base.labelMedium, 14, FontWeight.w500),
    labelSmall: sized(base.labelSmall, 12, FontWeight.w500),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: colors.onInk,
    secondary: colors.ink,
    onSecondary: colors.onInk,
    error: colors.overdue,
    onError: colors.onInk,
    surface: colors.paper,
    onSurface: colors.body,
    onSurfaceVariant: colors.muted,
    outline: colors.divider,
    outlineVariant: colors.divider,
    surfaceContainerHighest: colors.surfaceRaised,
    primaryContainer: brightness == Brightness.light
        ? const Color(0xFFE6EAF8)
        : const Color(0xFF1C2440),
    onPrimaryContainer: colors.body,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: colors.paper,
    fontFamily: 'Noto Sans SC',
    fontFamilyFallback: const [
      'PingFang SC',
      'Hiragino Sans GB',
      'Microsoft YaHei',
      'Noto Sans CJK SC',
      'Source Han Sans SC',
      'Roboto',
      'sans-serif',
    ],
    extensions: <ThemeExtension<dynamic>>[colors],
  );

  final text = _textTheme(base.textTheme, colors.body);

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: colors.paper,
      foregroundColor: colors.body,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.divider),
      ),
      margin: EdgeInsets.zero,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceRaised,
      indicatorColor: colors.ink.withValues(alpha: 0.12),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? colors.ink : colors.muted, size: 24);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: selected ? colors.ink : colors.muted,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surfaceRaised,
      selectedIconTheme: IconThemeData(color: colors.ink),
      unselectedIconTheme: IconThemeData(color: colors.muted),
      selectedLabelTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colors.muted,
      ),
      indicatorColor: colors.ink.withValues(alpha: 0.12),
    ),
    dividerTheme: DividerThemeData(color: colors.divider, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceRaised,
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: colors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.ink, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.overdue),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.overdue, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        backgroundColor: colors.ink,
        foregroundColor: colors.onInk,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        foregroundColor: colors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: colors.divider),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: colors.ink,
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.ink,
      foregroundColor: colors.onInk,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      side: BorderSide(color: colors.divider),
      selectedColor: colors.ink.withValues(alpha: 0.12),
      labelStyle: TextStyle(fontSize: 14, color: colors.body),
    ),
    dividerColor: colors.divider,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.body,
      contentTextStyle: TextStyle(color: colors.paper, fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    focusColor: colors.signal.withValues(alpha: 0.24),
  );
}

/// Wide-screen breakpoint: fixed sidebar from this width up.
const double kWideBreakpoint = 1024;

/// Mid-width: still use a bottom bar; inventory chips may sit in one row.
const double kMediumBreakpoint = 600;

bool isWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Remaining-time color: overdue / due-within-14 / body text otherwise.
Color remainingTimeColor(int? days, AppColors colors) {
  if (days == null) return colors.muted;
  if (days < 0) return colors.overdue;
  if (days <= 14) return colors.due;
  return colors.body;
}
