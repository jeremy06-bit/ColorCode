import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/administration_controller.dart';

class VerifyFormulaInformationView extends StatelessWidget {
  const VerifyFormulaInformationView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    final adminUid = context.read<AccountAccessController>().user!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Formula Information')),
      body: Column(children: [
        if (c.error != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(c.error!, style: const TextStyle(color: Colors.red)),
          ),
        Expanded(
          child: StreamBuilder<List<PaintFormulaModel>>(
            stream: c.formulas,
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final items = snap.data!;
              if (items.isEmpty) return const Center(child: Text('No formulas yet.'));
              return ListView(children: [
                for (final f in items)
                  Card(
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${f.colorCode} · ${f.brandName} ${f.productLineName}',
                            style: Theme.of(context).textTheme.titleMedium),
                        if (f.variantName.isNotEmpty) Text('Variant: ${f.variantName}'),
                        Text('Source: ${f.source}${f.isDemo ? "  (DEMO)" : ""}'),
                        const SizedBox(height: 4),
                        for (final comp in f.components)
                          Text('• ${comp.name}: ${comp.amount} ${comp.unit}'),
                        const SizedBox(height: 8),
                        Row(children: [
                          Chip(label: Text(f.status.toUpperCase())),
                          const Spacer(),
                          if (f.status == 'draft')
                            FilledButton(
                              onPressed: c.busy ? null : () => c.verifyFormula(f.id, adminUid),
                              child: const Text('Verify'),
                            ),
                          if (f.status == 'verified')
                            FilledButton(
                              onPressed: c.busy ? null : () => c.publishFormula(f.id),
                              child: const Text('Publish'),
                            ),
                          if (f.status != 'published')
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: c.busy ? null : () => c.deleteFormula(f.id),
                            ),
                        ]),
                      ]),
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}