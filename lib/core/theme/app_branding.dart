/// ColorCode Official Brand Identity & Logo Asset Registry.
/// All assets are bundled locally for 100% offline availability.
abstract final class AppBranding {
  // ---- Official Bundled PNG Assets (Rendered from Vector Masters) ----
  static const String primaryLogoPng = 'assets/branding/png/colorcode_primary.png';
  static const String reverseLogoPng = 'assets/branding/png/colorcode_reverse.png';
  static const String symbolLightPng = 'assets/branding/png/colorcode_symbol_light.png';
  static const String symbolDarkPng = 'assets/branding/png/colorcode_symbol_dark.png';
  static const String monochromeTealPng = 'assets/branding/png/colorcode_monochrome_teal.png';
  static const String monochromeWhitePng = 'assets/branding/png/colorcode_monochrome_white.png';

  // ---- Vector Master SVG References ----
  static const String primaryLogoSvg = 'assets/branding/logos/colorcode_primary.svg';
  static const String reverseLogoSvg = 'assets/branding/logos/colorcode_reverse.svg';
  static const String symbolLightSvg = 'assets/branding/logos/colorcode_symbol_light.svg';
  static const String symbolDarkSvg = 'assets/branding/logos/colorcode_symbol_dark.svg';
  static const String monochromeTealSvg = 'assets/branding/logos/colorcode_monochrome_teal.svg';
  static const String monochromeWhiteSvg = 'assets/branding/logos/colorcode_monochrome_white.svg';

  // ---- Application Icon ----
  static const String appIconPng = 'assets/branding/icons/colorcode_app_icon.png';

  // ---- Preserved Original Source Assets (Reference Only) ----
  static const String originalPrimaryPng = 'assets/branding/original/ColorCode-Primary-Logo.png';
  static const String originalSymbolPng = 'assets/branding/original/ColorCode-Symbol-Only.png';
  static const String originalReversePng =
      'assets/branding/original/ColorCode-Reverse-Dark-Logo.png';
  static const String originalMonochromePng =
      'assets/branding/original/ColorCode-Monochrome-Black-Logo.png';
  static const String originalAppIconPng = 'assets/branding/original/ColorCode-App-Icon.png';

  // ---- Aspect Ratios (Original Proportions Preserved) ----
  /// Full stacked logo aspect ratio (1200 x 800 = 1.5).
  static const double fullLogoAspectRatio = 1.5;

  /// Symbol-only and app-icon square aspect ratio (1024 x 1024 = 1.0).
  static const double symbolAspectRatio = 1.0;

  // ---- Recommended Sizing Guidelines (logical px / dp) ----
  static const double minFullLogoHeight = 48;
  static const double minSymbolSize = 24;
  static const double headerSymbolSize = 36;
  static const double authHeroLogoHeight = 112;
  static const double registerLogoHeight = 84;
  static const double resetSymbolSize = 56;
  static const double loadingSymbolSize = 48;

  // ---- Clear-Space Guidelines ----
  /// Minimum clear space around any logo = 20% of symbol height (minimum 8dp).
  static const double minClearSpace = 8;
  static double clearSpaceForHeight(double height) =>
      (height * 0.2).clamp(minClearSpace, 32);
}
