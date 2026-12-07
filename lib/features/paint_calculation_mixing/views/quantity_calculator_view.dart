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
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class QuantityCalculatorView extends StatefulWidget {
  const QuantityCalculatorView({super.key, this.formulaId = '', this.preloaded = false});
  final String formulaId;
  final bool preloaded; // true when the formula came from an offline download
  @override
  State<QuantityCalculatorView> createState() => _QuantityCalculatorViewState();
}

class _QuantityCalculatorViewState extends State<QuantityCalculatorView> {
  static const _massUnits = ['g', 'kg'];
  static const _volumeUnits = ['ml', 'l'];
  static const _allUnits = ['g', 'kg', 'ml', 'l'];

  final _amount = TextEditingController();
  String _unit = 'g';

  List<String> _compatibleUnits(String? defaultUnit) {
    final u = defaultUnit?.toLowerCase().trim();
    if (u == null || u.isEmpty) return _allUnits;
    if (_massUnits.contains(u)) return _massUnits;
    if (_volumeUnits.contains(u)) return _volumeUnits;
    return _allUnits;
  }

  String _familyLabel(String? defaultUnit) {
    final u = defaultUnit?.toLowerCase().trim();
    if (_massUnits.contains(u)) return 'Mass formula (g / kg only)';
    if (_volumeUnits.contains(u)) return 'Volume formula (ml / l only)';
    return 'Select measurement unit';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final c = context.read<PaintCalculationMixingController>();
      if (!widget.preloaded) await c.prepare(widget.formulaId);
      final u = c.defaultUnit;
      final allowed = _compatibleUnits(u);
      if (mounted && u != null && allowed.contains(u)) {
        setState(() => _unit = u);
      } else if (mounted && !allowed.contains(_unit)) {
        setState(() => _unit = allowed.first);
      }
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _show(Future<String?> action) async {
    final err = await action;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  String _fmt(double v) => PaintCalculationMixingService.format(v);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();
    final f = c.formula;
    final line = c.productLine;
    final allowedUnits = _compatibleUnits(c.defaultUnit);
    final activeUnit = allowedUnits.contains(_unit) ? _unit : allowedUnits.first;

    return Scaffold(
      appBar: IndustrialAppBar(
        title: 'Quantity Calculator',
        subtitle: widget.preloaded ? 'OFFLINE BATCH MODE' : null,
      ),
      bottomNavigationBar: (f == null || !c.hasPlan)
          ? null
          : StickyBottomActionBar(
              child: OchrePrimaryButton(
                label: c.canStartGuide
                    ? 'Start Step-by-Step Mixing'
                    : 'Guided Mixing Blocked (TDS Required)',
                icon: c.canStartGuide ? Icons.play_arrow_rounded : Icons.lock_outline,
                operational: true,
                onPressed: c.canStartGuide ? () => context.push('/mixing-guide') : null,
              ),
            ),
      body: c.loading
          ? const BrandedLoadingView(label: 'Loading calculator...')
          : f == null
              ? EmptyStateView(
                  icon: Icons.calculate_outlined,
                  title: 'Formula not loaded',
                  subtitle: c.error ?? 'Select a formula to calculate batch quantities.',
                  actionLabel: 'Back to dashboard',
                  onAction: () => context.go('/home'),
                )
              : ResponsivePageBody(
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
                                ColorCodeBadge(code: f.colorCode),
                                TechTag(
                                  label: 'v${f.version}',
                                  backgroundColor: AppColors.petrolPrimary,
                                  foregroundColor: AppColors.pureWhite,
                                ),
                                if (widget.preloaded)
                                  const TechTag(
                                    label: 'OFFLINE COPY',
                                    backgroundColor: AppColors.infoBg,
                                    foregroundColor: AppColors.info,
                                    icon: Icons.offline_pin_outlined,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${f.brandName} ${f.productLineName}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                            if (line != null &&
                                (line.reducerRatio > 0 || line.hardenerRatio > 0)) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (line.reducerRatio > 0)
                                    TechTag(
                                      label: 'REDUCER 1:${_fmt(line.reducerRatio)}',
                                      backgroundColor: AppColors.ochreSoft,
                                      foregroundColor: AppColors.ochreInk,
                                    ),
                                  if (line.hardenerRatio > 0)
                                    TechTag(
                                      label: 'HARDENER 1:${_fmt(line.hardenerRatio)}',
                                      backgroundColor: AppColors.ochreSoft,
                                      foregroundColor: AppColors.ochreInk,
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SectionHeader(title: 'Batch Target'),
                            const SizedBox(height: 4),
                            Text(
                              _familyLabel(c.defaultUnit),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _amount,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => c.calculate(_amount.text, activeUnit),
                              style: AppTypography.monoLarge.copyWith(fontSize: 22),
                              decoration: InputDecoration(
                                labelText: 'Base paint amount',
                                hintText: 'e.g. 250',
                                prefixIcon: const Icon(Icons.scale_outlined),
                                suffixText: activeUnit,
                                suffixStyle: AppTypography.monoLarge.copyWith(
                                  color: AppColors.petrolPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SegmentedButton<String>(
                              segments: [
                                for (final u in allowedUnits)
                                  ButtonSegment<String>(
                                    value: u,
                                    label: Text(u, style: AppTypography.labelBadge),
                                  ),
                              ],
                              selected: {activeUnit},
                              showSelectedIcon: false,
                              onSelectionChanged: (sel) => setState(() => _unit = sel.first),
                            ),
                            const SizedBox(height: 14),
                            PetrolPrimaryButton(
                              label: 'Calculate Quantities',
                              icon: Icons.calculate_outlined,
                              operational: true,
                              onPressed: () => c.calculate(_amount.text, activeUnit),
                            ),
                            if (c.error != null) ...[
                              const SizedBox(height: 12),
                              InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                            ],
                          ],
                        ),
                      ),
                      if (c.hasPlan) ...[
                        const SizedBox(height: 16),
                        if (c.blockReason != null)
                          TdsGuardBanner(reason: c.blockReason!)
                        else if (line != null && line.tdsSource.trim().isNotEmpty)
                          TdsVerifiedBadge(tdsSource: line.tdsSource),
                        const SizedBox(height: 18),
                        SectionHeader(
                          title: 'Scaled Quantities (${_fmt(c.baseAmount)} ${c.baseUnit} base)',
                        ),
                        const SizedBox(height: 10),
                        FormulaComponentTable(
                          amountHeader: '+ ADD',
                          cumulativeHeader: 'SCALE TARGET',
                          rows: [
                            for (var i = 0; i < c.steps.length; i++)
                              ComponentTableRow(
                                index: i + 1,
                                name: c.steps[i].name,
                                subtitle: c.steps[i].isAdditive
                                    ? 'Additive ratio from product line TDS'
                                    : null,
                                amountText: '+${_fmt(c.steps[i].amount)} ${c.steps[i].unit}',
                                cumulativeText: '${_fmt(c.steps[i].cumulative)} ${c.steps[i].unit}',
                                isAdditive: c.steps[i].isAdditive,
                              ),
                          ],
                          totalLabel: 'Ready-to-spray final scale reading',
                          totalValueText: '${_fmt(c.steps.last.cumulative)} ${c.steps.last.unit}',
                        ),
                        if (f.exportAllowed) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: IndustrialOutlinedButton(
                                  label: 'Export PDF',
                                  icon: Icons.picture_as_pdf_outlined,
                                  onPressed: () => _show(c.exportBatch()),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: IndustrialOutlinedButton(
                                  label: 'Print Batch',
                                  icon: Icons.print_outlined,
                                  onPressed: () => _show(c.printBatch()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
    );
  }
}
