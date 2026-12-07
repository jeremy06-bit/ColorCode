import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/status_chip.dart';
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

  Widget _responseBox(String r) {
    final hasReply = r.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasReply ? AppColors.petrolTint : AppColors.alabasterCanvas,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(
          color: hasReply ? AppColors.petrolPrimary.withValues(alpha: 0.35) : AppColors.warmBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ADMIN RESPONSE',
            style: AppTypography.sectionOverline.copyWith(
              color: hasReply ? AppColors.petrolDeep : AppColors.inkMuted,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasReply ? r : 'Awaiting administrator review.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: hasReply ? AppColors.petrolDeep : AppColors.inkSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _list<T>({
    required Stream<List<T>> stream,
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptySubtitle,
    String? emptyActionLabel,
    VoidCallback? onEmptyAction,
    required Widget Function(T) card,
  }) =>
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
              subtitle: emptySubtitle,
              actionLabel: emptyActionLabel,
              onAction: onEmptyAction,
            );
          }
          return ResponsivePageBody(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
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
      length: 3,
      child: Scaffold(
        appBar: IndustrialAppBar(
          title: 'Requests & Feedback',
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Requests'),
              Tab(text: 'Feedback'),
              Tab(text: 'Reports'),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('New Request'),
          onPressed: () => context.push('/request-formula'),
        ),
        body: TabBarView(
          children: [
            _list<FormulaRequestModel>(
              stream: _requests,
              emptyIcon: Icons.help_outline,
              emptyTitle: 'No formula requests yet',
              emptySubtitle: 'Missing a vehicle color or brand? Request a formula from our team.',
              emptyActionLabel: 'Request a formula',
              onEmptyAction: () => context.push('/request-formula'),
              card: (r) => SurfaceCard(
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
                              Text(r.vehicle, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(r.dateText, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(status: r.status),
                      ],
                    ),
                    if (r.colorCode.isNotEmpty || r.preferredBrand.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (r.colorCode.isNotEmpty) ColorCodeBadge(code: r.colorCode),
                          if (r.preferredBrand.isNotEmpty)
                            TechTag(label: 'BRAND: ${r.preferredBrand}'),
                        ],
                      ),
                    ],
                    if (r.photoUrl != null && r.photoUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SafeNetworkImage(
                        url: r.photoUrl!,
                        height: 150,
                        width: double.infinity,
                        borderRadius: AppSpacing.controlBorderRadius,
                      ),
                    ],
                    _responseBox(r.adminResponse),
                    if (r.status == 'Completed' && r.publishedFormulaId.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      OchrePrimaryButton(
                        label: 'Open Published Formula',
                        icon: Icons.open_in_new,
                        onPressed: () => context.push('/formula/${r.publishedFormulaId}'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _list<FormulaFeedbackModel>(
              stream: _feedback,
              emptyIcon: Icons.rate_review_outlined,
              emptyTitle: 'No feedback submitted yet',
              emptySubtitle: 'You can send observations from any published formula sheet.',
              card: (f) => SurfaceCard(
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
                              Text(f.formulaLabel, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                'Version ${f.formulaVersion} · ${f.dateText}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(status: f.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(f.message, style: Theme.of(context).textTheme.bodyMedium),
                    _responseBox(f.adminResponse),
                  ],
                ),
              ),
            ),
            _list<FormulaReportModel>(
              stream: _reports,
              emptyIcon: Icons.report_problem_outlined,
              emptyTitle: 'No issue reports submitted',
              emptySubtitle: 'Flag inaccurate formulas directly from their formula sheet.',
              card: (r) => SurfaceCard(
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
                              Text(r.formulaLabel, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  TechTag(
                                    label: r.issueType.toUpperCase(),
                                    backgroundColor: AppColors.errorBg,
                                    foregroundColor: AppColors.error,
                                  ),
                                  Text(
                                    'v${r.formulaVersion} · ${r.dateText}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(status: r.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(r.message, style: Theme.of(context).textTheme.bodyMedium),
                    if (r.photoUrl != null && r.photoUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SafeNetworkImage(
                        url: r.photoUrl!,
                        height: 150,
                        width: double.infinity,
                        borderRadius: AppSpacing.controlBorderRadius,
                      ),
                    ],
                    _responseBox(r.adminResponse),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
