import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../formula_code_guide/models/formula_component_model.dart';
import '../controllers/personal_library_controller.dart';
import '../models/custom_formula_model.dart';

class _Row {
  final name = TextEditingController();
  final amount = TextEditingController();
}

class SaveCustomFormulaView extends StatefulWidget {
  const SaveCustomFormulaView({super.key});
  @override
  State<SaveCustomFormulaView> createState() => _SaveCustomFormulaViewState();
}

class _SaveCustomFormulaViewState extends State<SaveCustomFormulaView> {
  static const _units = ['g', 'kg', 'ml', 'l'];
  final _colorName = TextEditingController();
  final _rows = <_Row>[_Row()];
  String _unit = 'g';
  late final _stream = context.read<PersonalLibraryController>().customFormulas;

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
      setState(() {
        _colorName.clear();
        _rows..clear()..add(_Row());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PersonalLibraryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Formulas')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Create personal formula', style: Theme.of(context).textTheme.titleMedium),
        TextField(controller: _colorName, decoration: const InputDecoration(labelText: 'Color name')),
        const SizedBox(height: 8),
        Row(children: [
          const Text('Unit:'),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: _unit,
            items: [for (final u in _units) DropdownMenuItem(value: u, child: Text(u))],
            onChanged: (v) => setState(() => _unit = v!),
          ),
        ]),
        for (var i = 0; i < _rows.length; i++)
          Row(children: [
            Expanded(flex: 3, child: TextField(controller: _rows[i].name, decoration: const InputDecoration(labelText: 'Component'))),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: TextField(controller: _rows[i].amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Amount ($_unit)'))),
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
        OutlinedButton.icon(
          icon: const Icon(Icons.photo),
          label: const Text('Add reference photo (optional)'),
          onPressed: () => c.pickCustomPhoto(),
        ),
        if (c.customPhoto != null)
          FutureBuilder<Uint8List>(
            future: c.customPhoto!.readAsBytes(),
            builder: (_, s) => s.hasData
                ? Image.memory(s.data!, height: 100)
                : const CircularProgressIndicator(),
          ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: c.busy ? null : _save,
          child: c.busy
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save personal formula'),
        ),
        const Divider(height: 32),
        Text('My custom formulas', style: Theme.of(context).textTheme.titleMedium),
        StreamBuilder<List<CustomFormulaModel>>(
          stream: _stream,
          builder: (_, s) {
            if (s.hasError) return Text('${s.error}', style: const TextStyle(color: Colors.red));
            final items = s.data ?? [];
            if (items.isEmpty) return const Text('None yet.');
            return Column(children: [
              for (final f in items)
                ExpansionTile(
                  leading: f.photoUrl == null
                      ? const Icon(Icons.science_outlined)
                      : Image.network(f.photoUrl!, width: 40, height: 40, fit: BoxFit.cover),
                  title: Text(f.colorName),
                  subtitle: Text('${f.components.length} components · ${f.unit}'),
                  children: [
                    for (final comp in f.components)
                      ListTile(
                        dense: true,
                        title: Text(comp.name),
                        trailing: Text('${comp.amount} ${comp.unit}'),
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                      onPressed: () => c.deleteCustom(f.id),
                    ),
                  ],
                ),
            ]);
          },
        ),
      ]),
    );
  }
}