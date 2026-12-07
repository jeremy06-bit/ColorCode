import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/respond_dialog.dart';
import '../../../core/widgets/status_chip.dart';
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
    String? issueType,
    String? photoUrl,
    required VoidCallback onRespond,
  }) =>
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: status),
              ],
            ),
            if (issueType != null && issueType.isNotEmpty) ...[
              const SizedBox(height: 8),
              TechTag(
                label: issueType.toUpperCase(),
                backgroundColor: AppColors.errorBg,
                foregroundColor: AppColors.error,
                icon: Icons.report_problem_outlined,
              ),
            ],
            const SizedBox(height: 10),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            if (photoUrl != null && photoUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              SafeNetworkImage(
                url: photoUrl,
                height: 150,
                width: double.infinity,
                borderRadius: AppSpacing.controlBorderRadius,
              ),
            ],
            if (response.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.petrolTint,
                  borderRadius: AppSpacing.controlBorderRadius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR RESPONSE',
                      style: AppTypography.sectionOverline.copyWith(
                        color: AppColors.petrolDeep,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(response),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OchrePrimaryButton(
                label: 'Respond',
                icon: Icons.reply_outlined,
                fullWidth: false,
                onPressed: onRespond,
              ),
            ),
          ],
        ),
      );

  Widget _list<T>(
    Stream<List<T>> stream,
    IconData emptyIcon,
    String emptyTitle,
    Widget Function(T) card,
  ) =>
      StreamBuilder<List<T>>(
        stream: stream,
        builder: (_, s) {
          if (s.hasError) return ErrorStateView(message: '${s.error}');
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) {
            return EmptyStateView(
              icon: emptyIcon,
              title: emptyTitle,
              subtitle: 'New user submissions will stream here automatically.',
            );
          }
          return ResponsivePageBody(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => card(items[i]),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const IndustrialAppBar(
          title: 'Feedback & Reports',
          subtitle: 'ADMIN · QUALITY MODERATION',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Feedback'),
              Tab(text: 'Issue Reports'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _list<FormulaFeedbackModel>(
              _feedback,
              Icons.rate_review_outlined,
              'No formula feedback yet',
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
              Icons.report_problem_outlined,
              'No issue reports yet',
              (r) => _card(
                title: r.formulaLabel,
                subtitle: 'Version ${r.formulaVersion} · ${r.dateText}',
                issueType: r.issueType,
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
          ],
        ),
      ),
    );
  }
}
