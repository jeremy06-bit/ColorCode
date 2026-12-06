import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
      comps.add(FormulaComponentModel(name: r.name.text.trim(), amount: amt, unit: r.unit.text.trim()));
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
        _rows..clear()..add(_Row());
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
      appBar: AppBar(title: const Text('Manage Formula Database')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        StreamBuilder<List<FactoryColorModel>>(
          stream: c.factoryColors,
          builder: (_, s) {
            _colors = s.data ?? [];
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Factory color'),
              value: _colors.any((x) => x.id == _colorId) ? _colorId : null,
              items: [for (final x in _colors) DropdownMenuItem(value: x.id, child: Text(x.label))],
              onChanged: (v) => setState(() { _colorId = v; _variantId = null; }),
            );
          },
        ),
        if (_colorId != null)
          StreamBuilder<List<ColorVariantModel>>(
            stream: c.variants(_colorId!),
            builder: (_, s) {
              _variants = s.data ?? [];
              return DropdownButton<String>(
                isExpanded: true,
                hint: const Text('Variant (optional)'),
                value: _variants.any((x) => x.id == _variantId) ? _variantId : null,
                items: [for (final x in _variants) DropdownMenuItem(value: x.id, child: Text(x.description))],
                onChanged: (v) => setState(() => _variantId = v),
              );
            },
          ),
        StreamBuilder<List<PaintBrandModel>>(
          stream: c.brands,
          builder: (_, s) {
            _brands = s.data ?? [];
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Paint brand'),
              value: _brands.any((x) => x.id == _brandId) ? _brandId : null,
              items: [for (final x in _brands) DropdownMenuItem(value: x.id, child: Text(x.name))],
              onChanged: (v) => setState(() { _brandId = v; _lineId = null; }),
            );
          },
        ),
        if (_brandId != null)
          StreamBuilder<List<ProductLineModel>>(
            stream: c.productLines(_brandId!),
            builder: (_, s) {
              _lines = s.data ?? [];
              return DropdownButton<String>(
                isExpanded: true,
                hint: const Text('Product line'),
                value: _lines.any((x) => x.id == _lineId) ? _lineId : null,
                items: [for (final x in _lines) DropdownMenuItem(value: x.id, child: Text(x.name))],
                onChanged: (v) => setState(() => _lineId = v),
              );
            },
          ),
        TextField(controller: _source, decoration: const InputDecoration(labelText: 'Source (e.g. "Demo data - classroom only")')),
        SwitchListTile(
          title: const Text('Demo data only (not for real mixing)'),
          value: _demo,
          onChanged: (v) => setState(() => _demo = v),
        ),
        SwitchListTile(
          title: const Text('Source allows export, print and offline download'),
          value: _exportAllowed,
          onChanged: (v) => setState(() => _exportAllowed = v),
        ),
        const Divider(),
        Text('Components (in mixing order)', style: Theme.of(context).textTheme.titleMedium),
        for (var i = 0; i < _rows.length; i++)
          Row(children: [
            Expanded(flex: 3, child: TextField(controller: _rows[i].name, decoration: const InputDecoration(labelText: 'Name'))),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: TextField(controller: _rows[i].amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount'))),
            const SizedBox(width: 8),
            Expanded(flex: 1, child: TextField(controller: _rows[i].unit, decoration: const InputDecoration(labelText: 'Unit'))),
            IconButton(
              icon: const Icon(Icons.remove_circle),
              onPressed: _rows.length == 1 ? null : () => setState(() => _rows.removeAt(i)),
            ),
          ]),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add component'),
          onPressed: () => setState(() => _rows.add(_Row())),
        ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        FilledButton(
          onPressed: c.busy ? null : _save,
          child: const Text('Save draft'),
        ),
      ]),
    );
  }
}