
import 'package:material_ui/material_ui.dart';

/// Visual tokens for 续费管家. Components should reference these names,
/// not hard-coded hex values.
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
  });

  /// 墨蓝 — primary actions, selected nav, tappable links.
  final Color ink;

  /// 天亮蓝 — focus rings and selected details. Not for small text.
  final Color signal;

  /// 纸白 / dark canvas.
  final Color paper;

  /// 正文墨.
  final Color body;

  /// Secondary text.
  final Color muted;

  /// Dividers.
  final Color divider;

  /// 到期橙 — only for items due within 14 days.
  final Color due;

  /// 逾期红 — overdue items and negative balances.
  final Color overdue;

  /// Raised surface (lists, sheets).
  final Color surfaceRaised;

  /// Text/icons on [ink] fills.
  final Color onInk;

  static const light = AppColors(
    ink: Color(0xFF1B2B86),
    signal: Color(0xFF5B8CFF),
    paper: Color(0xFFF4F6FB),
    body: Color(0xFF1A1D26),
    muted: Color(0xFF5C6378),
    divider: Color(0xFFD5DBE8),
    due: Color(0xFFC45C26),
    overdue: Color(0xFFB42318),
    surfaceRaised: Color(0xFFFFFFFF),
    onInk: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    ink: Color(0xFF8FA4FF),
    signal: Color(0xFF5B8CFF),
    paper: Color(0xFF0E1220),
    body: Color(0xFFE8ECF6),
    muted: Color(0xFF9AA3B8),
    divider: Color(0xFF2A3148),
    due: Color(0xFFE08A4F),
    overdue: Color(0xFFE05A52),
    surfaceRaised: Color(0xFF171C2C),
    onInk: Color(0xFF0E1220),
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
    );
  }
}

/// Tabular lining figures so amounts and day counts do not jump in lists.
const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];
