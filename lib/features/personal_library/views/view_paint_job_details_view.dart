import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../../core/widgets/status_chip.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';

class ViewPaintJobDetailsView extends StatefulWidget {
  const ViewPaintJobDetailsView({super.key, required this.jobId});
  final String jobId;
  @override
  State<ViewPaintJobDetailsView> createState() => _ViewPaintJobDetailsViewState();
}

class _ViewPaintJobDetailsViewState extends State<ViewPaintJobDetailsView> {
  late final Future<PaintJobModel?> _future =
      context.read<PersonalLibraryController>().getJob(widget.jobId);

  String _n(num v) => PaintCalculationMixingService.format(v.toDouble());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Paint Job Details',
        subtitle: 'IMMUTABLE JOB RECORD',
      ),
      body: FutureBuilder<PaintJobModel?>(
        future: _future,
        builder: (_, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) return ErrorStateView(message: '${s.error}');
          final j = s.data;
          if (j == null) {
            return const EmptyStateView(
              icon: Icons.work_off_outlined,
              title: 'Paint job not found',
              subtitle: 'This job record could not be located in your account.',
            );
          }

          return ResponsivePageBody(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (j.isDemo) ...[
                  const DemoDataBanner(),
                  const SizedBox(height: 12),
                ],
                // Deep Petrol Teal Metadata Header
                Container(
                  padding: const EdgeInsets.all(18),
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
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (j.colorCode.isNotEmpty)
                            ColorCodeBadge(code: j.colorCode, large: true),
                          StatusChip(status: j.type),
                          if (j.isMixing && j.formulaVersion > 0)
                            TechTag(
                              label: 'v${j.formulaVersion}',
                              backgroundColor: AppColors.petrolPrimary,
                              foregroundColor: AppColors.pureWhite,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        j.title.isEmpty ? 'Paint Job' : j.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppColors.pureWhite,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${j.dateLabel} · Saved to your account',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.darkInkSecondary,
                            ),
                      ),
                      if (j.vehicle.isNotEmpty ||
                          j.variantName.isNotEmpty ||
                          j.source.isNotEmpty ||
                          j.isMixing ||
                          j.quantityText.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.darkCanvas,
                            borderRadius: AppSpacing.controlBorderRadius,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (j.vehicle.isNotEmpty)
                                _MetaRow(label: 'Vehicle', value: j.vehicle),
                              if (j.variantName.isNotEmpty)
                                _MetaRow(label: 'Variant', value: j.variantName),
                              if (j.isMixing) ...[
                                _MetaRow(
                                  label: 'Base Batch',
                                  value: '${_n(j.baseAmount)} ${j.baseUnit}',
                                  mono: true,
                                ),
                                if (j.source.isNotEmpty)
                                  _MetaRow(label: 'Source', value: j.source),
                              ] else if (j.quantityText.isNotEmpty)
                                _MetaRow(
                                  label: 'Quantity Used',
                                  value: j.quantityText,
                                  mono: true,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (j.isMixing && j.steps.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionHeader(
                    overline: 'SNAPSHOT QUANTITIES',
                    title: 'Recorded Mixing Steps',
                  ),
                  const SizedBox(height: 10),
                  FormulaComponentTable(
                    amountHeader: '+ ADDED',
                    cumulativeHeader: 'SCALE',
                    rows: [
                      for (var i = 0; i < j.steps.length; i++)
                        ComponentTableRow(
                          index: i + 1,
                          name: '${j.steps[i]['name'] ?? ''}',
                          subtitle: j.steps[i]['isAdditive'] == true ? 'TDS additive' : null,
                          amountText:
                              '+${_n((j.steps[i]['amount'] ?? 0) as num)} ${j.steps[i]['unit'] ?? ''}',
                          cumulativeText:
                              '${_n((j.steps[i]['cumulative'] ?? 0) as num)} ${j.steps[i]['unit'] ?? ''}',
                          isAdditive: j.steps[i]['isAdditive'] == true,
                          completed: true,
                        ),
                    ],
                  ),
                ],
                if (j.notes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(overline: 'OBSERVATIONS', title: 'Job Notes'),
                        const SizedBox(height: 8),
                        Text(j.notes, style: Theme.of(context).textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ],
                if (j.beforePhotoUrl != null || j.afterPhotoUrl != null) ...[
                  const SizedBox(height: 20),
                  const SectionHeader(overline: 'DOCUMENTATION', title: 'Before & After Photos'),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final sideBySide = constraints.maxWidth >= 520 &&
                          j.beforePhotoUrl != null &&
                          j.afterPhotoUrl != null;
                      final cards = [
                        if (j.beforePhotoUrl != null)
                          _PhotoCard(label: 'BEFORE', url: j.beforePhotoUrl!),
                        if (j.afterPhotoUrl != null)
                          _PhotoCard(label: 'AFTER', url: j.afterPhotoUrl!),
                      ];
                      if (sideBySide) {
                        return Row(
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 12),
                            Expanded(child: cards[1]),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            cards[i],
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value, this.mono = false});
  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label.toUpperCase(),
              style: AppTypography.sectionOverline.copyWith(
                color: AppColors.darkInkSecondary,
                fontSize: 10,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: mono
                  ? AppTypography.monoValue.copyWith(color: AppColors.ochreAccent)
                  : Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.pureWhite),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.label, required this.url});
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TechTag(label: label),
          const SizedBox(height: 8),
          SafeNetworkImage(
            url: url,
            height: 200,
            width: double.infinity,
            borderRadius: AppSpacing.controlBorderRadius,
          ),
        ],
      ),
    );
  }
}
