import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/color_search_controller.dart';
import '../models/color_variant_model.dart';
import '../models/factory_color_model.dart';

class ColorVariantFinderView extends StatelessWidget {
  const ColorVariantFinderView({super.key, required this.colorId});
  final String colorId;

  @override
  Widget build(BuildContext context) {
    final c = context.read<ColorSearchController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Color Variant Finder')),
      body: FutureBuilder<FactoryColorModel?>(
        future: c.getColor(colorId),
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final color = snap.data;
          if (color == null) return const Center(child: Text('Color not found.'));
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(color.label, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            const Text(
              'Swatches are references only. Lighting and paint condition affect appearance, '
              'so a spray-out test may still be needed.',
              style: TextStyle(fontSize: 12),
            ),
            const Divider(height: 32),
            Text('Recorded variants', style: Theme.of(context).textTheme.titleMedium),
            StreamBuilder<List<ColorVariantModel>>(
              stream: c.variants(colorId),
              builder: (_, s) {
                final items = s.data ?? [];
                if (items.isEmpty) return const Text('No variants recorded.');
                return Column(children: [
                  for (final v in items)
                    ListTile(
                      leading: v.swatchUrl == null
                          ? const Icon(Icons.palette_outlined)
                          : Image.network(v.swatchUrl!, width: 48, height: 48, fit: BoxFit.cover),
                      title: Text(v.description),
                    ),
                ]);
              },
            ),
            const Divider(height: 32),
            Text('Published formulas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.format_color_fill),
                label: const Text('Choose paint brand & product line'),
                onPressed: () => context.push('/color/$colorId/select'),
              ),
            StreamBuilder<List<PaintFormulaModel>>(
              stream: c.publishedFormulas(colorId),
              builder: (_, s) {
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final items = s.data!;
                if (items.isEmpty) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('No published formula for this color yet.'),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => context.push('/request-formula'),
                      child: const Text('Request a formula'),
                    ),
                  ]);
                }
                return Column(children: [
                  for (final f in items)
                    ListTile(
                      title: Text('${f.brandName} ${f.productLineName}'),
                      subtitle: Text(
                        '${f.variantName.isEmpty ? "No variant" : f.variantName}'
                        ' · Source: ${f.source}${f.isDemo ? " (DEMO)" : ""}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/formula/${f.id}'),
                    ),
                ]);
              },
            ),
          ]);
        },
      ),
    );
  }
}