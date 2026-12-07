import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'color_code_badge.dart';
import 'status_chip.dart';

/// Industrial white formula card with 4dp left accent bar, ColorCodeBadge,
/// brand/product line info, version tag, and optional trailing control.
class FormulaCard extends StatelessWidget {
  const FormulaCard({
    super.key,
    required this.colorCode,
    required this.brandAndLine,
    this.variantName = '',
    this.version,
    this.metaText,
    this.isDemo = false,
    this.isCustom = false,
    this.trailing,
    this.onTap,
  });

  final String colorCode;
  final String brandAndLine;
  final String variantName;
  final int? version;
  final String? metaText;
  final bool isDemo;
  final bool isCustom;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = (isDemo || isCustom) ? AppColors.ochreAccent : AppColors.petrolPrimary;

    return Material(
      color: AppColors.pureWhite,
      borderRadius: AppSpacing.cardBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppSpacing.cardBorderRadius,
            border: Border.all(color: AppColors.warmBorder, width: 1),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  color: accentColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (colorCode.trim().isNotEmpty)
                                    ColorCodeBadge(code: colorCode),
                                  if (version != null)
                                    TechTag(label: 'v$version'),
                                  if (isDemo)
                                    const StatusChip(status: 'demo'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                brandAndLine.trim().isEmpty ? 'Paint Formula' : brandAndLine.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (variantName.trim().isNotEmpty) variantName.trim() else 'Standard variant',
                                  if (metaText != null && metaText!.trim().isNotEmpty) metaText!.trim(),
                                ].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        trailing ??
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.inkSecondary,
                              size: 22,
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
