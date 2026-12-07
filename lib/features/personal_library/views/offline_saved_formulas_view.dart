import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/formula_card.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/precision_scale_panel.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../paint_calculation_mixing/controllers/paint_calculation_mixing_controller.dart';
import '../../paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import '../controllers/personal_library_controller.dart';
import '../models/offline_formula_model.dart';

class OfflineSavedFormulasView extends StatefulWidget {
  const OfflineSavedFormulasView({super.key});
  @override
  State<OfflineSavedFormulasView> createState() => _OfflineSavedFormulasViewState();
}

class _OfflineSavedFormulasViewState extends State<OfflineSavedFormulasView> {
  bool _loading = true;
  String? _message;
  List<OfflineFormulaModel> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final c = context.read<PersonalLibraryController>();
    final uid = context.read<AccountAccessController>().user?.uid;
    await c.refreshOfflineState(uid: uid);
    final items = await c.offlineFormulas();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _toggle(bool v) async {
    await context.read<PersonalLibraryController>().setOfflineEnabled(v);
    if (!mounted) return;
    final items = await context.read<PersonalLibraryController>().offlineFormulas();
    if (!mounted) return;
    setState(() => _items = items);
  }

  Future<void> _sync() async {
    setState(() => _message = null);
    final c = context.read<PersonalLibraryController>();
    final msg = await c.syncOfflineRecords();
    final items = await c.offlineFormulas();
    if (!mounted) return;
    setState(() {
      _items = items;
      _message = msg;
    });
  }

  Future<void> _open(OfflineFormulaModel item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _OfflineFormulaPage(item: item)),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<PersonalLibraryController>();
    final pending = lib.pendingOfflineCount;
    final enabled = lib.isOfflineEnabled;
    final syncing = lib.offlineSyncing;

    return Scaffold(
      appBar: const IndustrialAppBar(title: 'Offline Formulas & Sync'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: _loading
          ? const BrandedLoadingView(label: 'Checking offline storage...')
          : ResponsivePageBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Allow offline access on this device',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: const Text(
                            'Downloaded formulas are stored per account and expire after 24 hours.',
                          ),
                          value: enabled,
                          onChanged: syncing ? null : _toggle,
                        ),
                        const Divider(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SectionHeader(title: 'Offline Outbox'),
                                  const SizedBox(height: 4),
                                  Text(
                                    pending == 0
                                        ? 'All mixing records are up to date.'
                                        : '$pending record(s) saved on this device only.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TechTag(
                              label: pending == 0 ? 'SYNCED' : '$pending PENDING',
                              backgroundColor:
                                  pending > 0 ? AppColors.ochreSoft : AppColors.successBg,
                              foregroundColor:
                                  pending > 0 ? AppColors.ochreInk : AppColors.success,
                              icon: pending == 0
                                  ? Icons.check_circle_outline
                                  : Icons.sync_problem_outlined,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (pending > 0 || syncing)
                          OchrePrimaryButton(
                            label: syncing
                                ? 'Synchronizing...'
                                : 'Synchronize Offline Records ($pending)',
                            icon: Icons.sync,
                            busy: syncing,
                            onPressed: syncing ? null : _sync,
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.successBg,
                              borderRadius: AppSpacing.controlBorderRadius,
                              border: Border.all(color: AppColors.successBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  size: 20,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'All records are synchronized.',
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppColors.success,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        if (_message != null) ...[
                          const SizedBox(height: 12),
                          InlineFeedbackBanner(
                            message: _message!,
                            tone: _message!.toLowerCase().contains('fail') ||
                                    _message!.toLowerCase().contains('waiting')
                                ? FeedbackTone.warning
                                : FeedbackTone.info,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Downloaded Formulas (${_items.length})',
                  ),
                  const SizedBox(height: 10),
                  if (_items.isEmpty)
                    SurfaceCard(
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              color: AppColors.petrolTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.download_for_offline_outlined,
                              size: 26,
                              color: AppColors.petrolPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No offline formulas downloaded',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Enable offline access above, open any export-allowed formula, and tap "Offline 24h".',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          PetrolPrimaryButton(
                            label: 'Browse Formulas',
                            icon: Icons.search,
                            onPressed: () => context.push('/search-code'),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < _items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      FormulaCard(
                        colorCode: _items[i].formula.colorCode,
                        brandAndLine:
                            '${_items[i].formula.brandName} ${_items[i].formula.productLineName}'
                                .trim(),
                        variantName: _items[i].formula.variantName,
                        version: _items[i].formula.version,
                        isDemo: _items[i].formula.isDemo,
                        onTap: () => _open(_items[i]),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            TechTag(
                              label: _items[i].remainingLabel,
                              backgroundColor: _items[i].remaining.isNegative
                                  ? AppColors.errorBg
                                  : AppColors.infoBg,
                              foregroundColor: _items[i].remaining.isNegative
                                  ? AppColors.error
                                  : AppColors.info,
                              icon: Icons.timer_outlined,
                            ),
                            const SizedBox(height: 6),
                            const Icon(Icons.chevron_right, color: AppColors.inkSecondary),
                          ],
                        ),
                      ),
                    ],
                ],
              ),
            ),
    );
  }
}

class _OfflineFormulaPage extends StatelessWidget {
  const _OfflineFormulaPage({required this.item});
  final OfflineFormulaModel item;

  @override
  Widget build(BuildContext context) {
    final f = item.formula;
    final expired = item.remaining.isNegative;

    return Scaffold(
      appBar: IndustrialAppBar(
        title: 'Offline Formula',
        subtitle: item.remainingLabel.toUpperCase(),
      ),
      bottomNavigationBar: StickyBottomActionBar(
        child: OchrePrimaryButton(
          label: expired ? 'Offline Copy Expired' : 'Open Offline Calculator',
          icon: Icons.calculate_outlined,
          operational: true,
          onPressed: expired
              ? null
              : () {
                  context.read<PaintCalculationMixingController>().useLoaded(f, item.productLine);
                  context.push('/calculate-offline');
                },
        ),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (f.isDemo) ...[
              const DemoDataBanner(),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.petrolDeep,
                borderRadius: AppSpacing.cardBorderRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ColorCodeBadge(code: f.colorCode, large: true),
                      TechTag(
                        label: 'v${f.version}',
                        backgroundColor: AppColors.petrolPrimary,
                        foregroundColor: AppColors.pureWhite,
                      ),
                      TechTag(
                        label: item.remainingLabel,
                        backgroundColor: expired ? AppColors.errorBg : AppColors.infoBg,
                        foregroundColor: expired ? AppColors.error : AppColors.info,
                        icon: Icons.timer_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${f.brandName} ${f.productLineName}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.pureWhite,
                        ),
                  ),
                  if (f.variantName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Variant: ${f.variantName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.pureWhite.withValues(alpha: 0.85),
                          ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Source: ${f.source}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.darkInkSecondary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Base Components'),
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
            const SizedBox(height: 16),
            DestructiveButton(
              label: 'Remove offline download',
              icon: Icons.delete_outline,
              outlined: true,
              onPressed: () async {
                await context.read<PersonalLibraryController>().removeOfflineFormula(f.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
