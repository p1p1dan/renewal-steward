import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

TextTheme _textTheme(TextTheme base, Color typeColor) {
  TextStyle? sized(
    TextStyle? style,
    double size,
    FontWeight weight, {
    double? letter,
    double height = 1.4,
  }) {
    return style?.copyWith(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letter,
      color: typeColor,
      height: height,
    );
  }

  return base.copyWith(
    headlineLarge: sized(
      base.headlineLarge,
      32,
      FontWeight.w700,
      letter: -0.7,
      height: 1.25,
    ),
    headlineMedium: sized(
      base.headlineMedium,
      28,
      FontWeight.w700,
      letter: -0.5,
      height: 1.3,
    ),
    headlineSmall: sized(base.headlineSmall, 24, FontWeight.w600, letter: -0.3),
    titleLarge: sized(base.titleLarge, 22, FontWeight.w600, letter: -0.2),
    titleMedium: sized(base.titleMedium, 16, FontWeight.w600),
    titleSmall: sized(base.titleSmall, 14, FontWeight.w600),
    bodyLarge: sized(base.bodyLarge, 16, FontWeight.w400, height: 1.55),
    bodyMedium: sized(base.bodyMedium, 14, FontWeight.w400, height: 1.5),
    bodySmall: sized(base.bodySmall, 13, FontWeight.w400, height: 1.45),
    labelLarge: sized(base.labelLarge, 14, FontWeight.w600),
    labelMedium: sized(base.labelMedium, 13, FontWeight.w500),
    labelSmall: sized(base.labelSmall, 12, FontWeight.w500),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.light
      ? AppColors.light
      : AppColors.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: colors.onInk,
    secondary: colors.signal,
    onSecondary: colors.onInk,
    error: colors.overdue,
    onError: colors.onInk,
    surface: colors.paper,
    onSurface: colors.body,
    onSurfaceVariant: colors.muted,
    outline: colors.divider,
    outlineVariant: colors.divider,
    surfaceContainerHighest: colors.surfaceRaised,
    primaryContainer: colors.tint,
    onPrimaryContainer: brightness == Brightness.light
        ? colors.deep
        : colors.body,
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
  final radius = BorderRadius.circular(AppRadius.md);

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      toolbarHeight: 68,
      scrolledUnderElevation: 0,
      elevation: 0,
      backgroundColor: colors.paper,
      foregroundColor: colors.body,
      surfaceTintColor: colors.paper,
      titleTextStyle: text.titleLarge,
      actionsPadding: const EdgeInsets.only(right: 12),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceRaised,
      surfaceTintColor: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.divider),
      ),
      margin: EdgeInsets.zero,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colors.muted,
      textColor: colors.body,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      minVerticalPadding: 12,
      shape: RoundedRectangleBorder(borderRadius: radius),
      titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      subtitleTextStyle: text.bodySmall?.copyWith(color: colors.muted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: colors.surfaceRaised,
      surfaceTintColor: colors.surfaceRaised,
      indicatorColor: colors.tint,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? colors.ink : colors.muted,
          size: 23,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? colors.ink : colors.muted,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surfaceRaised,
      selectedIconTheme: IconThemeData(color: colors.ink),
      unselectedIconTheme: IconThemeData(color: colors.muted),
      selectedLabelTextStyle: text.labelLarge?.copyWith(color: colors.ink),
      unselectedLabelTextStyle: text.labelLarge?.copyWith(color: colors.muted),
      indicatorColor: colors.tint,
    ),
    dividerTheme: DividerThemeData(
      color: colors.divider,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceRaised,
      hintStyle: text.bodyMedium?.copyWith(color: colors.muted),
      labelStyle: text.bodyMedium?.copyWith(color: colors.muted),
      floatingLabelStyle: text.labelLarge?.copyWith(color: colors.ink),
      prefixIconColor: colors.muted,
      suffixIconColor: colors.muted,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.ink, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.overdue),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.overdue, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        backgroundColor: colors.ink,
        foregroundColor: colors.onInk,
        disabledBackgroundColor: colors.divider,
        disabledForegroundColor: colors.muted,
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        foregroundColor: colors.ink,
        backgroundColor: colors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: BorderSide(color: colors.divider),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: colors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.ink,
      foregroundColor: colors.onInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      side: BorderSide(color: colors.divider),
      backgroundColor: colors.surfaceRaised,
      selectedColor: colors.tint,
      checkmarkColor: colors.ink,
      labelStyle: text.labelMedium,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceRaised,
      modalBackgroundColor: colors.surfaceRaised,
      surfaceTintColor: colors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.deep,
      contentTextStyle: text.bodyMedium?.copyWith(color: colors.onDeep),
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.ink,
      linearTrackColor: colors.tint,
      circularTrackColor: colors.tint,
    ),
    dividerColor: colors.divider,
    focusColor: colors.signal.withValues(alpha: 0.18),
    hoverColor: colors.ink.withValues(alpha: 0.05),
    highlightColor: colors.ink.withValues(alpha: 0.04),
    splashColor: colors.ink.withValues(alpha: 0.08),
  );
}

const double kWideBreakpoint = 1024;
const double kMediumBreakpoint = 600;

bool isWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

Color remainingTimeColor(int? days, AppColors colors) {
  if (days == null) return colors.muted;
  if (days < 0) return colors.overdue;
  if (days <= 14) return colors.due;
  return colors.body;
}
