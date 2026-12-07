import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

export 'buttons/industrial_buttons.dart';

/// Industrial styled text field with consistent borders, prefix/suffix icons, and optional monospace styling.
class IndustrialTextField extends StatelessWidget {
  const IndustrialTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.isMonospace = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
  });

  final TextEditingController? controller;
  final String label;
  final String? hint;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final bool isMonospace;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: obscureText ? 1 : maxLines,
      enabled: enabled,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      style: isMonospace
          ? AppTypography.monoValue.copyWith(fontSize: 15, color: AppColors.inkPrimary)
          : Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: AppDimensions.iconButton),
        suffixIcon: suffixIcon,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

/// Consistent bordered industrial dropdown selector with clear label and disabled state.
class IndustrialDropdown<T> extends StatelessWidget {
  const IndustrialDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.prefixIcon,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final hasValue = value != null && items.any((item) => item.value == value);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        enabled: enabled,
        fillColor: enabled ? AppColors.pureWhite : AppColors.warmSurface,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(
                prefixIcon,
                size: AppDimensions.iconButton,
                color: enabled ? AppColors.petrolPrimary : AppColors.inkMuted,
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: hasValue ? value : null,
          hint: Text(
            hint ?? label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: enabled ? AppColors.petrolPrimary : AppColors.inkMuted,
          ),
          dropdownColor: AppColors.pureWhite,
          borderRadius: AppRadius.controlBorderRadius,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
