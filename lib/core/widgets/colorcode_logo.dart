import 'package:material_ui/material_ui.dart';
import '../theme/app_branding.dart';

/// Official ColorCode logo variations.
enum ColorCodeLogoVariant {
  /// Automatic light/dark selection based on [onDarkBackground] or ambient Theme brightness.
  autoFull,

  /// Automatic symbol-only selection based on [onDarkBackground] or ambient Theme brightness.
  autoSymbol,

  /// Full stacked logo for light backgrounds (Deep Petrol Teal + Ochre Yellow).
  primary,

  /// Full stacked logo for dark backgrounds (White + Ochre Yellow).
  reverse,

  /// Symbol only for light backgrounds (Deep Petrol Teal brackets + Ochre droplet).
  symbolLight,

  /// Symbol only for dark backgrounds (White brackets + Ochre droplet).
  symbolDark,

  /// Full monochrome logo in Deep Petrol Teal (#052E34).
  monochromeTeal,

  /// Full monochrome logo in Pure White (#FFFFFF).
  monochromeWhite,

  /// Square Deep Petrol Teal application icon.
  appIcon,
}

/// Reusable official ColorCode brand logo widget.
/// Preserves original aspect ratio, supports light/dark backgrounds,
/// bundles assets locally for offline use, and exposes accessible semantics.
class ColorCodeLogo extends StatelessWidget {
  const ColorCodeLogo({
    super.key,
    this.variant = ColorCodeLogoVariant.autoFull,
    this.height,
    this.width,
    this.onDarkBackground,
    this.semanticLabel = 'ColorCode logo',
  });

  final ColorCodeLogoVariant variant;
  final double? height;
  final double? width;

  /// Explicitly indicate whether the logo sits on a dark surface (e.g. Deep Petrol Teal).
  /// When null, falls back to `Theme.of(context).brightness == Brightness.dark`.
  final bool? onDarkBackground;
  final String semanticLabel;

  bool _isSymbol(ColorCodeLogoVariant v) => switch (v) {
        ColorCodeLogoVariant.autoSymbol ||
        ColorCodeLogoVariant.symbolLight ||
        ColorCodeLogoVariant.symbolDark ||
        ColorCodeLogoVariant.appIcon =>
          true,
        _ => false,
      };

  String _resolveAsset(BuildContext context) {
    final dark = onDarkBackground ?? (Theme.of(context).brightness == Brightness.dark);
    return switch (variant) {
      ColorCodeLogoVariant.autoFull =>
        dark ? AppBranding.reverseLogoPng : AppBranding.primaryLogoPng,
      ColorCodeLogoVariant.autoSymbol =>
        dark ? AppBranding.symbolDarkPng : AppBranding.symbolLightPng,
      ColorCodeLogoVariant.primary => AppBranding.primaryLogoPng,
      ColorCodeLogoVariant.reverse => AppBranding.reverseLogoPng,
      ColorCodeLogoVariant.symbolLight => AppBranding.symbolLightPng,
      ColorCodeLogoVariant.symbolDark => AppBranding.symbolDarkPng,
      ColorCodeLogoVariant.monochromeTeal => AppBranding.monochromeTealPng,
      ColorCodeLogoVariant.monochromeWhite => AppBranding.monochromeWhitePng,
      ColorCodeLogoVariant.appIcon => AppBranding.appIconPng,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isSymbol = _isSymbol(variant);
    final aspectRatio =
        isSymbol ? AppBranding.symbolAspectRatio : AppBranding.fullLogoAspectRatio;

    final double resolvedHeight = height ??
        (width != null
            ? width! / aspectRatio
            : (isSymbol ? AppBranding.headerSymbolSize : AppBranding.authHeroLogoHeight));
    final double resolvedWidth = width ?? (resolvedHeight * aspectRatio);

    return Semantics(
      label: semanticLabel,
      image: true,
      child: Image.asset(
        _resolveAsset(context),
        width: resolvedWidth,
        height: resolvedHeight,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}
