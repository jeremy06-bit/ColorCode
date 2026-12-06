import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../formula_code_guide/models/paint_brand_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../controllers/administration_controller.dart';

class ManagePaintBrandsView extends StatefulWidget {
  const ManagePaintBrandsView({super.key});
  @override
  State<ManagePaintBrandsView> createState() => _ManagePaintBrandsViewState();
}

class _ManagePaintBrandsViewState extends State<ManagePaintBrandsView> {
  final _brand = TextEditingController();
  final _line = TextEditingController();
  final _reducer = TextEditingController();
  final _hardener = TextEditingController();
  final _tds = TextEditingController();
  String? _brandId;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Paint Brands')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('1. Brands', style: Theme.of(context).textTheme.titleMedium),
        Row(children: [
          Expanded(child: TextField(controller: _brand, decoration: const InputDecoration(labelText: 'Brand name'))),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () async {
              if (_brand.text.trim().isEmpty) return;
              if (await c.addBrand(_brand.text.trim())) _brand.clear();
            },
            child: const Text('Add'),
          ),
        ]),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        StreamBuilder<List<PaintBrandModel>>(
          stream: c.brands,
          builder: (_, snap) {
            final items = snap.data ?? [];
            return Column(children: [
              for (final b in items)
                ListTile(
                  title: Text(b.name),
                  trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => c.deleteBrand(b.id)),
                ),
            ]);
          },
        ),
        const Divider(height: 32),
        Text('2. Product lines', style: Theme.of(context).textTheme.titleMedium),
        const Text('Reducer and hardener ratios = parts per 1 part of paint, copied from the brand\'s technical data sheet.',
            style: TextStyle(fontSize: 12)),
        StreamBuilder<List<PaintBrandModel>>(
          stream: c.brands,
          builder: (_, s) {
            final list = s.data ?? [];
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Select brand'),
              value: list.any((b) => b.id == _brandId) ? _brandId : null,
              items: [for (final b in list) DropdownMenuItem(value: b.id, child: Text(b.name))],
              onChanged: (v) => setState(() => _brandId = v),
            );
          },
        ),
        if (_brandId != null) ...[
          TextField(controller: _line, decoration: const InputDecoration(labelText: 'Product line name')),
          TextField(controller: _reducer, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reducer ratio (e.g. 0.5)')),
          TextField(controller: _hardener, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Hardener ratio (e.g. 0.25)')),
          TextField(controller: _tds, decoration: const InputDecoration(labelText: 'TDS source (optional)')),
          FilledButton(
            onPressed: c.busy ? null : () async {
              final r = double.tryParse(_reducer.text.trim());
              final h = double.tryParse(_hardener.text.trim());
              if (_line.text.trim().isEmpty || r == null || h == null) return;
              final ok = await c.addProductLine(_brandId!, _line.text.trim(),
                  reducerRatio: r, hardenerRatio: h, tdsSource: _tds.text.trim());
              if (ok) { _line.clear(); _reducer.clear(); _hardener.clear(); _tds.clear(); }
            },
            child: const Text('Add product line'),
          ),
          StreamBuilder<List<ProductLineModel>>(
            stream: c.productLines(_brandId!),
            builder: (_, s) {
              final items = s.data ?? [];
              return Column(children: [
                for (final p in items)
                  ListTile(
                    title: Text(p.name),
                    subtitle: Text('Reducer ${p.reducerRatio} · Hardener ${p.hardenerRatio}'),
                    trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => c.deleteProductLine(p.id)),
                  ),
              ]);
            },
          ),
        ],
      ]),
    );
  }
}