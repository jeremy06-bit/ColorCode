import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../color_search/models/color_variant_model.dart';
import '../../color_search/models/factory_color_model.dart';
import '../../color_search/models/vehicle_model.dart';
import '../controllers/administration_controller.dart';

class ManageColorVariantsView extends StatefulWidget {
  const ManageColorVariantsView({super.key});
  @override
  State<ManageColorVariantsView> createState() => _ManageColorVariantsViewState();
}

class _ManageColorVariantsViewState extends State<ManageColorVariantsView> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  String? _vehicleId;
  String? _colorId;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Color Variants')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('1. Add a factory color', style: Theme.of(context).textTheme.titleMedium),
        TextField(controller: _code, decoration: const InputDecoration(labelText: 'Factory color code (e.g. 040)')),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Color name (e.g. Super White)')),
        StreamBuilder<List<VehicleModel>>(
          stream: c.vehicles,
          builder: (_, s) {
            final list = s.data ?? [];
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Vehicle (optional)'),
              value: list.any((v) => v.id == _vehicleId) ? _vehicleId : null,
              items: [for (final v in list) DropdownMenuItem(value: v.id, child: Text(v.label))],
              onChanged: (v) => setState(() => _vehicleId = v),
            );
          },
        ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        FilledButton(
          onPressed: c.busy ? null : () async {
            if (_code.text.trim().isEmpty || _name.text.trim().isEmpty) return;
            final ok = await c.addFactoryColor(_code.text.trim(), _name.text.trim(),
                vehicleId: _vehicleId);
            if (ok) { _code.clear(); _name.clear(); }
          },
          child: const Text('Add factory color'),
        ),
        const Divider(height: 32),
        Text('2. Add a variant to a color', style: Theme.of(context).textTheme.titleMedium),
        StreamBuilder<List<FactoryColorModel>>(
          stream: c.factoryColors,
          builder: (_, s) {
            final list = s.data ?? [];
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Select factory color'),
              value: list.any((x) => x.id == _colorId) ? _colorId : null,
              items: [for (final x in list) DropdownMenuItem(value: x.id, child: Text(x.label))],
              onChanged: (v) => setState(() => _colorId = v),
            );
          },
        ),
        if (_colorId != null) ...[
          TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Variant description (e.g. Slightly yellow)')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo),
            label: Text(c.pickedSwatch == null ? 'Add swatch photo (optional)' : c.pickedSwatch!.name),
            onPressed: () => c.pickSwatch(),
          ),
          FilledButton(
            onPressed: c.busy ? null : () async {
              if (_desc.text.trim().isEmpty) return;
              final ok = await c.addVariant(_colorId!, _desc.text.trim());
              if (ok) _desc.clear();
            },
            child: c.busy ? const CircularProgressIndicator() : const Text('Add variant'),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<ColorVariantModel>>(
            stream: c.variants(_colorId!),
            builder: (_, s) {
              final items = s.data ?? [];
              if (items.isEmpty) return const Text('No variants for this color yet.');
              return Column(children: [
                for (final v in items)
                  ListTile(
                    leading: v.swatchUrl == null
                        ? const Icon(Icons.palette)
                        : Image.network(v.swatchUrl!, width: 40, height: 40, fit: BoxFit.cover),
                    title: Text(v.description),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => c.deleteVariant(v.id),
                    ),
                  ),
              ]);
            },
          ),
        ],
      ]),
    );
  }
}