import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../formula_code_guide/models/paint_brand_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../controllers/administration_controller.dart';

class ManagePaintBrandsView extends StatefulWidget {
  const ManagePaintBrandsView({super.key});
  @override
  State<ManagePaintBrandsView> createState() => _ManagePaintBrandsViewState();
}

class _ManagePaintBrandsViewState extends State<ManagePaintBrandsView> {
  final _brand = TextEditingController();
  final _line = TextEditingController();
  final _reducer = TextEditingController();
  final _hardener = TextEditingController();
  final _tds = TextEditingController();
  String? _brandId;

  @override
  void dispose() {
    _brand.dispose();
    _line.dispose();
    _reducer.dispose();
    _hardener.dispose();
    _tds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AdministrationController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const IndustrialAppBar(
          title: 'Paint Brands & Lines',
          subtitle: 'ADMIN · TDS RATIOS',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Paint Brands'),
              Tab(text: 'Product Lines & TDS'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Paint Brands
            ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'MANUFACTURER',
                          title: 'Add Paint Brand',
                        ),
                        const SizedBox(height: 12),
                        IndustrialTextField(
                          controller: _brand,
                          label: 'Brand name *',
                          hint: 'e.g. PPG, Standox, Nippon',
                          textInputAction: TextInputAction.done,
                          enabled: !c.busy,
                        ),
                        const SizedBox(height: 12),
                        OchrePrimaryButton(
                          label: 'Add Paint Brand',
                          icon: Icons.add,
                          busy: c.busy,
                          onPressed: c.busy
                              ? null
                              : () async {
                                  if (_brand.text.trim().isEmpty) return;
                                  if (await c.addBrand(_brand.text.trim())) _brand.clear();
                                },
                        ),
                        if (c.error != null) ...[
                          const SizedBox(height: 10),
                          InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(overline: 'BRANDS', title: 'Registered Paint Brands'),
                  const SizedBox(height: 10),
                  StreamBuilder<List<PaintBrandModel>>(
                    stream: c.brands,
                    builder: (_, snap) {
                      if (snap.hasError) {
                        return InlineFeedbackBanner(
                          message: '${snap.error}',
                          tone: FeedbackTone.error,
                        );
                      }
                      if (!snap.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final items = snap.data!;
                      if (items.isEmpty) {
                        return const EmptyStateView(
                          icon: Icons.factory_outlined,
                          title: 'No paint brands yet',
                          subtitle: 'Add a paint manufacturer above before adding product lines.',
                        );
                      }
                      return SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.factory_outlined),
                                title: Text(items[i].name),
                                trailing: IconButton(
                                  tooltip: 'Delete brand',
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  onPressed: () async {
                                    final ok = await showConfirmDeleteDialog(
                                      context,
                                      title: 'Delete paint brand?',
                                      message: 'Delete "${items[i].name}" from paint brands?',
                                    );
                                    if (ok) await c.deleteBrand(items[i].id);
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
            // Tab 2: Product Lines & TDS Ratios
            ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const InlineFeedbackBanner(
                    message:
                        'Reducer and hardener ratios are parts per 1 part of paint from the brand\'s TDS. A non-empty TDS source is required to unlock guided mixing.',
                    tone: FeedbackTone.info,
                  ),
                  const SizedBox(height: 14),
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'PRODUCT LINE CONFIGURATION',
                          title: 'Add Product Line',
                        ),
                        const SizedBox(height: 12),
                        StreamBuilder<List<PaintBrandModel>>(
                          stream: c.brands,
                          builder: (_, s) {
                            final list = s.data ?? [];
                            return IndustrialDropdown<String>(
                              label: 'Select Paint Brand',
                              hint: 'Choose brand',
                              prefixIcon: Icons.factory_outlined,
                              value: list.any((b) => b.id == _brandId) ? _brandId : null,
                              items: [
                                for (final b in list)
                                  DropdownMenuItem(value: b.id, child: Text(b.name)),
                              ],
                              onChanged: (v) => setState(() => _brandId = v),
                            );
                          },
                        ),
                        if (_brandId != null) ...[
                          const SizedBox(height: 12),
                          IndustrialTextField(
                            controller: _line,
                            label: 'Product line name *',
                            hint: 'e.g. Basecoat 2K',
                            textInputAction: TextInputAction.next,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 12),
                          IndustrialTextField(
                            controller: _reducer,
                            label: 'Reducer ratio (parts per 1 part paint) *',
                            hint: '0.5',
                            isMonospace: true,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 12),
                          IndustrialTextField(
                            controller: _hardener,
                            label: 'Hardener ratio (parts per 1 part paint) *',
                            hint: '0.25',
                            isMonospace: true,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 10),
                          IndustrialTextField(
                            controller: _tds,
                            label: 'TDS source reference',
                            hint: 'e.g. PPG Deltron TDS-2025',
                            prefixIcon: Icons.verified_outlined,
                            enabled: !c.busy,
                          ),
                          const SizedBox(height: 14),
                          OchrePrimaryButton(
                            label: 'Add Product Line',
                            icon: Icons.add,
                            busy: c.busy,
                            onPressed: c.busy
                                ? null
                                : () async {
                                    final r = double.tryParse(_reducer.text.trim());
                                    final h = double.tryParse(_hardener.text.trim());
                                    if (_line.text.trim().isEmpty || r == null || h == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Enter a line name and valid numeric reducer/hardener ratios.'),
                                        ),
                                      );
                                      return;
                                    }
                                    final ok = await c.addProductLine(
                                      _brandId!,
                                      _line.text.trim(),
                                      reducerRatio: r,
                                      hardenerRatio: h,
                                      tdsSource: _tds.text.trim(),
                                    );
                                    if (ok) {
                                      _line.clear();
                                      _reducer.clear();
                                      _hardener.clear();
                                      _tds.clear();
                                    }
                                  },
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_brandId != null) ...[
                    const SizedBox(height: 20),
                    const SectionHeader(
                      overline: 'BRAND PRODUCT LINES',
                      title: 'Configured Lines',
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<List<ProductLineModel>>(
                      stream: c.productLines(_brandId!),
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
                            icon: Icons.layers_outlined,
                            title: 'No product lines for this brand',
                            subtitle: 'Add a product line with TDS ratios above.',
                          );
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              SurfaceCard(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            items[i].name,
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: [
                                              TechTag(label: 'REDUCER ${items[i].reducerRatio}'),
                                              TechTag(label: 'HARDENER ${items[i].hardenerRatio}'),
                                              if (items[i].tdsSource.trim().isNotEmpty)
                                                TechTag(
                                                  label: 'TDS: ${items[i].tdsSource}',
                                                  backgroundColor: AppColors.successBg,
                                                  foregroundColor: AppColors.success,
                                                  icon: Icons.verified_outlined,
                                                )
                                              else
                                                const TechTag(
                                                  label: 'NO TDS (MIXING BLOCKED)',
                                                  backgroundColor: AppColors.errorBg,
                                                  foregroundColor: AppColors.error,
                                                  icon: Icons.lock_outline,
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete product line',
                                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                      onPressed: () async {
                                        final ok = await showConfirmDeleteDialog(
                                          context,
                                          title: 'Delete product line?',
                                          message: 'Delete "${items[i].name}"?',
                                        );
                                        if (ok) await c.deleteProductLine(items[i].id);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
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
