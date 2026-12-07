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
import '../models/formula_report_model.dart';

class ReportIncorrectFormulaView extends StatefulWidget {
  const ReportIncorrectFormulaView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<ReportIncorrectFormulaView> createState() => _ReportIncorrectFormulaViewState();
}

class _ReportIncorrectFormulaViewState extends State<ReportIncorrectFormulaView> {
  static const _types = [
    'Incorrect quantity',
    'Missing component',
    'Incorrect vehicle information',
    'Unexpected color result',
    'Other',
  ];
  late final Future<PaintFormulaModel?> _future =
      context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
  final _message = TextEditingController();
  String? _type;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<FormulaRequestFeedbackController>().clearPhoto());
  }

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
        title: 'Report Formula Issue',
        subtitle: 'ACCURACY & SAFETY FLAG',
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
              icon: Icons.report_problem_outlined,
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
                        overline: 'ISSUE DETAILS',
                        title: 'Describe the discrepancy',
                      ),
                      const SizedBox(height: 14),
                      IndustrialDropdown<String>(
                        label: 'Issue type *',
                        hint: 'Select issue category',
                        prefixIcon: Icons.report_problem_outlined,
                        value: _type,
                        items: [for (final t in _types) DropdownMenuItem(value: t, child: Text(t))],
                        onChanged: c.busy ? null : (v) => setState(() => _type = v),
                      ),
                      const SizedBox(height: 14),
                      IndustrialTextField(
                        controller: _message,
                        label: 'Explain the concern *',
                        hint: 'Include observed tint shift, missing component, or TDS discrepancy...',
                        maxLines: 5,
                        enabled: !c.busy,
                      ),
                      const SizedBox(height: 14),
                      ImageUploadSlot(
                        label: 'Evidence / spray-out photo (optional)',
                        subtitle: 'Upload a comparison photo for the Admin team',
                        file: c.pickedPhoto,
                        onPick: () => c.pickPhoto(),
                      ),
                      if (c.error != null) ...[
                        const SizedBox(height: 12),
                        InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                      ],
                      const SizedBox(height: 18),
                      DestructiveButton(
                        label: 'Submit Formula Report',
                        icon: Icons.flag_outlined,
                        outlined: false,
                        busy: c.busy,
                        onPressed: c.busy
                            ? null
                            : () async {
                                if (_type == null || _message.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Choose an issue type and explain the concern.'),
                                    ),
                                  );
                                  return;
                                }
                                final uid = context.read<AccountAccessController>().user!.uid;
                                final ok = await c.submitReport(FormulaReportModel(
                                  userId: uid,
                                  formulaId: f.id,
                                  formulaLabel: label,
                                  formulaVersion: f.version,
                                  issueType: _type!,
                                  message: _message.text.trim(),
                                ));
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Report sent to the Admin.')),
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
