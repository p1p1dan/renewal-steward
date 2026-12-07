import 'package:material_ui/material_ui.dart';

import 'skins.dart';
import 'tokens.dart';

export 'skins.dart';
export 'tokens.dart';

TextTheme _textTheme(
  TextTheme base,
  Color typeColor,
  AppSkin skin,
  AppSkinSpec spec,
) {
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

  final text = base.copyWith(
    headlineLarge: sized(base.headlineLarge, 32, FontWeight.w700, letter: -0.7, height: 1.25),
    headlineMedium: sized(base.headlineMedium, 28, FontWeight.w700, letter: -0.5, height: 1.3),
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
  TextStyle? display(TextStyle? style) {
    final weight = switch (skin) {
      AppSkin.sticker => FontWeight.w900,
      AppSkin.swiss => FontWeight.w800,
      AppSkin.editorial => FontWeight.w600,
      _ => style?.fontWeight,
    };
    return style?.copyWith(
      fontFamily: spec.displayFontFamily,
      fontFamilyFallback: spec.displayFontFamilyFallback,
      fontWeight: weight,
    );
  }

  return text.copyWith(
    headlineLarge: display(text.headlineLarge),
    headlineMedium: display(text.headlineMedium),
    headlineSmall: display(text.headlineSmall),
    titleLarge: display(text.titleLarge),
    titleMedium: display(text.titleMedium),
  );
}

ThemeData buildTheme(
  Brightness brightness, {
  AppSkin skin = AppSkin.editorial,
}) {
  final effectiveBrightness = skin.fixedDark ? Brightness.dark : brightness;
  final spec = appSkinSpec(skin);
  final colors = spec.colors(effectiveBrightness);
  final style = spec.style(effectiveBrightness);
  final scheme = ColorScheme(
    brightness: effectiveBrightness,
    primary: colors.ink,
    onPrimary: colors.onInk,
    secondary: colors.signal,
    onSecondary: skin == AppSkin.swiss || skin == AppSkin.sticker
        ? colors.body
        : colors.onInk,
    error: colors.overdue,
    onError: colors.onInk,
    surface: colors.paper,
    onSurface: colors.body,
    onSurfaceVariant: colors.muted,
    outline: colors.divider,
    outlineVariant: colors.divider,
    surfaceContainerHighest: colors.surfaceRaised,
    primaryContainer: colors.tint,
    onPrimaryContainer: colors.body,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: effectiveBrightness,
    visualDensity: style.compact ? VisualDensity.compact : VisualDensity.standard,
    // Console, glass, and sticker paint a pattern behind transparent page scaffolds.
    scaffoldBackgroundColor: skin == AppSkin.console || skin == AppSkin.glass || skin == AppSkin.sticker
        ? const Color(0x00000000)
        : colors.paper,
    fontFamily: spec.fontFamily,
    fontFamilyFallback: spec.fontFamilyFallback,
    shadowColor: style.shadowColor,
    extensions: <ThemeExtension<dynamic>>[colors, style],
  );
  final text = _textTheme(base.textTheme, colors.body, skin, spec);
  final radius = BorderRadius.circular(style.radiusMd);
  final border = BorderSide(color: colors.divider, width: style.borderWidth);

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      toolbarHeight: style.compact ? 60 : 68,
      scrolledUnderElevation: 0,
      elevation: 0,
      backgroundColor: colors.paper,
      foregroundColor: colors.body,
      surfaceTintColor: colors.paper,
      titleTextStyle: text.titleLarge,
      actionsPadding: const EdgeInsets.only(right: 12),
    ),
    cardTheme: CardThemeData(
      elevation: style.cardElevation,
      shadowColor: style.shadowColor,
      color: colors.surfaceRaised,
      surfaceTintColor: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radiusLg),
        side: border,
      ),
      margin: EdgeInsets.zero,
    ),
    listTileTheme: ListTileThemeData(
      dense: style.compact,
      iconColor: colors.muted,
      textColor: colors.body,
      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: style.compact ? 2 : 4),
      minVerticalPadding: style.compact ? 8 : 12,
      shape: RoundedRectangleBorder(borderRadius: radius),
      titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      subtitleTextStyle: text.bodySmall?.copyWith(color: colors.muted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: style.compact ? 64 : 72,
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
          fontFamily: spec.fontFamily,
          fontFamilyFallback: spec.fontFamilyFallback,
          // Editorial keeps the quieter w600 label. Swiss and sticker are heavier.
          fontWeight: selected
              ? switch (skin) {
                  AppSkin.swiss || AppSkin.sticker => FontWeight.w700,
                  _ => FontWeight.w600,
                }
              : FontWeight.w500,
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
      space: style.borderWidth,
      thickness: style.borderWidth,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceRaised,
      hintStyle: text.bodyMedium?.copyWith(color: colors.muted),
      labelStyle: text.bodyMedium?.copyWith(color: colors.muted),
      floatingLabelStyle: text.labelLarge?.copyWith(color: colors.ink),
      prefixIconColor: colors.muted,
      suffixIconColor: colors.muted,
      border: OutlineInputBorder(borderRadius: radius, borderSide: border),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: border),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.ink, width: style.borderWidth + .6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.overdue, width: style.borderWidth),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.overdue, width: style.borderWidth + .6),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: style.compact ? 12 : 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(44, style.compact ? 44 : 48),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: style.compact ? 10 : 13),
        elevation: style.cardElevation,
        shadowColor: style.shadowColor,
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
        minimumSize: Size(44, style.compact ? 44 : 48),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: style.compact ? 10 : 13),
        foregroundColor: colors.ink,
        backgroundColor: colors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: border,
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: colors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.radiusSm),
        ),
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.ink,
      foregroundColor: colors.onInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radiusLg),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radiusSm),
      ),
      side: border,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(style.radiusXl)),
        side: border,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceRaised,
      surfaceTintColor: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radiusLg),
        side: border,
      ),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.deep,
      contentTextStyle: text.bodyMedium?.copyWith(color: colors.onDeep),
      shape: RoundedRectangleBorder(borderRadius: radius, side: border),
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
