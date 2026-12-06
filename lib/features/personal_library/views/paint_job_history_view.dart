import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';

class PaintJobHistoryView extends StatefulWidget {
  const PaintJobHistoryView({super.key});
  @override
  State<PaintJobHistoryView> createState() => _PaintJobHistoryViewState();
}

class _PaintJobHistoryViewState extends State<PaintJobHistoryView> {
  late final _stream = context.read<PersonalLibraryController>().jobs();
  String _filter = 'all'; // all | mixing | manual

  void _openSheet() {
    context.read<PersonalLibraryController>().clearJobPhotos();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RecordJobSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paint Job History')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Record paint job'),
        onPressed: _openSheet,
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(spacing: 8, children: [
            for (final f in const ['all', 'mixing', 'manual'])
              ChoiceChip(
                label: Text(f[0].toUpperCase() + f.substring(1)),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
          ]),
        ),
        Expanded(
          child: StreamBuilder<List<PaintJobModel>>(
            stream: _stream,
            builder: (_, s) {
              if (s.hasError) return Center(child: Text('${s.error}'));
              if (!s.hasData) return const Center(child: CircularProgressIndicator());
              final items = s.data!.where((j) => _filter == 'all' || j.type == _filter).toList();
              if (items.isEmpty) return const Center(child: Text('No paint jobs here yet.'));
              return ListView(children: [
                for (final j in items)
                  ListTile(
                    leading: Icon(j.isMixing ? Icons.science : Icons.format_paint),
                    title: Text(j.title.isEmpty ? 'Paint job' : j.title),
                    subtitle: Text(
                      '${j.isMixing ? "Mixing session" : "Manual job"} · ${j.dateLabel}'
                      '${j.vehicle.isEmpty ? "" : "\n${j.vehicle}"}',
                    ),
                    isThreeLine: j.vehicle.isNotEmpty,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/jobs/${j.id}'),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _RecordJobSheet extends StatefulWidget {
  const _RecordJobSheet();
  @override
  State<_RecordJobSheet> createState() => _RecordJobSheetState();
}

class _RecordJobSheetState extends State<_RecordJobSheet> {
  final _vehicle = TextEditingController();
  final _code = TextEditingController();
  final _brand = TextEditingController();
  final _line = TextEditingController();
  final _qty = TextEditingController();
  final _notes = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PersonalLibraryController>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Record paint job', style: Theme.of(context).textTheme.titleMedium),
          TextField(controller: _vehicle, decoration: const InputDecoration(labelText: 'Vehicle (e.g. Toyota Vios 2020)')),
          TextField(controller: _code, decoration: const InputDecoration(labelText: 'Factory color code')),
          TextField(controller: _brand, decoration: const InputDecoration(labelText: 'Paint brand (optional)')),
          TextField(controller: _line, decoration: const InputDecoration(labelText: 'Product line (optional)')),
          TextField(controller: _qty, decoration: const InputDecoration(labelText: 'Quantity used (e.g. 250 g)')),
          TextField(controller: _notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo),
                label: Text(c.beforePhoto?.name ?? 'Before photo', overflow: TextOverflow.ellipsis),
                onPressed: () => c.pickBefore(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo),
                label: Text(c.afterPhoto?.name ?? 'After photo', overflow: TextOverflow.ellipsis),
                onPressed: () => c.pickAfter(),
              ),
            ),
          ]),
          if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: c.busy
                ? null
                : () async {
                    if (_vehicle.text.trim().isEmpty || _code.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Enter the vehicle and color code.')));
                      return;
                    }
                    final ok = await c.addManualJob(
                      vehicle: _vehicle.text.trim(),
                      colorCode: _code.text.trim().toUpperCase(),
                      brandName: _brand.text.trim(),
                      productLineName: _line.text.trim(),
                      quantityText: _qty.text.trim(),
                      notes: _notes.text.trim(),
                    );
                    if (ok && context.mounted) Navigator.pop(context);
                  },
            child: c.busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save paint job'),
          ),
        ]),
      ),
    );
  }
}