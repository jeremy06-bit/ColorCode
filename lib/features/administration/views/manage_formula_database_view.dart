import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../color_search/models/color_variant_model.dart';
import '../../color_search/models/factory_color_model.dart';
import '../../formula_code_guide/models/formula_component_model.dart';
import '../../formula_code_guide/models/paint_brand_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../controllers/administration_controller.dart';

class _Row {
  final name = TextEditingController();
  final amount = TextEditingController();
  final unit = TextEditingController(text: 'g');
  void dispose() {
    name.dispose();
    amount.dispose();
    unit.dispose();
  }
}

T? _find<T>(List<T> list, bool Function(T) test) {
  for (final x in list) {
    if (test(x)) return x;
  }
  return null;
}

class ManageFormulaDatabaseView extends StatefulWidget {
  const ManageFormulaDatabaseView({super.key});
  @override
  State<ManageFormulaDatabaseView> createState() => _ManageFormulaDatabaseViewState();
}

class _ManageFormulaDatabaseViewState extends State<ManageFormulaDatabaseView> {
  final _source = TextEditingController();
  final _rows = <_Row>[_Row()];
  bool _demo = true;
  bool _exportAllowed = true;

  String? _colorId, _variantId, _brandId, _lineId;
  List<FactoryColorModel> _colors = [];
  List<ColorVariantModel> _variants = [];
  List<PaintBrandModel> _brands = [];
  List<ProductLineModel> _lines = [];

  @override
  void dispose() {
    _source.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final c = context.read<AdministrationController>();
    final color = _find(_colors, (x) => x.id == _colorId);
    final brand = _find(_brands, (x) => x.id == _brandId);
    final line = _find(_lines, (x) => x.id == _lineId);
    final variant = _find(_variants, (x) => x.id == _variantId);

    if (color == null || brand == null || line == null || _source.text.trim().isEmpty) {
      _toast('Select color, brand, product line and enter the source.');
      return;
    }
    final comps = <FormulaComponentModel>[];
    for (final r in _rows) {
      final amt = double.tryParse(r.amount.text.trim());
      if (r.name.text.trim().isEmpty || amt == null || amt <= 0) {
        _toast('Every component needs a name and an amount above 0.');
        return;
      }
      comps.add(
        FormulaComponentModel(name: r.name.text.trim(), amount: amt, unit: r.unit.text.trim()),
      );
    }

    final ok = await c.saveFormulaDraft({
      'colorId': color.id,
      'colorCode': color.code,
      'variantId': variant?.id ?? '',
      'variantName': variant?.description ?? '',
      'brandId': brand.id,
      'brandName': brand.name,
      'productLineId': line.id,
      'productLineName': line.name,
      'version': 1,
      'source': _source.text.trim(),
      'isDemo': _demo,
      'exportAllowed': _exportAllowed,
      'components': comps.map((x) => x.toMap()).toList(),
    });
    if (ok) {
      _toast('Draft saved. Verify it in "Verify Formula Information".');
      setState(() {
        for (final r in _rows) {
          r.dispose();
        }
        _rows
          ..clear()
          ..add(_Row());
        _source.clear();
      });
    }
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Formula Database',
        subtitle: 'ADMIN · AUTHOR DRAFT FORMULA',
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Card 1: Catalog Linkage
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'STEP 1 · TARGET SYSTEM',
                    title: 'Color & Paint System',
                  ),
                  const SizedBox(height: 14),
                  StreamBuilder<List<FactoryColorModel>>(
                    stream: c.factoryColors,
                    builder: (_, s) {
                      _colors = s.data ?? [];
                      return IndustrialDropdown<String>(
                        label: 'Factory color *',
                        hint: 'Select factory color',
                        prefixIcon: Icons.palette_outlined,
                        value: _colors.any((x) => x.id == _colorId) ? _colorId : null,
                        items: [
                          for (final x in _colors)
                            DropdownMenuItem(value: x.id, child: Text(x.label)),
                        ],
                        onChanged: (v) => setState(() {
                          _colorId = v;
                          _variantId = null;
                        }),
                      );
                    },
                  ),
                  if (_colorId != null) ...[
                    const SizedBox(height: 12),
                    StreamBuilder<List<ColorVariantModel>>(
                      stream: c.variants(_colorId!),
                      builder: (_, s) {
                        _variants = s.data ?? [];
                        return IndustrialDropdown<String>(
                          label: 'Color variant (optional)',
                          hint: 'Standard (no variant)',
                          prefixIcon: Icons.color_lens_outlined,
                          value: _variants.any((x) => x.id == _variantId) ? _variantId : null,
                          items: [
                            for (final x in _variants)
                              DropdownMenuItem(value: x.id, child: Text(x.description)),
                          ],
                          onChanged: (v) => setState(() => _variantId = v),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  StreamBuilder<List<PaintBrandModel>>(
                    stream: c.brands,
                    builder: (_, s) {
                      _brands = s.data ?? [];
                      return IndustrialDropdown<String>(
                        label: 'Paint brand *',
                        hint: 'Select paint brand',
                        prefixIcon: Icons.factory_outlined,
                        value: _brands.any((x) => x.id == _brandId) ? _brandId : null,
                        items: [
                          for (final x in _brands)
                            DropdownMenuItem(value: x.id, child: Text(x.name)),
                        ],
                        onChanged: (v) => setState(() {
                          _brandId = v;
                          _lineId = null;
                        }),
                      );
                    },
                  ),
                  if (_brandId != null) ...[
                    const SizedBox(height: 12),
                    StreamBuilder<List<ProductLineModel>>(
                      stream: c.productLines(_brandId!),
                      builder: (_, s) {
                        _lines = s.data ?? [];
                        return IndustrialDropdown<String>(
                          label: 'Product line *',
                          hint: 'Select product line',
                          prefixIcon: Icons.layers_outlined,
                          value: _lines.any((x) => x.id == _lineId) ? _lineId : null,
                          items: [
                            for (final x in _lines)
                              DropdownMenuItem(value: x.id, child: Text(x.name)),
                          ],
                          onChanged: (v) => setState(() => _lineId = v),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 2: Governance & Licensing
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'STEP 2 · ATTRIBUTION & LICENSING',
                    title: 'Source & Permissions',
                  ),
                  const SizedBox(height: 12),
                  IndustrialTextField(
                    controller: _source,
                    label: 'Source *',
                    hint: 'e.g. "Demo data - classroom only" or OEM TDS',
                    prefixIcon: Icons.source_outlined,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Demo data only (not for real mixing)'),
                    subtitle: const Text('Displays amber safety warning banners everywhere'),
                    value: _demo,
                    onChanged: c.busy ? null : (v) => setState(() => _demo = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Source allows export, print & offline download'),
                    subtitle: const Text('Uncheck if licensing prohibits PDF or offline caching'),
                    value: _exportAllowed,
                    onChanged: c.busy ? null : (v) => setState(() => _exportAllowed = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 3: Components
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'STEP 3 · FORMULATION',
                    title: 'Components (in mixing order)',
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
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
                              TechTag(label: 'STEP ${i + 1}'),
                              const Spacer(),
                              if (_rows.length > 1)
                                IconButton(
                                  tooltip: 'Remove component',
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
                          const SizedBox(height: 8),
                          IndustrialTextField(
                            controller: _rows[i].name,
                            label: 'Toner / Component name *',
                            textInputAction: TextInputAction.next,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 10),
                          IndustrialTextField(
                            controller: _rows[i].amount,
                            label: 'Amount *',
                            isMonospace: true,
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 10),
                          IndustrialTextField(
                            controller: _rows[i].unit,
                            label: 'Unit (e.g. g, ml) *',
                            isMonospace: true,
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
                  if (c.error != null) ...[
                    const SizedBox(height: 10),
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                  ],
                  const SizedBox(height: 14),
                  OchrePrimaryButton(
                    label: 'Save Formula Draft',
                    icon: Icons.save_outlined,
                    busy: c.busy,
                    operational: true,
                    onPressed: c.busy ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
