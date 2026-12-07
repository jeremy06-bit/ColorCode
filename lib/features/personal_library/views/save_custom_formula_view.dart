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
import '../../formula_code_guide/models/formula_component_model.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../controllers/personal_library_controller.dart';
import '../models/custom_formula_model.dart';

class _Row {
  final name = TextEditingController();
  final amount = TextEditingController();
  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class SaveCustomFormulaView extends StatefulWidget {
  const SaveCustomFormulaView({super.key});
  @override
  State<SaveCustomFormulaView> createState() => _SaveCustomFormulaViewState();
}

class _SaveCustomFormulaViewState extends State<SaveCustomFormulaView> {
  late final _stream = context.read<PersonalLibraryController>().customFormulas;

  void _openCreateSheet() {
    showIndustrialBottomSheet<void>(
      context: context,
      overline: 'NEW RECIPE',
      title: 'Create Personal Formula',
      builder: (_) => const _CreateCustomFormulaSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<PersonalLibraryController>();
    return Scaffold(
      appBar: const IndustrialAppBar(title: 'Custom Formulas'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Formula'),
        onPressed: _openCreateSheet,
      ),
      body: ResponsivePageBody(
        child: StreamBuilder<List<CustomFormulaModel>>(
          stream: _stream,
          builder: (_, s) {
            if (s.hasError) return ErrorStateView(message: '${s.error}');
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final items = s.data!;
            if (items.isEmpty) {
              return EmptyStateView(
                icon: Icons.science_outlined,
                title: 'No custom formulas yet',
                subtitle:
                    'Save your own custom blends and tint adjustments privately in your account.',
                actionLabel: 'New custom formula',
                onAction: _openCreateSheet,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _CustomFormulaTile(
                formula: items[i],
                onDelete: () async {
                  final ok = await showConfirmDeleteDialog(
                    context,
                    title: 'Delete custom formula?',
                    message:
                        'Remove "${items[i].colorName}" from your personal formulas? This cannot be undone.',
                  );
                  if (ok) await c.deleteCustom(items[i].id);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CreateCustomFormulaSheet extends StatefulWidget {
  const _CreateCustomFormulaSheet();

  @override
  State<_CreateCustomFormulaSheet> createState() => _CreateCustomFormulaSheetState();
}

class _CreateCustomFormulaSheetState extends State<_CreateCustomFormulaSheet> {
  static const _units = ['g', 'kg', 'ml', 'l'];
  final _colorName = TextEditingController();
  final _rows = <_Row>[_Row()];
  String _unit = 'g';

  @override
  void dispose() {
    _colorName.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save() async {
    final c = context.read<PersonalLibraryController>();
    if (_colorName.text.trim().isEmpty) {
      _toast('Enter a color name.');
      return;
    }
    final comps = <FormulaComponentModel>[];
    for (final r in _rows) {
      final amt = double.tryParse(r.amount.text.trim());
      if (r.name.text.trim().isEmpty || amt == null || amt <= 0) {
        _toast('Every component needs a name and an amount above 0.');
        return;
      }
      comps.add(FormulaComponentModel(name: r.name.text.trim(), amount: amt, unit: _unit));
    }
    final ok = await c.addCustom(_colorName.text.trim(), _unit, comps);
    if (ok && mounted) {
      _toast('Personal formula saved.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PersonalLibraryController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        IndustrialTextField(
          controller: _colorName,
          label: 'Color name / custom label *',
          prefixIcon: Icons.palette_outlined,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialDropdown<String>(
          label: 'Measurement unit',
          prefixIcon: Icons.straighten_outlined,
          value: _unit,
          items: [
            for (final u in _units)
              DropdownMenuItem(
                value: u,
                child: Text(u, style: AppTypography.monoValue),
              ),
          ],
          onChanged: c.busy ? null : (v) => setState(() => _unit = v!),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('COMPONENTS', style: AppTypography.sectionOverline),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < _rows.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.alabasterCanvas,
              borderRadius: AppSpacing.controlBorderRadius,
              border: Border.all(color: AppColors.warmBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TechTag(label: 'PART ${i + 1}'),
                    const Spacer(),
                    if (_rows.length > 1)
                      IconButton(
                        tooltip: 'Remove part',
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: c.busy
                            ? null
                            : () => setState(() {
                                  _rows[i].dispose();
                                  _rows.removeAt(i);
                                }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                IndustrialTextField(
                  controller: _rows[i].name,
                  label: 'Component / Toner name *',
                  textInputAction: TextInputAction.next,
                  enabled: !c.busy,
                ),
                const SizedBox(height: AppSpacing.sm),
                IndustrialTextField(
                  controller: _rows[i].amount,
                  label: 'Amount ($_unit) *',
                  isMonospace: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  enabled: !c.busy,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        IndustrialOutlinedButton(
          label: 'Add another component',
          icon: Icons.add,
          onPressed: c.busy ? null : () => setState(() => _rows.add(_Row())),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImageUploadSlot(
          label: 'Reference photo (optional)',
          file: c.customPhoto,
          onPick: () => c.pickCustomPhoto(),
        ),
        if (c.error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
        ],
        const SizedBox(height: AppSpacing.md),
        OchrePrimaryButton(
          label: 'Save Personal Formula',
          icon: Icons.save_outlined,
          busy: c.busy,
          operational: true,
          onPressed: c.busy ? null : _save,
        ),
      ],
    );
  }
}

class _CustomFormulaTile extends StatelessWidget {
  const _CustomFormulaTile({required this.formula, required this.onDelete});
  final CustomFormulaModel formula;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: formula.photoUrl == null || formula.photoUrl!.isEmpty
            ? Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.ochreSoft,
                  borderRadius: AppSpacing.controlBorderRadius,
                ),
                child: const Icon(Icons.science_outlined, color: AppColors.ochreInk),
              )
            : SafeNetworkImage(
                url: formula.photoUrl!,
                width: 44,
                height: 44,
                borderRadius: AppSpacing.controlBorderRadius,
              ),
        title: Text(formula.colorName, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 6,
            children: [
              TechTag(label: '${formula.components.length} PARTS'),
              TechTag(
                label: formula.unit.toUpperCase(),
                backgroundColor: AppColors.ochreSoft,
                foregroundColor: AppColors.ochreInk,
              ),
            ],
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          if (formula.photoUrl != null && formula.photoUrl!.isNotEmpty) ...[
            SafeNetworkImage(
              url: formula.photoUrl!,
              height: 150,
              width: double.infinity,
              borderRadius: AppSpacing.controlBorderRadius,
            ),
            const SizedBox(height: 10),
          ],
          FormulaComponentTable(
            rows: [
              for (var i = 0; i < formula.components.length; i++)
                ComponentTableRow(
                  index: i + 1,
                  name: formula.components[i].name,
                  amountText:
                      '${PaintCalculationMixingService.format(formula.components[i].amount)} ${formula.components[i].unit}',
                ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: DestructiveButton(
              label: 'Delete formula',
              icon: Icons.delete_outline,
              fullWidth: false,
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}
