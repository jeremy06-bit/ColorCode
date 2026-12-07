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
          final ok = await c.respondToRequest(
            r.id,
            status: status,
            response: response,
            publishedFormulaId: formulaId,
          );
          return ok ? null : (c.error ?? 'Could not save.');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Manage Requests',
        subtitle: 'ADMIN · MISSING FORMULA QUEUE',
      ),
      body: StreamBuilder<List<FormulaRequestModel>>(
        stream: _stream,
        builder: (_, s) {
          if (s.hasError) return ErrorStateView(message: '${s.error}');
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.assignment_outlined,
              title: 'No formula requests yet',
              subtitle: 'Missing formula requests submitted by users will appear here.',
            );
          }
          return ResponsivePageBody(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final r = items[i];
                final shortUid = r.userId.length > 8 ? r.userId.substring(0, 8) : r.userId;
                return SurfaceCard(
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
                                Text(r.vehicle, style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 2),
                                Text(
                                  'User $shortUid · ${r.dateText}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: r.status),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ColorCodeBadge(code: r.colorCode.isEmpty ? 'NO CODE' : r.colorCode),
                          TechTag(
                            label:
                                'BRAND: ${r.preferredBrand.isEmpty ? "ANY" : r.preferredBrand}',
                          ),
                          if (r.publishedFormulaId.isNotEmpty)
                            TechTag(
                              label: 'FORMULA: ${r.publishedFormulaId}',
                              backgroundColor: AppColors.successBg,
                              foregroundColor: AppColors.success,
                              icon: Icons.link,
                            ),
                        ],
                      ),
                      if (r.photoUrl != null && r.photoUrl!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SafeNetworkImage(
                          url: r.photoUrl!,
                          height: 150,
                          width: double.infinity,
                          borderRadius: AppSpacing.controlBorderRadius,
                        ),
                      ],
                      if (r.adminResponse.isNotEmpty) ...[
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
                              Text(r.adminResponse),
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
                          onPressed: () => _respond(r),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
