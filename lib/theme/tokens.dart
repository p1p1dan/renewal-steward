import 'package:material_ui/material_ui.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.signal,
    required this.paper,
    required this.body,
    required this.muted,
    required this.divider,
    required this.due,
    required this.overdue,
    required this.surfaceRaised,
    required this.onInk,
    required this.deep,
    required this.onDeep,
    required this.tint,
  });

  final Color ink;
  final Color signal;
  final Color paper;
  final Color body;
  final Color muted;
  final Color divider;
  final Color due;
  final Color overdue;
  final Color surfaceRaised;
  final Color onInk;
  final Color deep;
  final Color onDeep;
  final Color tint;

  static const light = AppColors(
    ink: Color(0xFF0F766E),
    signal: Color(0xFF14B8A6),
    paper: Color(0xFFF4F6F5),
    body: Color(0xFF172321),
    muted: Color(0xFF66736F),
    divider: Color(0xFFDEE6E2),
    due: Color(0xFFB45309),
    overdue: Color(0xFFB42318),
    surfaceRaised: Color(0xFFFFFFFF),
    onInk: Color(0xFFFFFFFF),
    deep: Color(0xFF123B36),
    onDeep: Color(0xFFF2FBF7),
    tint: Color(0xFFE4F2ED),
  );

  static const dark = AppColors(
    ink: Color(0xFF5EEAD4),
    signal: Color(0xFF2DD4BF),
    paper: Color(0xFF0E1513),
    body: Color(0xFFE7EFEB),
    muted: Color(0xFF9DAAA5),
    divider: Color(0xFF293632),
    due: Color(0xFFF0B35E),
    overdue: Color(0xFFF28B82),
    surfaceRaised: Color(0xFF151E1B),
    onInk: Color(0xFF0B1C19),
    deep: Color(0xFF19332E),
    onDeep: Color(0xFFE8FAF4),
    tint: Color(0xFF1C332E),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({
    Color? ink,
    Color? signal,
    Color? paper,
    Color? body,
    Color? muted,
    Color? divider,
    Color? due,
    Color? overdue,
    Color? surfaceRaised,
    Color? onInk,
    Color? deep,
    Color? onDeep,
    Color? tint,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      signal: signal ?? this.signal,
      paper: paper ?? this.paper,
      body: body ?? this.body,
      muted: muted ?? this.muted,
      divider: divider ?? this.divider,
      due: due ?? this.due,
      overdue: overdue ?? this.overdue,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      onInk: onInk ?? this.onInk,
      deep: deep ?? this.deep,
      onDeep: onDeep ?? this.onDeep,
      tint: tint ?? this.tint,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      body: Color.lerp(body, other.body, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      due: Color.lerp(due, other.due, t)!,
      overdue: Color.lerp(overdue, other.overdue, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
      deep: Color.lerp(deep, other.deep, t)!,
      onDeep: Color.lerp(onDeep, other.onDeep, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
    );
  }
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Editorial radii from the design prototype. Prefer [AppStyle] so other skins apply.
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

const double kContentMaxWidth = 1280;
const double kFormMaxWidth = 760;
const Duration kUiMotion = Duration(milliseconds: 180);
const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];
