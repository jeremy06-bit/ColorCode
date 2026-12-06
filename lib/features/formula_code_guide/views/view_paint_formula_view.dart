import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../personal_library/controllers/personal_library_controller.dart';
import '../controllers/formula_code_guide_controller.dart';
import '../models/paint_formula_model.dart';

class ViewPaintFormulaView extends StatefulWidget {
  const ViewPaintFormulaView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<ViewPaintFormulaView> createState() => _ViewPaintFormulaViewState();
}

class _ViewPaintFormulaViewState extends State<ViewPaintFormulaView> {
  late final Future<PaintFormulaModel?> _future = _load();

  Future<PaintFormulaModel?> _load() async {
    final f = await context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
    if (f != null && mounted) {
      context.read<PersonalLibraryController>().recordRecent(f);
    }
    return f;
  }

  Future<void> _show(Future<String?> action) async {
    final err = await action;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.read<PersonalLibraryController>();
    final guide = context.read<FormulaCodeGuideController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Paint Formula')),
      body: FutureBuilder<PaintFormulaModel?>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          final f = snap.data;
          if (f == null) return const Center(child: Text('Formula not found.'));

          final units = {for (final x in f.components) x.unit};
          final total = f.components.fold<double>(0, (a, b) => a + b.amount);

          return ListView(padding: const EdgeInsets.all(16), children: [
            if (f.isDemo)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.amber.shade100,
                child: const Text(
                  'DEMO DATA ONLY. Not for real paint mixing.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 8),
            Text('${f.colorCode} · ${f.brandName} ${f.productLineName}',
                style: Theme.of(context).textTheme.titleLarge),
            if (f.variantName.isNotEmpty) Text('Variant: ${f.variantName}'),
            Text('Version ${f.version} · Source: ${f.source}'),
            const Divider(height: 32),
            Text('Components (add in this order)', style: Theme.of(context).textTheme.titleMedium),
            for (var i = 0; i < f.components.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(f.components[i].name),
                trailing: Text('${f.components[i].amount} ${f.components[i].unit}'),
              ),
            if (units.length == 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Total: $total ${units.first}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 8),
            const Text(
              'Digital swatches and formulas are references. A spray-out test or professional '
              'color check may still be needed.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.calculate),
              label: const Text('Calculate paint'),
              onPressed: () => context.push('/calculate/${f.id}'),
            ),
            const SizedBox(height: 8),
            if (f.exportAllowed)
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export PDF'),
                    onPressed: () => _show(guide.exportFormula(f)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.print),
                    label: const Text('Print formula'),
                    onPressed: () => _show(guide.printFormula(f)),
                  ),
                ),
              ])
            else
              const Text(
                'Export, print and offline download are not permitted by this formula\'s source.',
                style: TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 8),
            StreamBuilder<bool>(
              stream: lib.isSaved(f.id),
              builder: (_, s) {
                final saved = s.data ?? false;
                return OutlinedButton.icon(
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  label: Text(saved ? 'Saved (tap to remove)' : 'Bookmark formula'),
                  onPressed: () => lib.toggleSaved(f, saved),
                );
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.download_for_offline),
              label: const Text('Download for offline use'),
              onPressed: () async {
                final msg = await lib.downloadForOffline(f);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                }
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.rate_review),
              label: const Text('Give feedback'),
              onPressed: () => context.push('/formula/${f.id}/feedback'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.report_problem),
              label: const Text('Report a formula issue'),
              onPressed: () => context.push('/formula/${f.id}/report'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.location_searching),
              label: const Text('Where is my paint code?'),
              onPressed: () => context.push('/code-guide'),
            ),
          ]);
        },
      ),
    );
  }
}