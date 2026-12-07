import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/colorcode_logo.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../account_access/controllers/account_access_controller.dart';

class AdministrationMenuView extends StatelessWidget {
  const AdministrationMenuView({super.key});

  static const _catalogModules = [
    _AdminModule(
      code: '01',
      title: 'Vehicles',
      subtitle: 'Make, model & year',
      icon: Icons.directions_car_outlined,
      route: '/admin/vehicles',
    ),
    _AdminModule(
      code: '02',
      title: 'Brands & Lines',
      subtitle: 'TDS & mix ratios',
      icon: Icons.factory_outlined,
      route: '/admin/brands',
    ),
    _AdminModule(
      code: '03',
      title: 'Color Variants',
      subtitle: 'Codes & swatches',
      icon: Icons.palette_outlined,
      route: '/admin/variants',
    ),
    _AdminModule(
      code: '04',
      title: 'Formulas',
      subtitle: 'Author new drafts',
      icon: Icons.science_outlined,
      route: '/admin/formulas',
    ),
  ];

  static const _governanceModules = [
    _AdminModule(
      code: '05',
      title: 'Verify & Publish',
      subtitle: 'Approval pipeline',
      icon: Icons.verified_outlined,
      route: '/admin/verify',
      highlight: true,
    ),
    _AdminModule(
      code: '06',
      title: 'Requests',
      subtitle: 'Missing formulas',
      icon: Icons.assignment_outlined,
      route: '/admin/requests',
    ),
    _AdminModule(
      code: '07',
      title: 'Reviews',
      subtitle: 'Feedback & reports',
      icon: Icons.rate_review_outlined,
      route: '/admin/reviews',
    ),
    _AdminModule(
      code: '08',
      title: 'User Accounts',
      subtitle: 'Status & audit log',
      icon: Icons.manage_accounts_outlined,
      route: '/admin/users',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AccountAccessController>();
    final user = auth.user;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.petrolDeep,
                border: Border(bottom: BorderSide(color: AppColors.ochreAccent, width: 2.5)),
              ),
              child: SafeArea(
                bottom: false,
                child: ResponsivePageBody(
                  shrinkHeight: true,
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
                  child: Row(
                    children: [
                      const ColorCodeLogo(
                        variant: ColorCodeLogoVariant.reverse,
                        height: AppBranding.minFullLogoHeight,
                        semanticLabel: 'ColorCode administration logo',
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const TechTag(
                              label: 'ADMIN CONSOLE',
                              backgroundColor: AppColors.ochreAccent,
                              foregroundColor: AppColors.petrolDeep,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.name.isNotEmpty == true ? user!.name : (user?.email ?? ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.darkInkSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Account options',
                        icon: const Icon(Icons.more_vert, color: AppColors.pureWhite),
                        onSelected: (value) {
                          if (value == 'profile') {
                            context.push('/profile');
                          } else if (value == 'logout') {
                            context.read<AccountAccessController>().logOut();
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'profile',
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.person_outline),
                              title: Text('My profile'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'logout',
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.logout, color: AppColors.error),
                              title: Text('Log out', style: TextStyle(color: AppColors.error)),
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
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth >= 310;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        overline: 'MASTER DATA',
                        title: 'Catalog & Formulas',
                      ),
                      const SizedBox(height: 12),
                      _MobileModuleList(modules: _catalogModules, twoCols: twoCols),
                      const SizedBox(height: 24),
                      const SectionHeader(
                        overline: 'GOVERNANCE & SUPPORT',
                        title: 'Verification & Moderation',
                      ),
                      const SizedBox(height: 12),
                      _MobileModuleList(modules: _governanceModules, twoCols: twoCols),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminModule {
  const _AdminModule({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.highlight = false,
  });

  final String code;
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final bool highlight;
}

/// Mobile-first 2-column action grid using intrinsic rows (never clips under Android font scaling).
class _MobileModuleList extends StatelessWidget {
  const _MobileModuleList({required this.modules, required this.twoCols});
  final List<_AdminModule> modules;
  final bool twoCols;

  @override
  Widget build(BuildContext context) {
    if (!twoCols) {
      return Column(
        children: [
          for (var i = 0; i < modules.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _ModuleCard(module: modules[i]),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < modules.length; i += 2) {
      final first = modules[i];
      final second = (i + 1 < modules.length) ? modules[i + 1] : null;
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _ModuleCard(module: first)),
              const SizedBox(width: 10),
              Expanded(child: second == null ? const SizedBox() : _ModuleCard(module: second)),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module});
  final _AdminModule module;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pureWhite,
      borderRadius: AppSpacing.cardBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(module.route),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.cardBorderRadius,
            border: Border.all(
              color: module.highlight ? AppColors.ochreAccent : AppColors.warmBorder,
              width: module.highlight ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: module.highlight ? AppColors.ochreSoft : AppColors.petrolTint,
                      borderRadius: AppSpacing.controlBorderRadius,
                    ),
                    child: Icon(
                      module.icon,
                      color: module.highlight ? AppColors.ochreInk : AppColors.petrolPrimary,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    module.code,
                    style: AppTypography.labelBadge.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    module.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
