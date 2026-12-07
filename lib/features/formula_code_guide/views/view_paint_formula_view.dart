import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../../personal_library/controllers/personal_library_controller.dart';
import '../controllers/formula_code_guide_controller.dart';
import '../models/paint_formula_model.dart';

class ViewPaintFormulaView extends StatefulWidget {
  const ViewPaintFormulaView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<ViewPaintFormulaView> createState() => _ViewPaintFormulaViewState();
}

class _ViewPaintFormulaViewState extends State<ViewPaintFormulaView> {
  late final Future<PaintFormulaModel?> _future = _load();

  Future<PaintFormulaModel?> _load() async {
    final f = await context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
    if (f != null && mounted) {
      context.read<PersonalLibraryController>().recordRecent(f);
    }
    return f;
  }

  Future<void> _show(Future<String?> action) async {
    final err = await action;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.read<PersonalLibraryController>();
    final guide = context.read<FormulaCodeGuideController>();

    return FutureBuilder<PaintFormulaModel?>(
      future: _future,
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            appBar: IndustrialAppBar(title: 'Paint Formula'),
            body: BrandedLoadingView(label: 'Loading formula sheet...'),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: const IndustrialAppBar(title: 'Paint Formula'),
            body: ErrorStateView(message: '${snap.error}'),
          );
        }
        final f = snap.data;
        if (f == null) {
          return const Scaffold(
            appBar: IndustrialAppBar(title: 'Paint Formula'),
            body: EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Formula not found',
              subtitle: 'This formula may have been unpublished or removed.',
            ),
          );
        }

        final units = {for (final x in f.components) x.unit};
        final total = f.components.fold<double>(0, (a, b) => a + b.amount);
        final rows = [
          for (var i = 0; i < f.components.length; i++)
            ComponentTableRow(
              index: i + 1,
              name: f.components[i].name,
              amountText:
                  '${PaintCalculationMixingService.format(f.components[i].amount)} ${f.components[i].unit}',
            ),
        ];

        return Scaffold(
          appBar: IndustrialAppBar(
            title: 'Formula Sheet',
            subtitle: '${f.colorCode.toUpperCase()} · v${f.version}',
          ),
          bottomNavigationBar: StickyBottomActionBar(
            child: OchrePrimaryButton(
              label: 'Open Quantity Calculator',
              icon: Icons.calculate_outlined,
              operational: true,
              onPressed: () => context.push('/calculate/${f.id}'),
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
                // Technical Sheet Header Card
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
                          ColorCodeBadge(code: f.colorCode, large: true),
                          TechTag(
                            label: 'v${f.version}',
                            backgroundColor: AppColors.petrolPrimary,
                            foregroundColor: AppColors.pureWhite,
                          ),
                          if (f.variantName.isNotEmpty)
                            TechTag(
                              label: f.variantName,
                              backgroundColor: AppColors.petrolMid,
                              foregroundColor: AppColors.pureWhite,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${f.brandName} ${f.productLineName}',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppColors.pureWhite,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Source: ${f.source}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.darkInkSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Mobile 2x2 Technical Utility Bar (large 48dp+ touch targets)
                SurfaceCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StreamBuilder<bool>(
                              stream: lib.isSaved(f.id),
                              builder: (_, s) {
                                final saved = s.data ?? false;
                                return _FormulaActionTile(
                                  icon: saved ? Icons.bookmark : Icons.bookmark_border,
                                  label: saved ? 'Saved' : 'Bookmark',
                                  highlighted: saved,
                                  onTap: () => lib.toggleSaved(f, saved),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _FormulaActionTile(
                              icon: Icons.download_for_offline_outlined,
                              label: 'Offline 24h',
                              onTap: () async {
                                final msg = await lib.downloadForOffline(f);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(content: Text(msg)));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      if (f.exportAllowed) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _FormulaActionTile(
                                icon: Icons.picture_as_pdf_outlined,
                                label: 'Export PDF',
                                onTap: () => _show(guide.exportFormula(f)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _FormulaActionTile(
                                icon: Icons.print_outlined,
                                label: 'Print Sheet',
                                onTap: () => _show(guide.printFormula(f)),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        const InlineFeedbackBanner(
                          message:
                              'Export, print, and offline download are restricted by this formula\'s source.',
                          tone: FeedbackTone.warning,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  overline: 'BASE FORMULATION',
                  title: 'Components (add in order)',
                ),
                const SizedBox(height: 10),
                FormulaComponentTable(
                  rows: rows,
                  amountHeader: 'AMOUNT',
                  totalLabel: units.length == 1 ? 'Base formula total' : null,
                  totalValueText: units.length == 1
                      ? '${PaintCalculationMixingService.format(total)} ${units.first}'
                      : null,
                ),
                const SizedBox(height: 12),
                const InlineFeedbackBanner(
                  message:
                      'Digital swatches and formulas are references. A spray-out test or professional color check may still be needed.',
                  tone: FeedbackTone.info,
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  overline: 'SUPPORT & QUALITY',
                  title: 'Formula actions',
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.rate_review_outlined),
                        title: const Text('Give formula feedback'),
                        subtitle: const Text('Share observations or suggestions'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/formula/${f.id}/feedback'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.report_problem_outlined, color: AppColors.error),
                        title: const Text('Report an incorrect formula'),
                        subtitle: const Text('Flag quantity, component, or color mismatch issues'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/formula/${f.id}/report'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_searching_outlined),
                        title: const Text('Where is my paint code?'),
                        subtitle: const Text('Check manufacturer plate locations'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/code-guide'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FormulaActionTile extends StatelessWidget {
  const _FormulaActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.ochreSoft : AppColors.alabasterCanvas,
      borderRadius: AppSpacing.controlBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.controlBorderRadius,
            border: Border.all(
              color: highlighted ? AppColors.ochreAccent : AppColors.warmBorder,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: highlighted ? AppColors.ochreInk : AppColors.petrolPrimary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 11.5,
                      color: highlighted ? AppColors.ochreInk : AppColors.inkPrimary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
