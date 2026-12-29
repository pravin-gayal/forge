/// Layout tokens. Use these instead of numeric literals in widgets.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

abstract final class AppSizes {
  /// Minimum touch target (Material / WCAG).
  static const double minTapTarget = 48;
  static const double iconSm = 16;
  static const double iconMd = 24;
  static const double iconLg = 32;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
}

/// Width breakpoints, compared against `MediaQuery.sizeOf(context).width`
/// or `LayoutBuilder` constraints.
abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;
}
