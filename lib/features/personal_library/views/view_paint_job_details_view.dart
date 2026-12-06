import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';

class ViewPaintJobDetailsView extends StatefulWidget {
  const ViewPaintJobDetailsView({super.key, required this.jobId});
  final String jobId;
  @override
  State<ViewPaintJobDetailsView> createState() => _ViewPaintJobDetailsViewState();
}

class _ViewPaintJobDetailsViewState extends State<ViewPaintJobDetailsView> {
  late final Future<PaintJobModel?> _future =
      context.read<PersonalLibraryController>().getJob(widget.jobId);

  String _n(num v) => PaintCalculationMixingService.format(v.toDouble());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paint Job')),
      body: FutureBuilder<PaintJobModel?>(
        future: _future,
        builder: (_, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) return Center(child: Text('${s.error}'));
          final j = s.data;
          if (j == null) return const Center(child: Text('Paint job not found.'));

          return ListView(padding: const EdgeInsets.all(16), children: [
            if (j.isDemo)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.amber.shade100,
                child: const Text('DEMO DATA ONLY. Not for real paint mixing.',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 8),
            Text(j.title.isEmpty ? 'Paint job' : j.title,
                style: Theme.of(context).textTheme.titleLarge),
            Text('${j.isMixing ? "Mixing session" : "Manual job"} · ${j.dateLabel}'),
            const Text('Status: saved to your account'),
            if (j.vehicle.isNotEmpty) Text('Vehicle: ${j.vehicle}'),
            if (j.variantName.isNotEmpty) Text('Variant: ${j.variantName}'),
            if (j.isMixing) ...[
              Text('Formula version ${j.formulaVersion} · Source: ${j.source}'),
              Text('Batch: ${_n(j.baseAmount)} ${j.baseUnit}'),
              const Divider(height: 32),
              Text('Mixing record (original quantities)',
                  style: Theme.of(context).textTheme.titleMedium),
              for (var i = 0; i < j.steps.length; i++)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                  title: Text('${j.steps[i]['name']}'),
                  subtitle: Text('Target ${_n(j.steps[i]['cumulative'] ?? 0)} ${j.steps[i]['unit']}'),
                  trailing: Text('${_n(j.steps[i]['amount'] ?? 0)} ${j.steps[i]['unit']}'),
                ),
            ] else if (j.quantityText.isNotEmpty)
              Text('Quantity used: ${j.quantityText}'),
            if (j.notes.isNotEmpty) ...[
              const Divider(height: 32),
              Text('Notes', style: Theme.of(context).textTheme.titleMedium),
              Text(j.notes),
            ],
            if (j.beforePhotoUrl != null || j.afterPhotoUrl != null) ...[
              const Divider(height: 32),
              Text('Photos', style: Theme.of(context).textTheme.titleMedium),
              if (j.beforePhotoUrl != null) ...[
                const Text('Before'),
                Image.network(j.beforePhotoUrl!, height: 180),
              ],
              if (j.afterPhotoUrl != null) ...[
                const Text('After'),
                Image.network(j.afterPhotoUrl!, height: 180),
              ],
            ],
          ]);
        },
      ),
    );
  }
}