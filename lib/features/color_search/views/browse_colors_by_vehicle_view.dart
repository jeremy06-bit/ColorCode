import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/color_search_controller.dart';

class BrowseColorsByVehicleView extends StatefulWidget {
  const BrowseColorsByVehicleView({super.key});
  @override
  State<BrowseColorsByVehicleView> createState() => _BrowseColorsByVehicleViewState();
}

class _BrowseColorsByVehicleViewState extends State<BrowseColorsByVehicleView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<ColorSearchController>().loadVehicles());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Browse Colors by Vehicle')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Make'),
          value: c.make,
          items: [for (final m in c.makes) DropdownMenuItem(value: m, child: Text(m))],
          onChanged: c.selectMake,
        ),
        DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Model'),
          value: c.model,
          items: [for (final m in c.models) DropdownMenuItem(value: m, child: Text(m))],
          onChanged: c.make == null ? null : c.selectModel,
        ),
        DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Year'),
          value: c.year,
          items: [for (final y in c.years) DropdownMenuItem(value: y, child: Text(y))],
          onChanged: c.model == null ? null : c.selectYear,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: (c.busy || c.year == null) ? null : c.browseColors,
          child: const Text('Browse colors'),
        ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        const Divider(height: 32),
        if (c.busy) const Center(child: CircularProgressIndicator()),
        if (!c.busy && c.vehicleSearched && c.vehicleResults.isEmpty)
          const Text('No colors recorded for this vehicle yet.'),
        for (final color in c.vehicleResults)
          ListTile(
            leading: const Icon(Icons.palette),
            title: Text(color.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/color/${color.id}'),
          ),
      ]),
    );
  }
}