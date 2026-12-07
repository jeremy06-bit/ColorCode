import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class StepByStepMixingGuideView extends StatelessWidget {
  const StepByStepMixingGuideView({super.key});

  String _n(double v) => PaintCalculationMixingService.format(v);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();

    if (!c.canStartGuide) {
      return Scaffold(
        appBar: const IndustrialAppBar(title: 'Mixing Guide'),
        body: EmptyStateView(
          icon: Icons.scale_outlined,
          title: 'No active mixing session',
          subtitle: 'Choose a published formula and calculate a batch before starting guided mixing.',
          actionLabel: 'Back to dashboard',
          onAction: () => context.go('/home'),
        ),
      );
    }

    final step = c.currentStep;
    final progress = c.confirmed / c.steps.length;

    return Scaffold(
      appBar: IndustrialAppBar(
        title: 'Guided Mixing',
        subtitle: c.allConfirmed
            ? 'ALL ${c.steps.length} STEPS CONFIRMED'
            : 'STEP ${c.confirmed + 1} OF ${c.steps.length}',
        showAccentLine: false,
      ),
      // Thumb-zone pinned operational controls (sizes strictly to button height)
      bottomNavigationBar: StickyBottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (step != null)
              OchrePrimaryButton(
                label: 'Mark Step ${c.confirmed + 1} Complete',
                icon: Icons.check_rounded,
                operational: true,
                onPressed: c.confirmStep,
              )
            else
              OchrePrimaryButton(
                label: 'Review & Save Mixing Session',
                icon: Icons.fact_check_outlined,
                operational: true,
                onPressed: () => context.push('/mixing-review'),
              ),
            const SizedBox(height: AppSpacing.xs),
            IndustrialTextButton(
              label: 'Undo Last Step',
              icon: Icons.undo_rounded,
              fullWidth: true,
              onPressed: c.confirmed == 0 ? null : c.undoStep,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Compact Deep Petrol Teal progress strip
          Container(
            width: double.infinity,
            color: AppColors.petrolDeep,
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: ResponsivePageBody(
              shrinkHeight: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        '${c.confirmed} OF ${c.steps.length} CONFIRMED',
                        style: AppTypography.labelBadge.copyWith(color: AppColors.ochreAccent),
                      ),
                      const Spacer(),
                      Text(
                        '${(progress * 100).round()}%',
                        style: AppTypography.labelBadge.copyWith(color: AppColors.pureWhite),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: AppRadius.progressBorderRadius,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: AppColors.ochreAccent,
                      backgroundColor: AppColors.petrolPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  if (c.formula?.isDemo == true) ...[
                    const DemoDataBanner(),
                    const SizedBox(height: 12),
                  ],
                  if (step != null) ...[
                    PrecisionScalePanel(
                      stepIndex: c.confirmed + 1,
                      totalSteps: c.steps.length,
                      componentName: step.name,
                      addAmountFormatted: _n(step.amount),
                      cumulativeFormatted: _n(step.cumulative),
                      unit: step.unit,
                      isAdditive: step.isAdditive,
                    ),
                    const SizedBox(height: 12),
                    const InlineFeedbackBanner(
                      message:
                          'Tare the digital scale with your empty mixing cup before Step 1. Pour slowly to match the cumulative target.',
                      tone: FeedbackTone.info,
                    ),
                  ] else
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: AppSpacing.cardBorderRadius,
                        border: Border.all(color: AppColors.success, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 44,
                            color: AppColors.success,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'All ${c.steps.length} steps confirmed',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppColors.success,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap "Review & Save Mixing Session" below to add notes and record this batch.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.success,
                                ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    overline: 'MIXING SEQUENCE',
                    title: 'Step Checklist',
                  ),
                  const SizedBox(height: 10),
                  FormulaComponentTable(
                    amountHeader: '+ ADD',
                    cumulativeHeader: 'TARGET',
                    rows: [
                      for (var i = 0; i < c.steps.length; i++)
                        ComponentTableRow(
                          index: i + 1,
                          name: c.steps[i].name,
                          subtitle: c.steps[i].isAdditive ? 'TDS additive' : null,
                          amountText: '+${_n(c.steps[i].amount)} ${c.steps[i].unit}',
                          cumulativeText: '${_n(c.steps[i].cumulative)} ${c.steps[i].unit}',
                          isAdditive: c.steps[i].isAdditive,
                          completed: i < c.confirmed,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
