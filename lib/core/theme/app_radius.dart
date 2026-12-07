import 'package:material_ui/material_ui.dart';

/// ColorCode Design System — Corner Radius Tokens (Single Source of Truth)
abstract final class AppRadius {
  static const double handle = 2;
  static const double progress = 4;
  static const double chip = 8;
  static const double control = 12;
  static const double card = 16;
  static const double modal = 20;
  static const double sheet = 24;

  static final BorderRadius handleBorderRadius = BorderRadius.circular(handle);
  static final BorderRadius progressBorderRadius = BorderRadius.circular(progress);
  static final BorderRadius chipBorderRadius = BorderRadius.circular(chip);
  static final BorderRadius controlBorderRadius = BorderRadius.circular(control);
  static final BorderRadius cardBorderRadius = BorderRadius.circular(card);
  static final BorderRadius modalBorderRadius = BorderRadius.circular(modal);
  static const BorderRadius sheetTopBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius modalTopBorderRadius = BorderRadius.vertical(
    top: Radius.circular(modal),
  );
}
