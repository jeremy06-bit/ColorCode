import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class CompleteMixingSessionView extends StatelessWidget {
  const CompleteMixingSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();
    final f = c.formula;

    if (f == null || !c.allConfirmed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review and Save')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Confirm every mixing step before saving.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => context.go('/home'), child: const Text('Back to dashboard')),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Review and Save')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${f.colorCode} · ${f.brandName} ${f.productLineName}',
            style: Theme.of(context).textTheme.titleMedium),
        Text('Version ${f.version} · Batch: '
            '${PaintCalculationMixingService.format(c.baseAmount)} ${c.baseUnit}'),
        const Divider(height: 24),
        for (final s in c.steps)
          ListTile(
            dense: true,
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: Text(s.name),
            trailing: Text('${PaintCalculationMixingService.format(s.amount)} ${s.unit}'),
          ),
        const SizedBox(height: 12),
        TextField(
          maxLines: 3,
          decoration: const InputDecoration(
              labelText: 'Mixing notes (optional)', border: OutlineInputBorder()),
          onChanged: c.setNotes,
        ),
        if (c.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(c.error!, style: const TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: (c.busy || c.saved)
              ? null
              : () async {
                  final uid = context.read<AccountAccessController>().user!.uid;
                  final ok = await c.saveSession(uid);
                  if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(c.savedOffline
                            ? 'No connection: saved on this device. It will sync when you are online.'
                            : 'Mixing session saved.')));
                    context.go('/home');
                  }
                },
          child: c.busy
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Complete and save session'),
        ),
      ]),
    );
  }
}