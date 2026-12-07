import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/color_search_controller.dart';

class SearchByFactoryColorCodeView extends StatefulWidget {
  const SearchByFactoryColorCodeView({super.key, this.initialCode});
  final String? initialCode;
  @override
  State<SearchByFactoryColorCodeView> createState() => _SearchByFactoryColorCodeViewState();
}

class _SearchByFactoryColorCodeViewState extends State<SearchByFactoryColorCodeView> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode?.trim() ?? '';
    if (code.isNotEmpty) {
      _code.text = code;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => context.read<ColorSearchController>().searchByCode(code));
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();

    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Search Color Code',
        subtitle: 'PREFIX FACTORY LOOKUP',
        showAccentLine: false,
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: Column(
        children: [
          // Pinned Deep Petrol Teal search header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.petrolDeep,
              border: Border(bottom: BorderSide(color: AppColors.ochreAccent, width: 2)),
            ),
            child: ResponsivePageBody(
              shrinkHeight: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _code,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (v) => c.searchByCode(v),
                          onChanged: (_) => setState(() {}),
                          style: AppTypography.monoLarge.copyWith(
                            fontSize: 16,
                            color: AppColors.inkPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Code (e.g. 040, NH-731P)',
                            prefixIcon: const Icon(Icons.search, color: AppColors.petrolPrimary),
                            suffixIcon: _code.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear code',
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      _code.clear();
                                      setState(() {});
                                    },
                                  ),
                            filled: true,
                            fillColor: AppColors.pureWhite,
                            border: OutlineInputBorder(
                              borderRadius: AppSpacing.controlBorderRadius,
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppSpacing.controlBorderRadius,
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppSpacing.controlBorderRadius,
                              borderSide: const BorderSide(
                                color: AppColors.ochreAccent,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: AppSpacing.standardControlHeight,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.ochreAccent,
                            foregroundColor: AppColors.petrolDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: c.busy ? null : () => c.searchByCode(_code.text),
                          child: c.busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.petrolDeep,
                                  ),
                                )
                              : const Icon(Icons.search, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(
                          Icons.document_scanner_outlined,
                          size: 16,
                          color: AppColors.ochreAccent,
                        ),
                        label: const Text(
                          'Scan Paint Label',
                          style: TextStyle(color: AppColors.pureWhite),
                        ),
                        backgroundColor: AppColors.petrolPrimary,
                        side: const BorderSide(color: AppColors.petrolMid),
                        onPressed: () => context.push('/scan-code'),
                      ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.directions_car_outlined,
                          size: 16,
                          color: AppColors.petrolTint,
                        ),
                        label: const Text(
                          'Browse by Vehicle',
                          style: TextStyle(color: AppColors.pureWhite),
                        ),
                        backgroundColor: AppColors.petrolPrimary,
                        side: const BorderSide(color: AppColors.petrolMid),
                        onPressed: () => context.push('/browse-vehicle'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (c.error != null) ...[
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                    const SizedBox(height: 12),
                  ],
                  if (c.busy)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (!c.codeSearched)
                    const EmptyStateView(
                      icon: Icons.tag,
                      title: 'Lookup a factory color code',
                      subtitle:
                          'Prefix matching is supported — typing "04" will match codes like "040". Or scan the vehicle paint plate.',
                    )
                  else if (c.codeResults.isEmpty)
                    EmptyStateView(
                      icon: Icons.search_off_outlined,
                      title: 'No matching color found',
                      subtitle:
                          'Check the code spelling, try browsing by vehicle make/year, or submit a missing formula request.',
                      actionLabel: 'Request a formula',
                      onAction: () => context.push('/request-formula'),
                    )
                  else ...[
                    SectionHeader(
                      overline: 'MATCHING FACTORY COLORS',
                      title: '${c.codeResults.length} result(s)',
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < c.codeResults.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _FactoryColorResultCard(
                        code: c.codeResults[i].code,
                        name: c.codeResults[i].name,
                        vehicleCount: c.codeResults[i].vehicleIds.length,
                        onTap: () => context.push('/color/${c.codeResults[i].id}'),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactoryColorResultCard extends StatelessWidget {
  const _FactoryColorResultCard({
    required this.code,
    required this.name,
    required this.vehicleCount,
    required this.onTap,
  });

  final String code;
  final String name;
  final int vehicleCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pureWhite,
      borderRadius: AppSpacing.cardBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.cardBorderRadius,
            border: Border.all(color: AppColors.warmBorder),
          ),
          child: Row(
            children: [
              ColorCodeBadge(code: code, large: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Factory Color' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicleCount == 0
                          ? 'Tap to view variants & formulas'
                          : '$vehicleCount linked vehicle${vehicleCount == 1 ? '' : 's'}',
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
  }
}
