import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_feedback_model.dart';
import '../models/formula_report_model.dart';
import '../models/formula_request_model.dart';

class TrackRequestStatusView extends StatefulWidget {
  const TrackRequestStatusView({super.key});
  @override
  State<TrackRequestStatusView> createState() => _TrackRequestStatusViewState();
}

class _TrackRequestStatusViewState extends State<TrackRequestStatusView> {
  late final _c = context.read<FormulaRequestFeedbackController>();
  late final _requests = _c.myRequests();
  late final _feedback = _c.myFeedback();
  late final _reports = _c.myReports();

  Widget _list<T>({
    required Stream<List<T>> stream,
    required String empty,
    required Widget Function(T) tile,
  }) =>
      StreamBuilder<List<T>>(
        stream: stream,
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) return Center(child: Text(empty));
          return ListView(children: [for (final i in items) tile(i)]);
        },
      );

  Widget _response(String r) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(8),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(r.isEmpty ? 'No Admin response yet.' : 'Admin response: $r'),
      );

  Widget _tile({
    required IconData icon,
    required String title,
    required String status,
    required String date,
    required List<Widget> details,
  }) =>
      ExpansionTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text('Status: $status · $date'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: details,
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Requests & Feedback'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Requests'),
            Tab(text: 'Feedback'),
            Tab(text: 'Reports'),
          ]),
        ),
        body: TabBarView(children: [
          _list<FormulaRequestModel>(
            stream: _requests,
            empty: 'No formula requests yet.',
            tile: (r) => _tile(
              icon: Icons.help_outline,
              title: r.vehicle,
              status: r.status,
              date: r.dateText,
              details: [
                if (r.colorCode.isNotEmpty) Text('Color code: ${r.colorCode}'),
                if (r.preferredBrand.isNotEmpty) Text('Preferred brand: ${r.preferredBrand}'),
                if (r.photoUrl != null) ...[
                  const SizedBox(height: 8),
                  Image.network(r.photoUrl!, height: 140),
                ],
                _response(r.adminResponse),
                if (r.status == 'Completed' && r.publishedFormulaId.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: FilledButton(
                      onPressed: () => context.push('/formula/${r.publishedFormulaId}'),
                      child: const Text('Open published formula'),
                    ),
                  ),
              ],
            ),
          ),
          _list<FormulaFeedbackModel>(
            stream: _feedback,
            empty: 'No feedback submitted yet.',
            tile: (f) => _tile(
              icon: Icons.rate_review,
              title: f.formulaLabel,
              status: f.status,
              date: f.dateText,
              details: [
                Text('Version ${f.formulaVersion}'),
                const SizedBox(height: 4),
                Text(f.message),
                _response(f.adminResponse),
              ],
            ),
          ),
          _list<FormulaReportModel>(
            stream: _reports,
            empty: 'No reports submitted yet.',
            tile: (r) => _tile(
              icon: Icons.report_problem,
              title: r.formulaLabel,
              status: r.status,
              date: r.dateText,
              details: [
                Text('Issue: ${r.issueType} · Version ${r.formulaVersion}'),
                const SizedBox(height: 4),
                Text(r.message),
                if (r.photoUrl != null) ...[
                  const SizedBox(height: 8),
                  Image.network(r.photoUrl!, height: 140),
                ],
                _response(r.adminResponse),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}