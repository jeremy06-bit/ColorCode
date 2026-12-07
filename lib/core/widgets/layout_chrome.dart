import 'dart:typed_data';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_branding.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'colorcode_logo.dart';
import 'dialogs/industrial_bottom_sheet.dart';
import 'industrial_inputs.dart';

export 'dialogs/industrial_bottom_sheet.dart';
export 'dialogs/industrial_dialog.dart';

/// Centers page content on wider viewports while keeping a mobile-app proportioned column.
/// Set [shrinkHeight] to true when placed inside loose-but-finite height parents
/// (headers, slivers, or bottom bars) so Align never expands vertically.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
    this.shrinkHeight = false,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: shrinkHeight ? 1.0 : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
  }
}

/// Safe sticky bottom action bar for Scaffold.bottomNavigationBar.
/// Always uses [heightFactor: 1.0] so it sizes strictly to its action controls
/// and NEVER expands over Scaffold.body.
class StickyBottomActionBar extends StatelessWidget {
  const StickyBottomActionBar({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pureWhite,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.warmBorder, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Crisp white surface container with 1dp warm border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.backgroundColor = AppColors.pureWhite,
    this.borderColor = AppColors.warmBorder,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );
  }
}

/// Consistent section header with optional overline, title, and trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.overline,
    this.trailing,
  });

  final String title;
  final String? overline;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (overline != null) ...[
                Text(overline!.toUpperCase(), style: AppTypography.sectionOverline),
                const SizedBox(height: 2),
              ],
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Centered empty state with 64dp petrol-tinted icon circle and optional Ochre CTA.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.petrolTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: AppColors.petrolPrimary),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                OchrePrimaryButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  fullWidth: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Branded loading indicator displaying the official ColorCode symbol.
class BrandedLoadingView extends StatelessWidget {
  const BrandedLoadingView({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ColorCodeLogo(
              variant: ColorCodeLogoVariant.autoSymbol,
              height: AppBranding.loadingSymbolSize,
              semanticLabel: 'ColorCode loading',
            ),
            const SizedBox(height: 16),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            if (label != null) ...[
              const SizedBox(height: 10),
              Text(label!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Consistent error state display for StreamBuilder / FutureBuilder failures.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    this.title = 'Unable to load data',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SurfaceCard(
            borderColor: AppColors.errorBorder,
            backgroundColor: AppColors.errorBg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 36, color: AppColors.error),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.error),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Safe network image with graceful loading spinner and broken-image fallback.
class SafeNetworkImage extends StatelessWidget {
  const SafeNetworkImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final img = Image.network(
      url,
      height: height,
      width: width,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: height ?? 120,
          width: width,
          color: AppColors.warmSurface,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, _, _) => Container(
        height: height ?? 120,
        width: width,
        color: AppColors.warmSurface,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, color: AppColors.inkMuted, size: 26),
            SizedBox(height: 4),
            Text(
              'Image unavailable',
              style: TextStyle(fontSize: 11, color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );

    if (borderRadius == null) return img;
    return ClipRRect(borderRadius: borderRadius!, child: img);
  }
}

/// Styled image upload area with XFile memory preview.
class ImageUploadSlot extends StatelessWidget {
  const ImageUploadSlot({
    super.key,
    required this.label,
    required this.onPick,
    this.file,
    this.subtitle = 'Tap to choose an image',
    this.previewHeight = 140,
  });

  final String label;
  final String subtitle;
  final XFile? file;
  final VoidCallback onPick;
  final double previewHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.alabasterCanvas,
      borderRadius: AppSpacing.controlBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPick,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.controlBorderRadius,
            border: Border.all(
              color: file != null ? AppColors.petrolPrimary : AppColors.warmBorder,
              width: file != null ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppDimensions.iconBoxSm,
                    height: AppDimensions.iconBoxSm,
                    decoration: BoxDecoration(
                      color: AppColors.petrolTint,
                      borderRadius: AppRadius.controlBorderRadius,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.petrolPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          file?.name ?? subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.upload_outlined, color: AppColors.petrolPrimary, size: 20),
                ],
              ),
              if (file != null) ...[
                const SizedBox(height: 12),
                FutureBuilder<Uint8List>(
                  future: file!.readAsBytes(),
                  builder: (_, snap) {
                    if (!snap.hasData) {
                      return SizedBox(
                        height: previewHeight,
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      );
                    }
                    return ClipRRect(
                      borderRadius: AppSpacing.chipBorderRadius,
                      child: Image.memory(
                        snap.data!,
                        height: previewHeight,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// User-facing bottom navigation bar pointing exclusively to existing GoRouter routes.
/// Tabs: Home (/home), Search (/search-code), Library (adaptive presentation sheet), Requests (/requests).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  /// 0 = Home, 1 = Search, 2 = Library, 3 = Requests
  final int currentIndex;

  void _navigateLibraryDestination(
    BuildContext navContext,
    BuildContext sheetContext,
    String targetPath,
  ) {
    Navigator.pop(sheetContext);
    final currentPath = GoRouterState.of(navContext).matchedLocation;
    if (currentPath == targetPath) return;
    if (currentPath == '/home') {
      navContext.push(targetPath);
    } else {
      navContext.pushReplacement(targetPath);
    }
  }

  void _openLibraryMenu(BuildContext context) {
    showIndustrialBottomSheet<void>(
      context: context,
      overline: 'PERSONAL LIBRARY',
      title: 'Saved & Offline Workspace',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LibrarySheetTile(
            icon: Icons.history,
            title: 'Recent Formulas',
            subtitle: 'Last 20 formulas you opened',
            onTap: () => _navigateLibraryDestination(context, ctx, '/library/recent'),
          ),
          _LibrarySheetTile(
            icon: Icons.bookmark_outline,
            title: 'Saved Formulas',
            subtitle: 'Your bookmarked paint formulas',
            onTap: () => _navigateLibraryDestination(context, ctx, '/library/saved'),
          ),
          _LibrarySheetTile(
            icon: Icons.download_for_offline_outlined,
            title: 'Offline Formulas & Sync',
            subtitle: '24h local downloads and pending outbox',
            onTap: () => _navigateLibraryDestination(context, ctx, '/library/offline'),
          ),
          _LibrarySheetTile(
            icon: Icons.science_outlined,
            title: 'Custom Formulas',
            subtitle: 'Personal tinting recipes and notes',
            onTap: () => _navigateLibraryDestination(context, ctx, '/library/custom'),
          ),
          _LibrarySheetTile(
            icon: Icons.work_history_outlined,
            title: 'Paint Job History',
            subtitle: 'Saved mixing sessions and manual jobs',
            onTap: () => _navigateLibraryDestination(context, ctx, '/library/jobs'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.pureWhite,
        border: Border(top: BorderSide(color: AppColors.warmBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: currentIndex,
          backgroundColor: AppColors.pureWhite,
          indicatorColor: AppColors.petrolTint,
          surfaceTintColor: Colors.transparent,
          height: AppDimensions.bottomNavHeight,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            if (index == currentIndex && index != 2) return;
            final currentPath = GoRouterState.of(context).matchedLocation;
            switch (index) {
              case 0:
                context.go('/home');
              case 1:
                if (currentPath == '/search-code') return;
                if (currentPath == '/home') {
                  context.push('/search-code');
                } else {
                  context.pushReplacement('/search-code');
                }
              case 2:
                _openLibraryMenu(context);
              case 3:
                if (currentPath == '/requests') return;
                if (currentPath == '/home') {
                  context.push('/requests');
                } else {
                  context.pushReplacement('/requests');
                }
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, size: AppDimensions.iconMd),
              selectedIcon: Icon(
                Icons.home,
                color: AppColors.petrolDeep,
                size: AppDimensions.iconMd,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search, size: AppDimensions.iconMd),
              selectedIcon: Icon(
                Icons.search,
                color: AppColors.petrolDeep,
                size: AppDimensions.iconMd,
              ),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_outlined, size: AppDimensions.iconMd),
              selectedIcon: Icon(
                Icons.folder,
                color: AppColors.petrolDeep,
                size: AppDimensions.iconMd,
              ),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined, size: AppDimensions.iconMd),
              selectedIcon: Icon(
                Icons.forum,
                color: AppColors.petrolDeep,
                size: AppDimensions.iconMd,
              ),
              label: 'Requests',
            ),
          ],
        ),
      ),
    );
  }
}

class _LibrarySheetTile extends StatelessWidget {
  const _LibrarySheetTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxs,
        vertical: AppSpacing.xxs,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
      leading: Container(
        width: AppDimensions.iconBoxSm,
        height: AppDimensions.iconBoxSm,
        decoration: BoxDecoration(
          color: AppColors.petrolTint,
          borderRadius: AppRadius.controlBorderRadius,
        ),
        child: Icon(icon, color: AppColors.petrolPrimary, size: AppDimensions.iconButton),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, color: AppColors.inkSecondary),
      onTap: onTap,
    );
  }
}
