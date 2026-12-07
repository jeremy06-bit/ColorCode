import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Signature high-contrast Deep Petrol Teal scale instrument panel.
/// Displays component name, amount to pour (white), and cumulative scale reading (40sp Ochre Gold).
class PrecisionScalePanel extends StatelessWidget {
  const PrecisionScalePanel({
    super.key,
    required this.stepIndex,
    required this.totalSteps,
    required this.componentName,
    required this.addAmountFormatted,
    required this.cumulativeFormatted,
    required this.unit,
    this.isAdditive = false,
  });

  final int stepIndex;
  final int totalSteps;
  final String componentName;
  final String addAmountFormatted;
  final String cumulativeFormatted;
  final String unit;
  final bool isAdditive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.petrolDeep,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(
          color: isAdditive ? AppColors.ochreAccent : AppColors.petrolMid,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.ochreAccent.withValues(alpha: 0.16),
                  borderRadius: AppSpacing.chipBorderRadius,
                  border: Border.all(color: AppColors.ochreAccent.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'STEP $stepIndex OF $totalSteps',
                  style: AppTypography.labelBadge.copyWith(color: AppColors.ochreAccent),
                ),
              ),
              if (isAdditive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.ochreAccent,
                    borderRadius: AppSpacing.chipBorderRadius,
                  ),
                  child: Text(
                    'ADDITIVE (TDS)',
                    style: AppTypography.labelBadge.copyWith(
                      color: AppColors.petrolDeep,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            componentName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.pureWhite,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkCanvas,
              borderRadius: AppSpacing.controlBorderRadius,
              border: Border.all(color: AppColors.petrolPrimary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SCALE SHOULD READ (CUMULATIVE TARGET)',
                  style: AppTypography.sectionOverline.copyWith(
                    color: AppColors.darkInkSecondary,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(cumulativeFormatted, style: AppTypography.scaleReadout),
                      const SizedBox(width: 8),
                      Text(
                        unit,
                        style: AppTypography.monoLarge.copyWith(
                          color: AppColors.ochreAccent.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.add_circle_outline, color: AppColors.pureWhite, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'POUR THIS STEP:',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.sectionOverline.copyWith(
                    color: AppColors.darkInkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '+$addAmountFormatted $unit',
                    style: AppTypography.scaleSubReadout,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Row data for [FormulaComponentTable]. Pure presentation DTO.
class ComponentTableRow {
  const ComponentTableRow({
    required this.index,
    required this.name,
    required this.amountText,
    this.cumulativeText,
    this.subtitle,
    this.isAdditive = false,
    this.completed = false,
  });

  final int index;
  final String name;
  final String amountText;
  final String? cumulativeText;
  final String? subtitle;
  final bool isAdditive;
  final bool completed;
}

/// Technical-sheet precision table for formula ingredients and scaled mixing batches.
class FormulaComponentTable extends StatelessWidget {
  const FormulaComponentTable({
    super.key,
    required this.rows,
    this.amountHeader = 'AMOUNT',
    this.cumulativeHeader,
    this.totalLabel,
    this.totalValueText,
  });

  final List<ComponentTableRow> rows;
  final String amountHeader;
  final String? cumulativeHeader;
  final String? totalLabel;
  final String? totalValueText;

  @override
  Widget build(BuildContext context) {
    final showCumul = cumulativeHeader != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(color: AppColors.warmBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppColors.warmSurface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('#', style: AppTypography.sectionOverline),
                ),
                Expanded(
                  flex: 4,
                  child: Text('COMPONENT', style: AppTypography.sectionOverline),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    amountHeader,
                    textAlign: TextAlign.right,
                    style: AppTypography.sectionOverline,
                  ),
                ),
                if (showCumul)
                  Expanded(
                    flex: 2,
                    child: Text(
                      cumulativeHeader!,
                      textAlign: TextAlign.right,
                      style: AppTypography.sectionOverline,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Container(
              color: rows[i].isAdditive
                  ? AppColors.ochreSoft.withValues(alpha: 0.65)
                  : AppColors.pureWhite,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: rows[i].completed
                        ? const Icon(Icons.check_circle, size: 18, color: AppColors.success)
                        : Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: rows[i].isAdditive
                                  ? AppColors.ochreAccent
                                  : AppColors.petrolTint,
                              borderRadius: AppSpacing.chipBorderRadius,
                            ),
                            child: Text(
                              '${rows[i].index}',
                              style: AppTypography.labelBadge.copyWith(
                                fontSize: 11,
                                color: AppColors.petrolDeep,
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rows[i].name,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppColors.inkPrimary,
                              ),
                        ),
                        if (rows[i].subtitle != null)
                          Text(
                            rows[i].subtitle!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 11.5,
                                  color: rows[i].isAdditive
                                      ? AppColors.ochreInk
                                      : AppColors.inkSecondary,
                                ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      rows[i].amountText,
                      textAlign: TextAlign.right,
                      style: AppTypography.monoValue.copyWith(
                        color: AppColors.inkPrimary,
                      ),
                    ),
                  ),
                  if (showCumul)
                    Expanded(
                      flex: 2,
                      child: Text(
                        rows[i].cumulativeText ?? '',
                        textAlign: TextAlign.right,
                        style: AppTypography.monoValue.copyWith(
                          color: AppColors.petrolPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (totalLabel != null && totalValueText != null)
            Container(
              color: AppColors.petrolDeep,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      totalLabel!.toUpperCase(),
                      style: AppTypography.labelBadge.copyWith(
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    totalValueText!,
                    style: AppTypography.monoLarge.copyWith(
                      color: AppColors.ochreAccent,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
