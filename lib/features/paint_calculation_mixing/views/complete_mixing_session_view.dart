import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../personal_library/controllers/personal_library_controller.dart';
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class CompleteMixingSessionView extends StatelessWidget {
  const CompleteMixingSessionView({super.key});

  String _fmt(double v) => PaintCalculationMixingService.format(v);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();
    final f = c.formula;

    if (f == null || !c.allConfirmed) {
      return Scaffold(
        appBar: const IndustrialAppBar(title: 'Review & Save'),
        body: EmptyStateView(
          icon: Icons.fact_check_outlined,
          title: 'Steps not complete',
          subtitle: 'Confirm every mixing step in the guide before saving your session.',
          actionLabel: 'Back to dashboard',
          onAction: () => context.go('/home'),
        ),
      );
    }

    final finalStep = c.steps.last;

    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Complete Session',
        subtitle: 'IMMUTABLE PAINT JOB SNAPSHOT',
      ),
      bottomNavigationBar: StickyBottomActionBar(
        child: OchrePrimaryButton(
          label: c.saved ? 'Session Saved' : 'Complete & Save Session',
          icon: Icons.save_outlined,
          busy: c.busy,
          operational: true,
          onPressed: (c.busy || c.saved)
              ? null
              : () async {
                  final uid = context.read<AccountAccessController>().user!.uid;
                  final lib = context.read<PersonalLibraryController>();
                  final ok = await c.saveSession(uid);
                  if (ok) {
                    await lib.refreshOfflineState(uid: uid);
                  }
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          c.savedOffline
                              ? 'No connection: saved on this device. It will sync when you are online.'
                              : 'Mixing session saved.',
                        ),
                      ),
                    );
                    context.go('/home');
                  }
                },
        ),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (f.isDemo) ...[
              const DemoDataBanner(),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.petrolDeep,
                borderRadius: AppSpacing.cardBorderRadius,
                border: Border.all(color: AppColors.petrolMid),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ColorCodeBadge(code: f.colorCode, large: true),
                      TechTag(
                        label: 'v${f.version}',
                        backgroundColor: AppColors.petrolPrimary,
                        foregroundColor: AppColors.pureWhite,
                      ),
                      TechTag(
                        label: '${c.steps.length}/${c.steps.length} CONFIRMED',
                        backgroundColor: AppColors.successBg,
                        foregroundColor: AppColors.success,
                        icon: Icons.check_circle_outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${f.brandName} ${f.productLineName}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.pureWhite,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetric(
                          label: 'BASE BATCH',
                          value: '${_fmt(c.baseAmount)} ${c.baseUnit}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryMetric(
                          label: 'FINAL READY WEIGHT',
                          value: '${_fmt(finalStep.cumulative)} ${finalStep.unit}',
                          accent: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(
              overline: 'VERIFIED QUANTITIES',
              title: 'Confirmed Mixing Steps',
            ),
            const SizedBox(height: 10),
            FormulaComponentTable(
              amountHeader: '+ ADDED',
              cumulativeHeader: 'SCALE',
              rows: [
                for (var i = 0; i < c.steps.length; i++)
                  ComponentTableRow(
                    index: i + 1,
                    name: c.steps[i].name,
                    subtitle: c.steps[i].isAdditive ? 'TDS additive' : null,
                    amountText: '+${_fmt(c.steps[i].amount)} ${c.steps[i].unit}',
                    cumulativeText: '${_fmt(c.steps[i].cumulative)} ${c.steps[i].unit}',
                    isAdditive: c.steps[i].isAdditive,
                    completed: true,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'JOB LOG',
                    title: 'Mixing notes (optional)',
                  ),
                  const SizedBox(height: 10),
                  IndustrialTextField(
                    label: 'Booth temp, spray gun setup, or match notes',
                    maxLines: 3,
                    enabled: !c.busy && !c.saved,
                    onChanged: c.setNotes,
                  ),
                  if (c.error != null) ...[
                    const SizedBox(height: 12),
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                  ],
                  if (c.savedOffline) ...[
                    const SizedBox(height: 12),
                    const InlineFeedbackBanner(
                      title: 'Queued for offline sync',
                      message:
                          'Saved locally on this device. Synchronize from Library > Offline Formulas once online.',
                      tone: FeedbackTone.info,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkCanvas,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(
          color: accent ? AppColors.ochreAccent.withValues(alpha: 0.5) : AppColors.petrolPrimary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.sectionOverline.copyWith(
              color: AppColors.darkInkSecondary,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.monoLarge.copyWith(
                color: accent ? AppColors.ochreAccent : AppColors.pureWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
