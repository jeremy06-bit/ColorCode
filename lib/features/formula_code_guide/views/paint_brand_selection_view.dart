import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../../core/widgets/status_chip.dart';
import '../controllers/formula_code_guide_controller.dart';
import '../models/paint_formula_model.dart';

class PaintBrandSelectionView extends StatefulWidget {
  const PaintBrandSelectionView({super.key, required this.colorId});
  final String colorId;
  @override
  State<PaintBrandSelectionView> createState() => _PaintBrandSelectionViewState();
}

class _PaintBrandSelectionViewState extends State<PaintBrandSelectionView> {
  static const _none = '_none'; // key for formulas that have no variant
  String? _variant, _brand, _line;

  String _variantKey(PaintFormulaModel f) => f.variantId.isEmpty ? _none : f.variantId;

  @override
  Widget build(BuildContext context) {
    final c = context.read<FormulaCodeGuideController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Select Paint System',
        subtitle: 'VARIANT · BRAND · PRODUCT LINE',
      ),
      body: StreamBuilder<List<PaintFormulaModel>>(
        stream: c.publishedFormulas(widget.colorId),
        builder: (_, snap) {
          if (snap.hasError) return ErrorStateView(message: '${snap.error}');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          if (all.isEmpty) {
            return EmptyStateView(
              icon: Icons.format_color_fill,
              title: 'No published formulas yet',
              subtitle: 'No paint brands have a published formula for this color yet.',
              actionLabel: 'Request a formula',
              onAction: () => context.push('/request-formula'),
            );
          }

          // Step 1: variants that exist
          final variants = <String, String>{
            for (final f in all)
              _variantKey(f): f.variantName.isEmpty ? 'Standard (no variant)' : f.variantName,
          };

          // Step 2: brands that exist for the chosen variant
          final List<PaintFormulaModel> byVariant =
              _variant == null ? [] : all.where((f) => _variantKey(f) == _variant).toList();
          final brands = <String, String>{for (final f in byVariant) f.brandId: f.brandName};

          // Step 3: product lines that exist for the chosen brand
          final List<PaintFormulaModel> byBrand =
              _brand == null ? [] : byVariant.where((f) => f.brandId == _brand).toList();
          final lines = <String, String>{
            for (final f in byBrand) f.productLineId: f.productLineName,
          };

          // Final match (highest published version wins)
          PaintFormulaModel? match;
          if (_line != null) {
            final found = byBrand.where((f) => f.productLineId == _line).toList()
              ..sort((a, b) => b.version.compareTo(a.version));
            if (found.isNotEmpty) match = found.first;
          }

          return ResponsivePageBody(
            maxWidth: 680,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const InlineFeedbackBanner(
                  message:
                      'Formulas and mixing ratios vary between paint brands and product lines. Select the exact paint system on your mixing bank.',
                  tone: FeedbackTone.info,
                ),
                const SizedBox(height: 14),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        overline: '3-STEP SELECTION',
                        title: 'Match your paint system',
                      ),
                      const SizedBox(height: 16),
                      IndustrialDropdown<String>(
                        label: 'Step 1 · Color Variant',
                        hint: 'Select color variant',
                        prefixIcon: Icons.palette_outlined,
                        value: variants.containsKey(_variant) ? _variant : null,
                        items: [
                          for (final e in variants.entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: (v) => setState(() {
                          _variant = v;
                          _brand = null;
                          _line = null;
                        }),
                      ),
                      const SizedBox(height: 14),
                      IndustrialDropdown<String>(
                        label: 'Step 2 · Paint Brand',
                        hint: _variant == null ? 'Select a variant first' : 'Select paint brand',
                        prefixIcon: Icons.factory_outlined,
                        value: brands.containsKey(_brand) ? _brand : null,
                        items: [
                          for (final e in brands.entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: _variant == null
                            ? null
                            : (v) => setState(() {
                                  _brand = v;
                                  _line = null;
                                }),
                      ),
                      const SizedBox(height: 14),
                      IndustrialDropdown<String>(
                        label: 'Step 3 · Product Line',
                        hint: _brand == null ? 'Select a brand first' : 'Select product line',
                        prefixIcon: Icons.layers_outlined,
                        value: lines.containsKey(_line) ? _line : null,
                        items: [
                          for (final e in lines.entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: _brand == null ? null : (v) => setState(() => _line = v),
                      ),
                    ],
                  ),
                ),
                if (match != null) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.petrolDeep,
                      borderRadius: AppSpacing.cardBorderRadius,
                      border: Border.all(color: AppColors.ochreAccent, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ColorCodeBadge(code: match.colorCode),
                            TechTag(
                              label: 'v${match.version}',
                              backgroundColor: AppColors.petrolPrimary,
                              foregroundColor: AppColors.pureWhite,
                            ),
                            if (match.isDemo) const StatusChip(status: 'demo'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${match.brandName} ${match.productLineName}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.pureWhite,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Source: ${match.source}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.darkInkSecondary,
                              ),
                        ),
                        const SizedBox(height: 16),
                        OchrePrimaryButton(
                          label: 'View Formula Sheet (v${match.version})',
                          icon: Icons.description_outlined,
                          operational: true,
                          onPressed: () => context.push('/formula/${match!.id}'),
                        ),
                      ],
                    ),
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
