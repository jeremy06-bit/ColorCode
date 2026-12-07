import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// High-contrast monospace pill for automotive factory color codes (e.g. 040, NH-731P).
class ColorCodeBadge extends StatelessWidget {
  const ColorCodeBadge({
    super.key,
    required this.code,
    this.large = false,
  });

  final String code;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = code.trim().isEmpty ? 'N/A' : code.trim().toUpperCase();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 9,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.petrolDeep,
        borderRadius: AppSpacing.chipBorderRadius,
        border: Border.all(
          color: AppColors.ochreAccent.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.labelBadge.copyWith(
          color: AppColors.ochreAccent,
          fontSize: large ? 19 : 13,
          letterSpacing: large ? 1.0 : 0.6,
        ),
      ),
    );
  }
}

/// Compact industrial tag for formula versions, units, or ratios (e.g. v2, g, 1:0.5).
class TechTag extends StatelessWidget {
  const TechTag({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.petrolTint,
    this.foregroundColor = AppColors.petrolDeep,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppSpacing.chipBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelBadge.copyWith(
              color: foregroundColor,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
