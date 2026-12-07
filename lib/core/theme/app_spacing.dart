import 'package:material_ui/material_ui.dart';
import 'app_dimensions.dart';
import 'app_radius.dart';

/// ColorCode Design System — Official Spacing Scale (4, 8, 12, 16, 24, 32, 48)
/// Backward-compatible aliases delegate directly to [AppRadius] and [AppDimensions].
abstract final class AppSpacing {
  // ---- Official Centralized Spacing Scale ----
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // ---- Standard EdgeInsets ----
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: md, vertical: md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets horizontalPage = EdgeInsets.symmetric(horizontal: md);

  // ---- Radius Forwarders (Single Source of Truth: AppRadius) ----
  static const double radiusChip = AppRadius.chip;
  static const double radiusControl = AppRadius.control;
  static const double radiusCard = AppRadius.card;
  static const double radiusModal = AppRadius.modal;
  static const double radiusSheet = AppRadius.sheet;

  static BorderRadius get chipBorderRadius => AppRadius.chipBorderRadius;
  static BorderRadius get controlBorderRadius => AppRadius.controlBorderRadius;
  static BorderRadius get cardBorderRadius => AppRadius.cardBorderRadius;
  static BorderRadius get modalBorderRadius => AppRadius.modalBorderRadius;

  // ---- Dimension Forwarders (Single Source of Truth: AppDimensions) ----
  static const double minTouchTarget = AppDimensions.minTouchTarget;
  static const double standardControlHeight = AppDimensions.standardControlHeight;
  static const double operationalButtonHeight = AppDimensions.operationalButtonHeight;

  static const double iconSm = AppDimensions.iconSm;
  static const double iconButton = AppDimensions.iconButton;
  static const double iconMd = AppDimensions.iconMd;
  static const double iconLg = AppDimensions.iconLg;

  static const double compactMobileBreakpoint = AppDimensions.compactMobileBreakpoint;
  static const double tabletBreakpoint = AppDimensions.tabletBreakpoint;
  static const double desktopBreakpoint = AppDimensions.desktopBreakpoint;
  static const double maxAuthWidth = AppDimensions.maxAuthWidth;
  static const double maxContentWidth = AppDimensions.maxContentWidth;
  static const double maxWideContentWidth = AppDimensions.maxWideContentWidth;
}
