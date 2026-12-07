import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/formula_card.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/color_search_controller.dart';
import '../models/color_variant_model.dart';
import '../models/factory_color_model.dart';

class ColorVariantFinderView extends StatefulWidget {
  const ColorVariantFinderView({super.key, required this.colorId});
  final String colorId;

  @override
  State<ColorVariantFinderView> createState() => _ColorVariantFinderViewState();
}

class _ColorVariantFinderViewState extends State<ColorVariantFinderView> {
  String? _selectedVariantId;

  @override
  Widget build(BuildContext context) {
    final c = context.read<ColorSearchController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Color Variant Finder',
        subtitle: 'SWATCHES & PUBLISHED FORMULAS',
      ),
      body: FutureBuilder<FactoryColorModel?>(
        future: c.getColor(widget.colorId),
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorStateView(message: '${snap.error}');
          }
          final color = snap.data;
          if (color == null) {
            return const EmptyStateView(
              icon: Icons.palette_outlined,
              title: 'Color not found',
              subtitle: 'This factory color record may have been removed.',
            );
          }

          return ResponsivePageBody(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Hero Factory Color card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.petrolDeep,
                    borderRadius: AppSpacing.cardBorderRadius,
                    border: Border.all(color: AppColors.petrolMid),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ColorCodeBadge(code: color.code, large: true),
                          const Spacer(),
                          TechTag(
                            label:
                                '${color.vehicleIds.length} VEHICLE${color.vehicleIds.length == 1 ? '' : 'S'}',
                            backgroundColor: AppColors.petrolPrimary,
                            foregroundColor: AppColors.pureWhite,
                            icon: Icons.directions_car_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        color.name,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: AppColors.pureWhite,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const InlineFeedbackBanner(
                  message:
                      'Digital swatches are references only. Lighting and vehicle paint aging affect appearance — a spray-out test may still be needed.',
                  tone: FeedbackTone.info,
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  overline: 'SHADE VARIATIONS',
                  title: 'Recorded Variants',
                  trailing: _selectedVariantId == null
                      ? null
                      : TextButton(
                          onPressed: () => setState(() => _selectedVariantId = null),
                          child: const Text('Show all'),
                        ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<List<ColorVariantModel>>(
                  stream: c.variants(widget.colorId),
                  builder: (_, s) {
                    if (s.hasError) {
                      return InlineFeedbackBanner(message: '${s.error}', tone: FeedbackTone.error);
                    }
                    final items = s.data ?? [];
                    if (items.isEmpty) {
                      return SurfaceCard(
                        child: Text(
                          'No shade variants recorded for this factory color.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    return SizedBox(
                      height: 146,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final v = items[idx];
                          final selected = _selectedVariantId == v.id;
                          return InkWell(
                            borderRadius: AppSpacing.cardBorderRadius,
                            onTap: () => setState(
                              () => _selectedVariantId = selected ? null : v.id,
                            ),
                            child: Container(
                              width: 148,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.pureWhite,
                                borderRadius: AppSpacing.cardBorderRadius,
                                border: Border.all(
                                  color: selected ? AppColors.ochreAccent : AppColors.warmBorder,
                                  width: selected ? 2.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: AppSpacing.controlBorderRadius,
                                      child: v.swatchUrl == null || v.swatchUrl!.isEmpty
                                          ? Container(
                                              width: double.infinity,
                                              color: AppColors.warmSurface,
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                Icons.palette_outlined,
                                                color: AppColors.inkMuted,
                                              ),
                                            )
                                          // Never recolor actual automotive paint swatches
                                          : SafeNetworkImage(
                                              url: v.swatchUrl!,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    v.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                          color: AppColors.inkPrimary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                OchrePrimaryButton(
                  label: 'Select Paint Brand & Product Line',
                  icon: Icons.format_color_fill,
                  operational: true,
                  onPressed: () => context.push('/color/${widget.colorId}/select'),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  overline: 'VERIFIED CATALOG',
                  title: 'Published Formulas',
                  trailing: _selectedVariantId != null
                      ? Text(
                          'FILTERED',
                          style: AppTypography.labelBadge.copyWith(color: AppColors.ochreHover),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                StreamBuilder<List<PaintFormulaModel>>(
                  stream: c.publishedFormulas(widget.colorId),
                  builder: (_, s) {
                    if (s.hasError) {
                      return InlineFeedbackBanner(message: '${s.error}', tone: FeedbackTone.error);
                    }
                    if (!s.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final all = s.data!;
                    final items = _selectedVariantId == null
                        ? all
                        : all.where((f) => f.variantId == _selectedVariantId).toList();
                    if (all.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.science_outlined,
                        title: 'No published formula yet',
                        subtitle: 'Submit a formula request and our administrators will review it.',
                        actionLabel: 'Request a formula',
                        onAction: () => context.push('/request-formula'),
                      );
                    }
                    if (items.isEmpty) {
                      return SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No published formula matches the selected variant filter.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() => _selectedVariantId = null),
                              child: const Text('Show all published formulas'),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          FormulaCard(
                            colorCode: items[i].colorCode,
                            brandAndLine:
                                '${items[i].brandName} ${items[i].productLineName}'.trim(),
                            variantName: items[i].variantName,
                            version: items[i].version,
                            metaText: 'Source: ${items[i].source}',
                            isDemo: items[i].isDemo,
                            onTap: () => context.push('/formula/${items[i].id}'),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
