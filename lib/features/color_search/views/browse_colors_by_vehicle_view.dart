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
import '../controllers/color_search_controller.dart';

class BrowseColorsByVehicleView extends StatefulWidget {
  const BrowseColorsByVehicleView({super.key});
  @override
  State<BrowseColorsByVehicleView> createState() => _BrowseColorsByVehicleViewState();
}

class _BrowseColorsByVehicleViewState extends State<BrowseColorsByVehicleView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<ColorSearchController>().loadVehicles());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Browse by Vehicle',
        subtitle: 'MAKE · MODEL · YEAR FILTER',
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'VEHICLE SPECIFICATION',
                    title: 'Select vehicle details',
                  ),
                  const SizedBox(height: 14),
                  IndustrialDropdown<String>(
                    label: '1. Vehicle Make',
                    hint: 'Choose manufacturer',
                    prefixIcon: Icons.factory_outlined,
                    value: c.make,
                    items: [for (final m in c.makes) DropdownMenuItem(value: m, child: Text(m))],
                    onChanged: c.selectMake,
                  ),
                  const SizedBox(height: 12),
                  IndustrialDropdown<String>(
                    label: '2. Vehicle Model',
                    hint: c.make == null ? 'Select a make first' : 'Choose model',
                    prefixIcon: Icons.directions_car_outlined,
                    value: c.model,
                    items: [for (final m in c.models) DropdownMenuItem(value: m, child: Text(m))],
                    onChanged: c.make == null ? null : c.selectModel,
                  ),
                  const SizedBox(height: 12),
                  IndustrialDropdown<String>(
                    label: '3. Model Year',
                    hint: c.model == null ? 'Select a model first' : 'Choose year',
                    prefixIcon: Icons.calendar_today_outlined,
                    value: c.year,
                    items: [for (final y in c.years) DropdownMenuItem(value: y, child: Text(y))],
                    onChanged: c.model == null ? null : c.selectYear,
                  ),
                  const SizedBox(height: 16),
                  OchrePrimaryButton(
                    label: 'Browse Factory Colors',
                    icon: Icons.palette_outlined,
                    busy: c.busy,
                    operational: true,
                    onPressed: (c.busy || c.year == null) ? null : c.browseColors,
                  ),
                ],
              ),
            ),
            if (c.error != null) ...[
              const SizedBox(height: 12),
              InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
            ],
            const SizedBox(height: 20),
            if (c.busy)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (c.vehicleSearched && c.vehicleResults.isEmpty)
              EmptyStateView(
                icon: Icons.palette_outlined,
                title: 'No colors recorded for this vehicle',
                subtitle: 'Request this vehicle color so an administrator can add a verified formula.',
                actionLabel: 'Request a formula',
                onAction: () => context.push('/request-formula'),
              )
            else if (c.vehicleResults.isNotEmpty) ...[
              SectionHeader(
                overline: '${c.make ?? ""} ${c.model ?? ""} ${c.year ?? ""}'.trim(),
                title: '${c.vehicleResults.length} factory color(s)',
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < c.vehicleResults.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                Material(
                  color: AppColors.pureWhite,
                  borderRadius: AppSpacing.cardBorderRadius,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/color/${c.vehicleResults[i].id}'),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: AppSpacing.cardBorderRadius,
                        border: Border.all(color: AppColors.warmBorder),
                      ),
                      child: Row(
                        children: [
                          ColorCodeBadge(code: c.vehicleResults[i].code, large: true),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.vehicleResults[i].name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.inkSecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
