import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../../core/widgets/status_chip.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../controllers/administration_controller.dart';

class VerifyFormulaInformationView extends StatefulWidget {
  const VerifyFormulaInformationView({super.key});

  @override
  State<VerifyFormulaInformationView> createState() => _VerifyFormulaInformationViewState();
}

class _VerifyFormulaInformationViewState extends State<VerifyFormulaInformationView> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    final adminUid = context.read<AccountAccessController>().user!.uid;

    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Verify & Publish',
        subtitle: 'DRAFT → VERIFIED → PUBLISHED',
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            // Horizontally scrollable filter chips (never crunches at 320px or 1.5x text scale)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  for (final entry in const {
                    'all': 'All',
                    'draft': 'Draft',
                    'verified': 'Verified',
                    'published': 'Published',
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: _statusFilter == entry.key,
                        onSelected: (_) => setState(() => _statusFilter = entry.key),
                      ),
                    ),
                ],
              ),
            ),
            if (c.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
              ),
            Expanded(
              child: StreamBuilder<List<PaintFormulaModel>>(
                stream: c.formulas,
                builder: (_, snap) {
                  if (snap.hasError) return ErrorStateView(message: '${snap.error}');
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final items = snap.data!
                      .where((f) => _statusFilter == 'all' || f.status == _statusFilter)
                      .toList();
                  if (items.isEmpty) {
                    return const EmptyStateView(
                      icon: Icons.verified_outlined,
                      title: 'No formulas in this stage',
                      subtitle: 'Draft formulas authored in Manage Formula Database appear here.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) {
                      final f = items[idx];
                      return SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      ColorCodeBadge(code: f.colorCode),
                                      StatusChip(status: f.status),
                                      TechTag(label: 'v${f.version}'),
                                      if (f.isDemo) const StatusChip(status: 'demo'),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Formula actions',
                                  onSelected: (action) async {
                                    if (action == 'copy') {
                                      await Clipboard.setData(ClipboardData(text: f.id));
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Formula ID copied.')),
                                        );
                                      }
                                    } else if (action == 'delete' && f.status != 'published') {
                                      final ok = await showConfirmDeleteDialog(
                                        context,
                                        title: 'Delete formula?',
                                        message:
                                            'Delete "${f.colorCode} · ${f.brandName} ${f.productLineName}"?',
                                      );
                                      if (ok) await c.deleteFormula(f.id);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'copy',
                                      child: ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(Icons.copy_outlined),
                                        title: Text('Copy Formula ID'),
                                      ),
                                    ),
                                    if (f.status != 'published')
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          leading: Icon(Icons.delete_outline, color: AppColors.error),
                                          title: Text(
                                            'Delete formula',
                                            style: TextStyle(color: AppColors.error),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${f.brandName} ${f.productLineName}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (f.variantName.isNotEmpty) 'Variant: ${f.variantName}',
                                'Source: ${f.source}',
                                f.exportAllowed ? 'Export allowed' : 'Export restricted',
                              ].join(' · '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${f.id}',
                              style: AppTypography.monoValue.copyWith(
                                fontSize: 11.5,
                                color: AppColors.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FormulaComponentTable(
                              rows: [
                                for (var i = 0; i < f.components.length; i++)
                                  ComponentTableRow(
                                    index: i + 1,
                                    name: f.components[i].name,
                                    amountText:
                                        '${PaintCalculationMixingService.format(f.components[i].amount)} ${f.components[i].unit}',
                                  ),
                              ],
                            ),
                            if (f.status == 'draft' || f.status == 'verified') ...[
                              const SizedBox(height: 14),
                              if (f.status == 'draft')
                                PetrolPrimaryButton(
                                  label: 'Verify Formula',
                                  icon: Icons.verified_outlined,
                                  busy: c.busy,
                                  onPressed:
                                      c.busy ? null : () => c.verifyFormula(f.id, adminUid),
                                ),
                              if (f.status == 'verified')
                                OchrePrimaryButton(
                                  label: 'Publish Formula',
                                  icon: Icons.public,
                                  busy: c.busy,
                                  onPressed: c.busy ? null : () => c.publishFormula(f.id),
                                ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
