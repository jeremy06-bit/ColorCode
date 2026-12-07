import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/formula_code_guide_controller.dart';
import '../models/code_guide_model.dart';

class ViewCodeLocationGuideView extends StatefulWidget {
  const ViewCodeLocationGuideView({super.key});
  @override
  State<ViewCodeLocationGuideView> createState() => _ViewCodeLocationGuideViewState();
}

class _ViewCodeLocationGuideViewState extends State<ViewCodeLocationGuideView> {
  late final Future<List<CodeGuideModel>> _future =
      context.read<FormulaCodeGuideController>().fetchGuides();
  String? _make;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Code Location Guide',
        subtitle: 'PAINT PLATE LOCATOR',
      ),
      body: FutureBuilder<List<CodeGuideModel>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorStateView(message: '${snap.error}');
          }
          final guides = snap.data ?? [];
          if (guides.isEmpty) {
            return EmptyStateView(
              icon: Icons.location_searching_outlined,
              title: 'No location guides recorded',
              subtitle:
                  'Check the vehicle owner\'s manual, door jambs, or browse factory colors directly by vehicle.',
              actionLabel: 'Browse by vehicle',
              onAction: () => context.push('/browse-vehicle'),
            );
          }

          CodeGuideModel? selected;
          for (final g in guides) {
            if (g.make == _make) selected = g;
          }

          return ResponsivePageBody(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        overline: 'MANUFACTURER',
                        title: 'Select vehicle make',
                      ),
                      const SizedBox(height: 12),
                      IndustrialDropdown<String>(
                        label: 'Vehicle make',
                        hint: 'Choose a manufacturer',
                        prefixIcon: Icons.directions_car_outlined,
                        value: selected?.make,
                        items: [
                          for (final g in guides)
                            DropdownMenuItem(value: g.make, child: Text(g.make)),
                        ],
                        onChanged: (v) => setState(() => _make = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (selected != null) ...[
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          overline: selected.make.toUpperCase(),
                          title: 'Where to find the paint plate',
                        ),
                        const SizedBox(height: 10),
                        Text(
                          selected.location,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (selected.imageUrl != null && selected.imageUrl!.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          SafeNetworkImage(
                            url: selected.imageUrl!,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            borderRadius: AppSpacing.controlBorderRadius,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const InlineFeedbackBanner(
                  message:
                      'Plate location can vary by model and production year. If the plate is missing or unreadable, browse colors by vehicle instead.',
                  tone: FeedbackTone.info,
                ),
                const SizedBox(height: 12),
                IndustrialOutlinedButton(
                  label: 'Browse colors by vehicle',
                  icon: Icons.directions_car_outlined,
                  onPressed: () => context.push('/browse-vehicle'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
