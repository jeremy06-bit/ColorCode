import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class QuantityCalculatorView extends StatefulWidget {
  const QuantityCalculatorView({super.key, this.formulaId = '', this.preloaded = false});
  final String formulaId;
  final bool preloaded; // true when the formula came from an offline download
  @override
  State<QuantityCalculatorView> createState() => _QuantityCalculatorViewState();
}

class _QuantityCalculatorViewState extends State<QuantityCalculatorView> {
  static const _units = ['g', 'kg', 'ml', 'l'];
  final _amount = TextEditingController();
  String _unit = 'g';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final c = context.read<PaintCalculationMixingController>();
      if (!widget.preloaded) await c.prepare(widget.formulaId);
      final u = c.defaultUnit;
      if (mounted && u != null && _units.contains(u)) setState(() => _unit = u);
    });
  }

  Future<void> _show(Future<String?> action) async {
    final err = await action;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();
    final f = c.formula;
    return Scaffold(
      appBar: AppBar(title: const Text('Calculate Paint')),
      body: c.loading
          ? const Center(child: CircularProgressIndicator())
          : f == null
              ? Center(child: Text(c.error ?? 'Formula not loaded.'))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  if (f.isDemo)
                    Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.amber.shade100,
                      child: const Text('DEMO DATA ONLY. Not for real paint mixing.',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(height: 8),
                  Text('${f.colorCode} · ${f.brandName} ${f.productLineName}',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('Version ${f.version} · Source: ${f.source}'),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Base paint amount'),
                        onSubmitted: (_) => c.calculate(_amount.text, _unit),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _unit,
                      items: [for (final u in _units) DropdownMenuItem(value: u, child: Text(u))],
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => c.calculate(_amount.text, _unit),
                    child: const Text('Calculate quantities'),
                  ),
                  if (c.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(c.error!, style: const TextStyle(color: Colors.red)),
                    ),
                  if (c.hasPlan) ...[
                    const Divider(height: 32),
                    Text('Scaled quantities', style: Theme.of(context).textTheme.titleMedium),
                    for (var i = 0; i < c.steps.length; i++)
                      ListTile(
                        leading: CircleAvatar(child: Text('${i + 1}')),
                        title: Text(c.steps[i].name),
                        subtitle: c.steps[i].isAdditive
                            ? const Text('Ratio from the product line\'s technical data')
                            : null,
                        trailing: Text(
                          '${PaintCalculationMixingService.format(c.steps[i].amount)} ${c.steps[i].unit}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    if (c.blockReason != null)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(8),
                        color: Colors.red.shade50,
                        child: Text(c.blockReason!, style: const TextStyle(color: Colors.red)),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start mixing guide'),
                      onPressed: c.canStartGuide ? () => context.push('/mixing-guide') : null,
                    ),
                    if (f.exportAllowed) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Export batch PDF'),
                            onPressed: () => _show(c.exportBatch()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.print),
                            label: const Text('Print batch'),
                            onPressed: () => _show(c.printBatch()),
                          ),
                        ),
                      ]),
                    ],
                  ],
                ]),
    );
  }
}