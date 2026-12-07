import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/colorcode_logo.dart';
import '../../../core/widgets/formula_card.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../../core/widgets/status_chip.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';
import '../models/saved_formula_model.dart';

class ViewDashboardView extends StatefulWidget {
  const ViewDashboardView({super.key});

  @override
  State<ViewDashboardView> createState() => _ViewDashboardViewState();
}

class _ViewDashboardViewState extends State<ViewDashboardView> {
  final _quickCode = TextEditingController();
  String? _syncedUid;

  @override
  void dispose() {
    _quickCode.dispose();
    super.dispose();
  }

  void _ensureOfflineLoaded(String? uid) {
    if (_syncedUid == uid) return;
    _syncedUid = uid;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PersonalLibraryController>().ensureOfflineStateLoaded(uid);
    });
  }

  void _runQuickSearch() {
    final code = _quickCode.text.trim();
    if (code.isEmpty) {
      context.push('/search-code');
    } else {
      context.push('/search-code?code=${Uri.encodeQueryComponent(code.toUpperCase())}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AccountAccessController>();
    final lib = context.watch<PersonalLibraryController>();
    final user = auth.user;
    _ensureOfflineLoaded(user?.uid);

    final firstName = (user?.name ?? '').trim().split(' ').first;
    final pendingCount = lib.pendingOfflineCount;

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.petrolDeep,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: SafeArea(
                bottom: false,
                child: ResponsivePageBody(
                  shrinkHeight: true,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Compact Branded Header
                      Row(
                        children: [
                          const ColorCodeLogo(
                            variant: ColorCodeLogoVariant.symbolDark,
                            height: AppBranding.headerSymbolSize,
                            semanticLabel: 'ColorCode symbol',
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ColorCode',
                                  style: AppTypography.labelBadge.copyWith(
                                    color: AppColors.ochreAccent,
                                    fontSize: 11,
                                  ),
                                ),
                                Text(
                                  firstName.isNotEmpty ? 'Hi, $firstName' : 'Paint Workshop',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        color: AppColors.pureWhite,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => context.push('/profile'),
                            child: Tooltip(
                              message: 'My profile',
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppColors.petrolMid,
                                  backgroundImage:
                                      (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                                          ? NetworkImage(user.photoUrl!)
                                          : null,
                                  child: (user?.photoUrl == null || user!.photoUrl!.isEmpty)
                                      ? const Icon(
                                          Icons.person,
                                          size: 22,
                                          color: AppColors.pureWhite,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // 2. Prominent Factory Paint Code Search + Single Primary OCR Scan Button
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _quickCode,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _runQuickSearch(),
                              style: AppTypography.monoValue.copyWith(
                                fontSize: 15,
                                color: AppColors.inkPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Factory code (e.g. 040)...',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppColors.petrolPrimary,
                                  size: 22,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: 'Search code',
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.petrolPrimary,
                                  ),
                                  onPressed: _runQuickSearch,
                                ),
                                filled: true,
                                fillColor: AppColors.pureWhite,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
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
                          const SizedBox(width: 10),
                          Tooltip(
                            message: 'Scan paint code label',
                            child: SizedBox(
                              height: AppSpacing.operationalButtonHeight,
                              width: AppSpacing.operationalButtonHeight,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.ochreAccent,
                                  foregroundColor: AppColors.petrolDeep,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppSpacing.controlBorderRadius,
                                  ),
                                ),
                                onPressed: () => context.push('/scan-code'),
                                child: const Icon(Icons.document_scanner_outlined, size: 24),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsivePageBody(
              shrinkHeight: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Authoritative pending offline notification — shown ONLY when pendingCount > 0
                  if (pendingCount > 0) ...[
                    Material(
                      color: AppColors.ochreSoft,
                      borderRadius: AppSpacing.controlBorderRadius,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/library/offline'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: AppSpacing.controlBorderRadius,
                            border: Border.all(color: AppColors.ochreAccent),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.sync_problem_outlined,
                                size: 20,
                                color: AppColors.ochreInk,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '$pendingCount offline mixing record(s) waiting to sync',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.ochreInk,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: AppColors.ochreInk,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Uniform 2x2 Quick-Action Grid (no duplicate Scan card)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.directions_car_outlined,
                            label: 'By Vehicle',
                            caption: 'Make & year',
                            onTap: () => context.push('/browse-vehicle'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.bookmark_outline,
                            label: 'Saved Formulas',
                            caption: 'Your bookmarks',
                            onTap: () => context.push('/library/saved'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.location_searching_outlined,
                            label: 'Code Guide',
                            caption: 'Plate locator',
                            onTap: () => context.push('/code-guide'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.help_outline,
                            label: 'Request Code',
                            caption: 'Missing formula',
                            onTap: () => context.push('/request-formula'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Recent Formulas',
                    trailing: TextButton(
                      onPressed: () => context.push('/library/recent'),
                      child: const Text('See all'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<SavedFormulaModel>>(
                    stream: lib.recent(limit: 3),
                    builder: (_, s) {
                      if (s.hasError) {
                        return InlineFeedbackBanner(
                          message: '${s.error}',
                          tone: FeedbackTone.error,
                        );
                      }
                      if (!s.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      }
                      final items = s.data!;
                      if (items.isEmpty) {
                        return SurfaceCard(
                          child: Row(
                            children: [
                              const Icon(Icons.history, color: AppColors.inkMuted),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Open any formula and it appears here for quick access.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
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
                              isDemo: items[i].isDemo,
                              onTap: () => context.push('/formula/${items[i].id}'),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Latest Paint Jobs',
                    trailing: TextButton(
                      onPressed: () => context.push('/library/jobs'),
                      child: const Text('History'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<PaintJobModel>>(
                    stream: lib.jobs(limit: 3),
                    builder: (_, s) {
                      if (s.hasError) {
                        return InlineFeedbackBanner(
                          message: '${s.error}',
                          tone: FeedbackTone.error,
                        );
                      }
                      if (!s.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      }
                      final items = s.data!;
                      if (items.isEmpty) {
                        return SurfaceCard(
                          child: Row(
                            children: [
                              const Icon(Icons.work_history_outlined, color: AppColors.inkMuted),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'No paint jobs logged yet.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: items[i].isMixing
                                        ? AppColors.petrolTint
                                        : AppColors.ochreSoft,
                                    borderRadius: AppSpacing.controlBorderRadius,
                                  ),
                                  child: Icon(
                                    items[i].isMixing
                                        ? Icons.science_outlined
                                        : Icons.format_paint_outlined,
                                    color: items[i].isMixing
                                        ? AppColors.petrolPrimary
                                        : AppColors.ochreInk,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  items[i].title.isEmpty ? 'Paint job' : items[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      StatusChip(status: items[i].type),
                                      Text(
                                        items[i].dateLabel,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.inkSecondary,
                                ),
                                onTap: () => context.push('/jobs/${items[i].id}'),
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
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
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
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.cardBorderRadius,
            border: Border.all(color: AppColors.warmBorder, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.petrolTint,
                  borderRadius: AppSpacing.controlBorderRadius,
                ),
                child: Icon(icon, color: AppColors.petrolPrimary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
