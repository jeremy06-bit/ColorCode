import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/formula_code_guide_controller.dart';
import '../models/code_guide_model.dart';

class ViewCodeLocationGuideView extends StatefulWidget {
  const ViewCodeLocationGuideView({super.key});
  @override
  State<ViewCodeLocationGuideView> createState() => _ViewCodeLocationGuideViewState();
}

class _ViewCodeLocationGuideViewState extends State<ViewCodeLocationGuideView> {
  late final Future<List<CodeGuideModel>> _future =
      context.read<FormulaCodeGuideController>().fetchGuides();
  String? _make;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Code Location Guide')),
      body: FutureBuilder<List<CodeGuideModel>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          final guides = snap.data ?? [];
          if (guides.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No guide has been recorded yet. Check the vehicle owner\'s manual '
                  'or contact the manufacturer.'),
            );
          }
          CodeGuideModel? selected;
          for (final g in guides) {
            if (g.make == _make) selected = g;
          }
          return ListView(padding: const EdgeInsets.all(16), children: [
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Select vehicle make'),
              value: selected?.make,
              items: [for (final g in guides) DropdownMenuItem(value: g.make, child: Text(g.make))],
              onChanged: (v) => setState(() => _make = v),
            ),
            const SizedBox(height: 12),
            if (selected != null) ...[
              Text(selected.location),
              const SizedBox(height: 12),
              if (selected.imageUrl != null && selected.imageUrl!.isNotEmpty)
                Image.network(selected.imageUrl!),
            ],
            const SizedBox(height: 16),
            const Text(
              'Location can vary by model and year. If you cannot find the plate, check the '
              'owner\'s manual or browse colors by vehicle instead.',
              style: TextStyle(fontSize: 12),
            ),
          ]);
        },
      ),
    );
  }
}