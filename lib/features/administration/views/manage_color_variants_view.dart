import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../color_search/models/color_variant_model.dart';
import '../../color_search/models/factory_color_model.dart';
import '../../color_search/models/vehicle_model.dart';
import '../controllers/administration_controller.dart';

class ManageColorVariantsView extends StatefulWidget {
  const ManageColorVariantsView({super.key});
  @override
  State<ManageColorVariantsView> createState() => _ManageColorVariantsViewState();
}

class _ManageColorVariantsViewState extends State<ManageColorVariantsView> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  String? _vehicleId;
  String? _colorId;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const IndustrialAppBar(
          title: 'Factory Colors & Variants',
          subtitle: 'ADMIN · COLOR CATALOG',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Factory Colors'),
              Tab(text: 'Color Variants'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Factory Colors
            ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'OEM COLOR',
                          title: 'Add Factory Color',
                        ),
                        const SizedBox(height: 12),
                        IndustrialTextField(
                          controller: _code,
                          label: 'Factory color code *',
                          hint: 'e.g. 040, NH-731P',
                          prefixIcon: Icons.tag,
                          isMonospace: true,
                          textCapitalization: TextCapitalization.characters,
                          enabled: !c.busy,
                        ),
                        const SizedBox(height: 10),
                        IndustrialTextField(
                          controller: _name,
                          label: 'Color name *',
                          hint: 'e.g. Super White',
                          prefixIcon: Icons.palette_outlined,
                          enabled: !c.busy,
                        ),
                        const SizedBox(height: 10),
                        StreamBuilder<List<VehicleModel>>(
                          stream: c.vehicles,
                          builder: (_, s) {
                            final list = s.data ?? [];
                            return IndustrialDropdown<String>(
                              label: 'Link Vehicle (optional)',
                              hint: 'Select a vehicle',
                              prefixIcon: Icons.directions_car_outlined,
                              value: list.any((v) => v.id == _vehicleId) ? _vehicleId : null,
                              items: [
                                for (final v in list)
                                  DropdownMenuItem(value: v.id, child: Text(v.label)),
                              ],
                              onChanged: c.busy ? null : (v) => setState(() => _vehicleId = v),
                            );
                          },
                        ),
                        if (c.error != null) ...[
                          const SizedBox(height: 10),
                          InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                        ],
                        const SizedBox(height: 14),
                        OchrePrimaryButton(
                          label: 'Add Factory Color',
                          icon: Icons.add,
                          busy: c.busy,
                          onPressed: c.busy
                              ? null
                              : () async {
                                  if (_code.text.trim().isEmpty || _name.text.trim().isEmpty) {
                                    return;
                                  }
                                  final ok = await c.addFactoryColor(
                                    _code.text.trim(),
                                    _name.text.trim(),
                                    vehicleId: _vehicleId,
                                  );
                                  if (ok) {
                                    _code.clear();
                                    _name.clear();
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(
                    overline: 'EXISTING CODES',
                    title: 'Recorded Factory Colors',
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<List<FactoryColorModel>>(
                    stream: c.factoryColors,
                    builder: (_, s) {
                      if (s.hasError) {
                        return InlineFeedbackBanner(
                          message: '${s.error}',
                          tone: FeedbackTone.error,
                        );
                      }
                      if (!s.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final items = s.data!;
                      if (items.isEmpty) {
                        return const EmptyStateView(
                          icon: Icons.palette_outlined,
                          title: 'No factory colors recorded',
                          subtitle: 'Add a factory color code above.',
                        );
                      }
                      return SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: ColorCodeBadge(code: items[i].code),
                                title: Text(items[i].name),
                                subtitle: Text(
                                  '${items[i].vehicleIds.length} linked vehicle(s)',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Delete factory color',
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  onPressed: () async {
                                    final ok = await showConfirmDeleteDialog(
                                      context,
                                      title: 'Delete factory color?',
                                      message: 'Delete "${items[i].label}"?',
                                    );
                                    if (ok) await c.deleteFactoryColor(items[i].id);
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Tab 2: Color Variants
            ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'SHADE VARIATION',
                          title: 'Add Variant to a Factory Color',
                        ),
                        const SizedBox(height: 12),
                        StreamBuilder<List<FactoryColorModel>>(
                          stream: c.factoryColors,
                          builder: (_, s) {
                            final list = s.data ?? [];
                            return IndustrialDropdown<String>(
                              label: 'Select Factory Color',
                              hint: 'Choose color code',
                              prefixIcon: Icons.palette_outlined,
                              value: list.any((x) => x.id == _colorId) ? _colorId : null,
                              items: [
                                for (final x in list)
                                  DropdownMenuItem(value: x.id, child: Text(x.label)),
                              ],
                              onChanged: (v) => setState(() => _colorId = v),
                            );
                          },
                        ),
                        if (_colorId != null) ...[
                          const SizedBox(height: 12),
                          IndustrialTextField(
                            controller: _desc,
                            label: 'Variant description *',
                            hint: 'e.g. Slightly yellow, Darker flop',
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 12),
                          ImageUploadSlot(
                            label: 'Swatch photo (optional)',
                            subtitle: 'Uploaded to Cloudinary swatches folder',
                            file: c.pickedSwatch,
                            previewHeight: 110,
                            onPick: () => c.pickSwatch(),
                          ),
                          const SizedBox(height: 14),
                          OchrePrimaryButton(
                            label: 'Add Color Variant',
                            icon: Icons.add,
                            busy: c.busy,
                            onPressed: c.busy
                                ? null
                                : () async {
                                    if (_desc.text.trim().isEmpty) return;
                                    final ok = await c.addVariant(_colorId!, _desc.text.trim());
                                    if (ok) _desc.clear();
                                  },
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_colorId != null) ...[
                    const SizedBox(height: 20),
                    const SectionHeader(
                      overline: 'SWATCHES',
                      title: 'Variants for Selected Color',
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<List<ColorVariantModel>>(
                      stream: c.variants(_colorId!),
                      builder: (_, s) {
                        if (s.hasError) {
                          return InlineFeedbackBanner(
                            message: '${s.error}',
                            tone: FeedbackTone.error,
                          );
                        }
                        final items = s.data ?? [];
                        if (items.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.palette_outlined,
                            title: 'No variants recorded yet',
                            subtitle: 'Add a shade description and optional swatch image above.',
                          );
                        }
                        return SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < items.length; i++) ...[
                                if (i > 0) const Divider(height: 1),
                                ListTile(
                                  leading: items[i].swatchUrl == null || items[i].swatchUrl!.isEmpty
                                      ? Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: AppColors.warmSurface,
                                            borderRadius: AppSpacing.controlBorderRadius,
                                          ),
                                          child: const Icon(
                                            Icons.palette_outlined,
                                            color: AppColors.inkMuted,
                                          ),
                                        )
                                      : SafeNetworkImage(
                                          url: items[i].swatchUrl!,
                                          width: 44,
                                          height: 44,
                                          borderRadius: AppSpacing.controlBorderRadius,
                                        ),
                                  title: Text(items[i].description),
                                  trailing: IconButton(
                                    tooltip: 'Delete variant',
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                    onPressed: () async {
                                      final ok = await showConfirmDeleteDialog(
                                        context,
                                        title: 'Delete color variant?',
                                        message: 'Delete "${items[i].description}"?',
                                      );
                                      if (ok) await c.deleteVariant(items[i].id);
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
