import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/respond_dialog.dart';
import '../../formula_request_feedback/models/formula_feedback_model.dart';
import '../../formula_request_feedback/models/formula_report_model.dart';
import '../controllers/administration_controller.dart';

class ReviewFormulaFeedbackAndReportsView extends StatefulWidget {
  const ReviewFormulaFeedbackAndReportsView({super.key});
  @override
  State<ReviewFormulaFeedbackAndReportsView> createState() =>
      _ReviewFormulaFeedbackAndReportsViewState();
}

class _ReviewFormulaFeedbackAndReportsViewState
    extends State<ReviewFormulaFeedbackAndReportsView> {
  static const _statuses = ['Open', 'Under Review', 'Resolved', 'Dismissed'];
  late final _c = context.read<AdministrationController>();
  late final _feedback = _c.feedbackItems;
  late final _reports = _c.reportItems;

  void _respond({
    required String collection,
    required String id,
    required String title,
    required String status,
    required String response,
  }) {
    showDialog(
      context: context,
      builder: (_) => RespondDialog(
        title: title,
        statuses: _statuses,
        initialStatus: status,
        initialResponse: response,
        onSave: (s, r, _) async {
          final ok = await _c.respondToSubmission(collection, id, status: s, response: r);
          return ok ? null : (_c.error ?? 'Could not save.');
        },
      ),
    );
  }

  Widget _card({
    required String title,
    required String subtitle,
    required String message,
    required String status,
    required String response,
    String? photoUrl,
    required VoidCallback onRespond,
  }) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(subtitle),
            const SizedBox(height: 8),
            Text(message),
            if (photoUrl != null) ...[
              const SizedBox(height: 8),
              Image.network(photoUrl, height: 140),
            ],
            if (response.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Your response: $response'),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Chip(label: Text(status)),
              const Spacer(),
              FilledButton(onPressed: onRespond, child: const Text('Respond')),
            ]),
          ]),
        ),
      );

  Widget _list<T>(Stream<List<T>> stream, String empty, Widget Function(T) card) =>
      StreamBuilder<List<T>>(
        stream: stream,
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) return Center(child: Text(empty));
          return ListView(padding: const EdgeInsets.all(8), children: [
            for (final i in items) card(i),
          ]);
        },
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Feedback & Reports'),
          bottom: const TabBar(tabs: [Tab(text: 'Feedback'), Tab(text: 'Reports')]),
        ),
        body: TabBarView(children: [
          _list<FormulaFeedbackModel>(
            _feedback,
            'No feedback yet.',
            (f) => _card(
              title: f.formulaLabel,
              subtitle: 'Version ${f.formulaVersion} · ${f.dateText}',
              message: f.message,
              status: f.status,
              response: f.adminResponse,
              onRespond: () => _respond(
                collection: 'formula_feedback',
                id: f.id,
                title: 'Respond to feedback',
                status: f.status,
                response: f.adminResponse,
              ),
            ),
          ),
          _list<FormulaReportModel>(
            _reports,
            'No reports yet.',
            (r) => _card(
              title: '${r.issueType}: ${r.formulaLabel}',
              subtitle: 'Version ${r.formulaVersion} · ${r.dateText}',
              message: r.message,
              photoUrl: r.photoUrl,
              status: r.status,
              response: r.adminResponse,
              onRespond: () => _respond(
                collection: 'formula_reports',
                id: r.id,
                title: 'Respond to report',
                status: r.status,
                response: r.adminResponse,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}