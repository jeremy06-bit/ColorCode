import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../formula_code_guide/controllers/formula_code_guide_controller.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_feedback_model.dart';

class FormulaFeedbackView extends StatefulWidget {
  const FormulaFeedbackView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<FormulaFeedbackView> createState() => _FormulaFeedbackViewState();
}

class _FormulaFeedbackViewState extends State<FormulaFeedbackView> {
  late final Future<PaintFormulaModel?> _future =
      context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FormulaRequestFeedbackController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Formula Feedback',
        subtitle: 'QUALITY OBSERVATIONS',
      ),
      body: FutureBuilder<PaintFormulaModel?>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return ErrorStateView(message: '${snap.error}');
          final f = snap.data;
          if (f == null) {
            return const EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Formula not found',
              subtitle: 'Unable to load the referenced paint formula.',
            );
          }

          final label = '${f.colorCode} · ${f.brandName} ${f.productLineName}';
          return ResponsivePageBody(
            maxWidth: 680,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Read-only Formula Context Pill
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.petrolDeep,
                    borderRadius: AppSpacing.cardBorderRadius,
                  ),
                  child: Row(
                    children: [
                      ColorCodeBadge(code: f.colorCode),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${f.brandName} ${f.productLineName}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.pureWhite,
                              ),
                        ),
                      ),
                      TechTag(
                        label: 'v${f.version}',
                        backgroundColor: AppColors.petrolPrimary,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        overline: 'YOUR FEEDBACK',
                        title: 'Comments or suggestions',
                      ),
                      const SizedBox(height: 12),
                      IndustrialTextField(
                        controller: _message,
                        label: 'Share match accuracy, coverage, or spray notes',
                        maxLines: 5,
                        enabled: !c.busy,
                      ),
                      if (c.error != null) ...[
                        const SizedBox(height: 12),
                        InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                      ],
                      const SizedBox(height: 16),
                      PetrolPrimaryButton(
                        label: 'Submit Feedback',
                        icon: Icons.rate_review_outlined,
                        busy: c.busy,
                        operational: true,
                        onPressed: c.busy
                            ? null
                            : () async {
                                if (_message.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Write your feedback first.')),
                                  );
                                  return;
                                }
                                final uid = context.read<AccountAccessController>().user!.uid;
                                final ok = await c.submitFeedback(FormulaFeedbackModel(
                                  userId: uid,
                                  formulaId: f.id,
                                  formulaLabel: label,
                                  formulaVersion: f.version,
                                  message: _message.text.trim(),
                                ));
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Feedback sent. Thank you!')),
                                  );
                                  context.pop();
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
