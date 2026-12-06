import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
      appBar: AppBar(title: const Text('Select Formula')),
      body: StreamBuilder<List<PaintFormulaModel>>(
        stream: c.publishedFormulas(widget.colorId),
        builder: (_, snap) {
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          if (all.isEmpty) {
            return const Center(child: Text('No published formulas for this color yet.'));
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

          return ListView(padding: const EdgeInsets.all(16), children: [
            const Text(
              'Formulas and mixing ratios can differ between paint brands and product lines. '
              'Choose the system you will actually use.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Color variant'),
              value: variants.containsKey(_variant) ? _variant : null,
              items: [
                for (final e in variants.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() { _variant = v; _brand = null; _line = null; }),
            ),
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Paint brand'),
              value: brands.containsKey(_brand) ? _brand : null,
              items: [
                for (final e in brands.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: _variant == null ? null : (v) => setState(() { _brand = v; _line = null; }),
            ),
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Product line'),
              value: lines.containsKey(_line) ? _line : null,
              items: [
                for (final e in lines.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: _brand == null ? null : (v) => setState(() => _line = v),
            ),
            const SizedBox(height: 16),
            if (match != null)
              Card(
                child: ListTile(
                  title: Text('${match.brandName} ${match.productLineName}'),
                  subtitle: Text(
                    'Version ${match.version} · Source: ${match.source}'
                    '${match.isDemo ? " (DEMO)" : ""}',
                  ),
                  trailing: FilledButton(
                    onPressed: () => context.push('/formula/${match!.id}'),
                    child: const Text('View formula'),
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}