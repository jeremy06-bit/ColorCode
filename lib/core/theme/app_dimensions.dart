/// ColorCode Design System — Component Dimensions, Icon Sizes & Mobile-First Breakpoints
abstract final class AppDimensions {
  // ---- Shop-Floor Ergonomic Touch Targets & Controls ----
  static const double minTouchTarget = 48;
  static const double standardControlHeight = 52;
  static const double operationalButtonHeight = 56;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 68;

  // ---- Iconography & Internal Control Spacing ----
  static const double iconSm = 18;
  static const double iconButton = 20;
  static const double iconMd = 24;
  static const double iconLg = 28;
  static const double iconLabelGap = 8;

  // ---- Icon Badge Containers ----
  static const double iconBoxSm = 40;
  static const double iconBoxMd = 44;

  // ---- Bottom Sheet & Dialog Constraints ----
  static const double sheetDragHandleWidth = 36;
  static const double sheetDragHandleHeight = 4;
  static const double maxBottomSheetHeightFactor = 0.88;
  static const double maxDialogWidth = 460;

  // ---- Mobile-First Breakpoints & Constrained Content Widths ----
  /// 320-359 compact mobile | 360-399 standard mobile | 400-599 large mobile
  /// 600-839 adaptive tablet | 840+ expanded (retains mobile-app proportions)
  static const double compactMobileBreakpoint = 360;
  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 840;
  static const double maxAuthWidth = 430;
  static const double maxContentWidth = 540;
  static const double maxWideContentWidth = 680;
}
