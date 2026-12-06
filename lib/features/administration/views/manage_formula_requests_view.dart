import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/respond_dialog.dart';
import '../../formula_request_feedback/models/formula_request_model.dart';
import '../controllers/administration_controller.dart';

class ManageFormulaRequestsView extends StatefulWidget {
  const ManageFormulaRequestsView({super.key});
  @override
  State<ManageFormulaRequestsView> createState() => _ManageFormulaRequestsViewState();
}

class _ManageFormulaRequestsViewState extends State<ManageFormulaRequestsView> {
  static const _statuses = ['Pending', 'Under Review', 'Approved', 'Rejected', 'Completed'];
  late final _stream = context.read<AdministrationController>().formulaRequests;

  void _respond(FormulaRequestModel r) {
    final c = context.read<AdministrationController>();
    showDialog(
      context: context,
      builder: (_) => RespondDialog(
        title: 'Respond: ${r.vehicle}',
        statuses: _statuses,
        initialStatus: r.status,
        initialResponse: r.adminResponse,
        initialFormulaId: r.publishedFormulaId,
        askFormulaId: true,
        onSave: (status, response, formulaId) async {
          final ok = await c.respondToRequest(r.id,
              status: status, response: response, publishedFormulaId: formulaId);
          return ok ? null : (c.error ?? 'Could not save.');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Formula Requests')),
      body: StreamBuilder<List<FormulaRequestModel>>(
        stream: _stream,
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) return const Center(child: Text('No formula requests yet.'));
          return ListView(padding: const EdgeInsets.all(8), children: [
            for (final r in items)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.vehicle, style: Theme.of(context).textTheme.titleMedium),
                    Text('Code: ${r.colorCode.isEmpty ? "not given" : r.colorCode}'
                        ' · Preferred brand: ${r.preferredBrand.isEmpty ? "any" : r.preferredBrand}'),
                    Text('User: ${r.userId.length > 8 ? r.userId.substring(0, 8) : r.userId}'
                        ' · ${r.dateText}'),
                    if (r.photoUrl != null) ...[
                      const SizedBox(height: 8),
                      Image.network(r.photoUrl!, height: 140),
                    ],
                    if (r.adminResponse.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Your response: ${r.adminResponse}'),
                    ],
                    if (r.publishedFormulaId.isNotEmpty) Text('Formula ID: ${r.publishedFormulaId}'),
                    const SizedBox(height: 8),
                    Row(children: [
                      Chip(label: Text(r.status)),
                      const Spacer(),
                      FilledButton(onPressed: () => _respond(r), child: const Text('Respond')),
                    ]),
                  ]),
                ),
              ),
          ]);
        },
      ),
    );
  }
}