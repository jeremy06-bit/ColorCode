import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../color_search/models/vehicle_model.dart';
import '../controllers/administration_controller.dart';

class ManageVehicleRecordsView extends StatefulWidget {
  const ManageVehicleRecordsView({super.key});
  @override
  State<ManageVehicleRecordsView> createState() => _ManageVehicleRecordsViewState();
}

class _ManageVehicleRecordsViewState extends State<ManageVehicleRecordsView> {
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _market = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Vehicle Records')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _make, decoration: const InputDecoration(labelText: 'Make (e.g. Toyota)')),
        TextField(controller: _model, decoration: const InputDecoration(labelText: 'Model (e.g. Vios)')),
        TextField(controller: _year, decoration: const InputDecoration(labelText: 'Year (e.g. 2020)')),
        TextField(controller: _market, decoration: const InputDecoration(labelText: 'Market (optional, e.g. PH)')),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: c.busy ? null : () async {
            if (_make.text.trim().isEmpty || _model.text.trim().isEmpty || _year.text.trim().isEmpty) return;
            final ok = await c.addVehicle(
                _make.text.trim(), _model.text.trim(), _year.text.trim(), _market.text.trim());
            if (ok) {
              _make.clear(); _model.clear(); _year.clear(); _market.clear();
            }
          },
          child: const Text('Add vehicle'),
        ),
        const Divider(height: 32),
        StreamBuilder<List<VehicleModel>>(
          stream: c.vehicles,
          builder: (_, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final items = snap.data!;
            if (items.isEmpty) return const Text('No vehicles yet.');
            return Column(children: [
              for (final v in items)
                ListTile(
                  title: Text(v.label),
                  subtitle: v.market.isEmpty ? null : Text(v.market),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => c.deleteVehicle(v.id),
                  ),
                ),
            ]);
          },
        ),
      ]),
    );
  }
}