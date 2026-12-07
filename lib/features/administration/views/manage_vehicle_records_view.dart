import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../color_search/models/vehicle_model.dart';
import '../controllers/administration_controller.dart';

class ManageVehicleRecordsView extends StatefulWidget {
  const ManageVehicleRecordsView({super.key});
  @override
  State<ManageVehicleRecordsView> createState() => _ManageVehicleRecordsViewState();
}

class _ManageVehicleRecordsViewState extends State<ManageVehicleRecordsView> {
  String _search = '';

  void _openAddSheet() {
    showIndustrialBottomSheet<void>(
      context: context,
      overline: 'NEW RECORD',
      title: 'Add Vehicle',
      builder: (_) => const _AddVehicleSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Manage Vehicles',
        subtitle: 'ADMIN · VEHICLE CATALOG',
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
        onPressed: _openAddSheet,
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: IndustrialTextField(
                label: 'Search vehicles',
                hint: 'Make, model, year, or market',
                prefixIcon: Icons.search,
                onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
              ),
            ),
            if (c.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
              ),
            Expanded(
              child: StreamBuilder<List<VehicleModel>>(
                stream: c.vehicles,
                builder: (_, snap) {
                  if (snap.hasError) return ErrorStateView(message: '${snap.error}');
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final items = snap.data!.where((v) {
                    if (_search.isEmpty) return true;
                    return '${v.make} ${v.model} ${v.year} ${v.market}'
                        .toLowerCase()
                        .contains(_search);
                  }).toList();
                  if (items.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.directions_car_outlined,
                      title: 'No matching vehicles',
                      subtitle: 'Tap "Add Vehicle" to record a new vehicle in the catalog.',
                      actionLabel: 'Add Vehicle',
                      onAction: _openAddSheet,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final v = items[i];
                      return SurfaceCard(
                        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.petrolTint,
                              borderRadius: AppSpacing.controlBorderRadius,
                            ),
                            child: const Icon(
                              Icons.directions_car_outlined,
                              color: AppColors.petrolPrimary,
                              size: 22,
                            ),
                          ),
                          title: Text(v.label, style: Theme.of(context).textTheme.titleSmall),
                          subtitle: v.market.isEmpty
                              ? null
                              : Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    children: [TechTag(label: v.market.toUpperCase())],
                                  ),
                                ),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Vehicle actions',
                            onSelected: (action) async {
                              if (action != 'delete') return;
                              final ok = await showConfirmDeleteDialog(
                                context,
                                title: 'Delete vehicle record?',
                                message: 'Delete "${v.label}" from the vehicle catalog?',
                              );
                              if (ok) await c.deleteVehicle(v.id);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.delete_outline, color: AppColors.error),
                                  title: Text('Delete', style: TextStyle(color: AppColors.error)),
                                ),
                              ),
                            ],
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

class _AddVehicleSheet extends StatefulWidget {
  const _AddVehicleSheet();

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _market = TextEditingController();

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _market.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IndustrialTextField(
          controller: _make,
          label: 'Make *',
          hint: 'e.g. Toyota',
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _model,
          label: 'Model *',
          hint: 'e.g. Vios',
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _year,
          label: 'Model Year *',
          hint: 'e.g. 2020',
          isMonospace: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          enabled: !c.busy,
        ),
        const SizedBox(height: AppSpacing.sm),
        IndustrialTextField(
          controller: _market,
          label: 'Market (optional)',
          hint: 'e.g. PH, US, EU',
          textInputAction: TextInputAction.done,
          enabled: !c.busy,
        ),
        if (c.error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
        ],
        const SizedBox(height: AppSpacing.md),
        OchrePrimaryButton(
          label: 'Save Vehicle Record',
          icon: Icons.add,
          busy: c.busy,
          operational: true,
          onPressed: c.busy
              ? null
              : () async {
                  if (_make.text.trim().isEmpty ||
                      _model.text.trim().isEmpty ||
                      _year.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Make, model, and year are required.')),
                    );
                    return;
                  }
                  final ok = await c.addVehicle(
                    _make.text.trim(),
                    _model.text.trim(),
                    _year.text.trim(),
                    _market.text.trim(),
                  );
                  if (ok && context.mounted) Navigator.pop(context);
                },
        ),
      ],
    );
  }
}
