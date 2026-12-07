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
import '../../../core/widgets/status_chip.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';

class PaintJobHistoryView extends StatefulWidget {
  const PaintJobHistoryView({super.key});
  @override
  State<PaintJobHistoryView> createState() => _PaintJobHistoryViewState();
}

class _PaintJobHistoryViewState extends State<PaintJobHistoryView> {
  late final _stream = context.read<PersonalLibraryController>().jobs();
  String _filter = 'all'; // all | mixing | manual

  void _openSheet() {
    context.read<PersonalLibraryController>().clearJobPhotos();
    showIndustrialBottomSheet<void>(
      context: context,
      overline: 'MANUAL LOG',
      title: 'Record Paint Job',
      builder: (_) => const _RecordJobSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IndustrialAppBar(title: 'Paint Job History'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Record Paint Job'),
        onPressed: _openSheet,
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('All')),
                    ButtonSegment(value: 'mixing', label: Text('Mixing')),
                    ButtonSegment(value: 'manual', label: Text('Manual')),
                  ],
                  selected: {_filter},
                  showSelectedIcon: false,
                  onSelectionChanged: (sel) => setState(() => _filter = sel.first),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<PaintJobModel>>(
                stream: _stream,
                builder: (_, s) {
                  if (s.hasError) return ErrorStateView(message: '${s.error}');
                  if (!s.hasData) return const Center(child: CircularProgressIndicator());
                  final items =
                      s.data!.where((j) => _filter == 'all' || j.type == _filter).toList();
                  if (items.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.work_history_outlined,
                      title: 'No paint jobs found',
                      subtitle: _filter == 'all'
                          ? 'Complete a guided mixing session or log a manual paint job with before/after photos.'
                          : 'No $_filter jobs recorded yet.',
                      actionLabel: 'Record manual job',
                      onAction: _openSheet,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final j = items[i];
                      return Material(
                        color: AppColors.pureWhite,
                        borderRadius: AppSpacing.cardBorderRadius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/jobs/${j.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.cardBorderRadius,
                              border: Border.all(color: AppColors.warmBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: j.isMixing
                                        ? AppColors.petrolTint
                                        : AppColors.ochreSoft,
                                    borderRadius: AppSpacing.controlBorderRadius,
                                  ),
                                  child: Icon(
                                    j.isMixing
                                        ? Icons.science_outlined
                                        : Icons.format_paint_outlined,
                                    color: j.isMixing
                                        ? AppColors.petrolPrimary
                                        : AppColors.ochreInk,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          if (j.colorCode.isNotEmpty)
                                            ColorCodeBadge(code: j.colorCode),
                                          StatusChip(status: j.type),
                                          if (j.isDemo) const StatusChip(status: 'demo'),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        j.title.isEmpty ? 'Paint Job' : j.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      Text(
                                        [
                                          if (j.vehicle.isNotEmpty) j.vehicle,
                                          j.dateLabel,
                                        ].join(' · '),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: AppColors.inkSecondary),
                              ],
                            ),
                          ),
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

class _RecordJobSheet extends StatefulWidget {
  const _RecordJobSheet();
  @override
  State<_RecordJobSheet> createState() => _RecordJobSheetState();
}

class _RecordJobSheetState extends State<_RecordJobSheet> {
  final _vehicle = TextEditingController();
  final _code = TextEditingController();
  final _brand = TextEditingController();
  final _line = TextEditingController();
  final _qty = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _vehicle.dispose();
    _code.dispose();
    _brand.dispose();
    _line.dispose();
    _qty.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PersonalLibraryController>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IndustrialTextField(
          controller: _vehicle,
          label: 'Vehicle (e.g. Toyota Vios 2020) *',
          prefixIcon: Icons.directions_car_outlined,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _code,
          label: 'Factory color code *',
          prefixIcon: Icons.tag,
          isMonospace: true,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _brand,
          label: 'Paint brand (optional)',
          prefixIcon: Icons.factory_outlined,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _line,
          label: 'Product line (optional)',
          prefixIcon: Icons.layers_outlined,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _qty,
          label: 'Quantity used (e.g. 250 g)',
          prefixIcon: Icons.scale_outlined,
          isMonospace: true,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _notes,
          label: 'Job notes',
          maxLines: 2,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        ImageUploadSlot(
          label: 'Before photo (optional)',
          subtitle: 'Tap to attach a before-repair photo',
          file: c.beforePhoto,
          previewHeight: 110,
          onPick: () => c.pickBefore(),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImageUploadSlot(
          label: 'After photo (optional)',
          subtitle: 'Tap to attach a finished-panel photo',
          file: c.afterPhoto,
          previewHeight: 110,
          onPick: () => c.pickAfter(),
        ),
        if (c.error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
        ],
        const SizedBox(height: AppSpacing.md),
        OchrePrimaryButton(
          label: 'Save Paint Job',
          icon: Icons.save_outlined,
          busy: c.busy,
          operational: true,
          onPressed: c.busy
              ? null
              : () async {
                  if (_vehicle.text.trim().isEmpty || _code.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter the vehicle and color code.')),
                    );
                    return;
                  }
                  final ok = await c.addManualJob(
                    vehicle: _vehicle.text.trim(),
                    colorCode: _code.text.trim().toUpperCase(),
                    brandName: _brand.text.trim(),
                    productLineName: _line.text.trim(),
                    quantityText: _qty.text.trim(),
                    notes: _notes.text.trim(),
                  );
                  if (ok && context.mounted) Navigator.pop(context);
                },
        ),
      ],
    );
  }
}
