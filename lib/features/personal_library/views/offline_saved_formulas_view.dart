import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../paint_calculation_mixing/controllers/paint_calculation_mixing_controller.dart';
import '../controllers/personal_library_controller.dart';
import '../models/offline_formula_model.dart';

class OfflineSavedFormulasView extends StatefulWidget {
  const OfflineSavedFormulasView({super.key});
  @override
  State<OfflineSavedFormulasView> createState() => _OfflineSavedFormulasViewState();
}

class _OfflineSavedFormulasViewState extends State<OfflineSavedFormulasView> {
  bool _loading = true;
  bool _enabled = false;
  bool _syncing = false;
  int _pending = 0;
  String? _message;
  List<OfflineFormulaModel> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = context.read<PersonalLibraryController>();
    final enabled = await c.offlineEnabled();
    final items = await c.offlineFormulas();
    final pending = await c.pendingCount();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _items = items;
      _pending = pending;
      _loading = false;
    });
  }

  Future<void> _toggle(bool v) async {
    await context.read<PersonalLibraryController>().setOfflineEnabled(v);
    await _load();
  }

  Future<void> _sync() async {
    setState(() {
      _syncing = true;
      _message = null;
    });
    final msg = await context.read<PersonalLibraryController>().syncOfflineRecords();
    await _load();
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _message = msg;
    });
  }

  Future<void> _open(OfflineFormulaModel item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _OfflineFormulaPage(item: item)),
    );
    await _load(); // the user may have removed it
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Formulas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              SwitchListTile(
                title: const Text('Allow offline access on this device'),
                subtitle: const Text(
                    'Downloaded formulas are stored in this browser or device and expire after 24 hours.'),
                value: _enabled,
                onChanged: _toggle,
              ),
              const Divider(),
              Text('Downloaded formulas', style: Theme.of(context).textTheme.titleMedium),
              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('None. Open a formula and tap "Download for offline use".'),
                ),
              for (final item in _items)
                ListTile(
                  leading: const Icon(Icons.download_done),
                  title: Text(
                      '${item.formula.colorCode} · ${item.formula.brandName} ${item.formula.productLineName}'),
                  subtitle: Text(
                      '${item.formula.variantName.isEmpty ? "No variant" : item.formula.variantName}'
                      ' · v${item.formula.version} · ${item.remainingLabel}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(item),
                ),
              const Divider(height: 32),
              Text('Records waiting to synchronize', style: Theme.of(context).textTheme.titleMedium),
              Text(_pending == 0
                  ? 'Nothing waiting.'
                  : '$_pending record(s) saved on this device only.'),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.sync),
                label: const Text('Synchronize offline records'),
                onPressed: _syncing ? null : _sync,
              ),
              if (_syncing) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
              if (_message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!)),
            ]),
    );
  }
}

class _OfflineFormulaPage extends StatelessWidget {
  const _OfflineFormulaPage({required this.item});
  final OfflineFormulaModel item;

  @override
  Widget build(BuildContext context) {
    final f = item.formula;
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Formula')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (f.isDemo)
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.amber.shade100,
            child: const Text('DEMO DATA ONLY. Not for real paint mixing.',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        const SizedBox(height: 8),
        Text('${f.colorCode} · ${f.brandName} ${f.productLineName}',
            style: Theme.of(context).textTheme.titleLarge),
        if (f.variantName.isNotEmpty) Text('Variant: ${f.variantName}'),
        Text('Version ${f.version} · Source: ${f.source}'),
        Text('Offline copy: ${item.remainingLabel}'),
        const Divider(height: 32),
        for (var i = 0; i < f.components.length; i++)
          ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(f.components[i].name),
            trailing: Text('${f.components[i].amount} ${f.components[i].unit}'),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.calculate),
          label: const Text('Calculate paint'),
          onPressed: item.remaining.isNegative
              ? null
              : () {
                  context.read<PaintCalculationMixingController>().useLoaded(f, item.productLine);
                  context.push('/calculate-offline');
                },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.delete),
          label: const Text('Remove download'),
          onPressed: () async {
            await context.read<PersonalLibraryController>().removeOfflineFormula(f.id);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ]),
    );
  }
}