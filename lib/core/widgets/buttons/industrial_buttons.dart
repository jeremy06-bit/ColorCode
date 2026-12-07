import 'package:material_ui/material_ui.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// Shared label + optional icon + loading spinner content for ColorCode buttons.
/// Keeps icon sizing (20dp), icon-to-label gap (8dp), and spinner sizing uniform.
class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.spinnerColor,
    this.icon,
    this.busy = false,
  });

  final String label;
  final Color spinnerColor;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    if (busy) {
      return SizedBox(
        height: AppDimensions.iconButton,
        width: AppDimensions.iconButton,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: spinnerColor,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppDimensions.iconButton),
          const SizedBox(width: AppDimensions.iconLabelGap),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Primary CTA: High-contrast Ochre Yellow background with Deep Petrol foreground.
/// Standard height 52dp; operational mode 56dp for shop-floor primary actions.
class OchrePrimaryButton extends StatelessWidget {
  const OchrePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.operational = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool operational;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final height = operational
        ? AppDimensions.operationalButtonHeight
        : AppDimensions.standardControlHeight;
    final enabled = onPressed != null && !busy;

    final button = FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ochreAccent,
        foregroundColor: AppColors.petrolDeep,
        disabledBackgroundColor: AppColors.warmBorder,
        disabledForegroundColor: AppColors.inkMuted,
        minimumSize: Size(fullWidth ? double.infinity : AppDimensions.minTouchTarget, height),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.controlBorderRadius,
          side: enabled
              ? const BorderSide(color: AppColors.ochreHover, width: 1)
              : BorderSide.none,
        ),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: operational ? 15.5 : 15,
            ),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        busy: busy,
        spinnerColor: AppColors.petrolDeep,
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary CTA: Primary Petrol Teal background with Pure White foreground.
class PetrolPrimaryButton extends StatelessWidget {
  const PetrolPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.operational = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool operational;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final height = operational
        ? AppDimensions.operationalButtonHeight
        : AppDimensions.standardControlHeight;
    final enabled = onPressed != null && !busy;

    final button = FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.petrolPrimary,
        foregroundColor: AppColors.pureWhite,
        disabledBackgroundColor: AppColors.warmBorder,
        disabledForegroundColor: AppColors.inkMuted,
        minimumSize: Size(fullWidth ? double.infinity : AppDimensions.minTouchTarget, height),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: operational ? 15.5 : 15,
            ),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        busy: busy,
        spinnerColor: AppColors.pureWhite,
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined CTA: Petrol Teal border and foreground on transparent/white surface.
class IndustrialOutlinedButton extends StatelessWidget {
  const IndustrialOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;

    final button = OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.petrolPrimary,
        disabledForegroundColor: AppColors.inkMuted,
        side: BorderSide(
          color: enabled ? AppColors.petrolPrimary : AppColors.warmBorder,
          width: 1.25,
        ),
        minimumSize: Size(
          fullWidth ? double.infinity : AppDimensions.minTouchTarget,
          AppDimensions.standardControlHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
            ),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        busy: busy,
        spinnerColor: AppColors.petrolPrimary,
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Tertiary CTA: Low-emphasis text button with consistent 48dp minimum touch target and 20dp icon.
class IndustrialTextButton extends StatelessWidget {
  const IndustrialTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foregroundColor,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foregroundColor;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: foregroundColor ?? AppColors.petrolPrimary,
        disabledForegroundColor: AppColors.inkMuted,
        minimumSize: Size(
          fullWidth ? double.infinity : AppDimensions.minTouchTarget,
          AppDimensions.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        spinnerColor: foregroundColor ?? AppColors.petrolPrimary,
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Destructive CTA: Semantic error styling (outlined by default, or solid filled for confirmation).
class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = true,
    this.busy = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool busy;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;

    final content = _ButtonContent(
      label: label,
      icon: icon,
      busy: busy,
      spinnerColor: outlined ? AppColors.error : AppColors.pureWhite,
    );

    final Widget btn = outlined
        ? OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              disabledForegroundColor: AppColors.inkMuted,
              side: BorderSide(
                color: enabled ? AppColors.error : AppColors.warmBorder,
                width: 1.25,
              ),
              minimumSize: Size(
                fullWidth ? double.infinity : AppDimensions.minTouchTarget,
                AppDimensions.standardControlHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                  ),
            ),
            child: content,
          )
        : FilledButton(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.pureWhite,
              disabledBackgroundColor: AppColors.warmBorder,
              disabledForegroundColor: AppColors.inkMuted,
              minimumSize: Size(
                fullWidth ? double.infinity : AppDimensions.minTouchTarget,
                AppDimensions.standardControlHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
            ),
            child: content,
          );

    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}
