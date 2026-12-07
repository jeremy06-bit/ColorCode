import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

/// Deep Petrol Teal industrial AppBar with optional Ochre accent rule and bottom widget.
class IndustrialAppBar extends StatelessWidget implements PreferredSizeWidget {
  const IndustrialAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.bottom,
    this.showAccentLine = true,
    this.automaticallyImplyLeading = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final bool showAccentLine;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    final accentHeight = (bottom == null && showAccentLine) ? 2.0 : 0.0;
    return Size.fromHeight(AppDimensions.appBarHeight + bottomHeight + accentHeight);
  }

  @override
  Widget build(BuildContext context) {
    final PreferredSizeWidget? resolvedBottom = bottom ??
        (showAccentLine
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: ColoredBox(
                  color: AppColors.ochreAccent,
                  child: SizedBox(height: 2, width: double.infinity),
                ),
              )
            : null);

    return AppBar(
      backgroundColor: AppColors.petrolDeep,
      foregroundColor: AppColors.pureWhite,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: leading == null && !automaticallyImplyLeading ? 16 : 4,
      title: subtitle == null
          ? Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.pureWhite,
                    fontWeight: FontWeight.w700,
                  ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelBadge.copyWith(
                    color: AppColors.ochreAccent,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
      actions: actions,
      bottom: resolvedBottom,
    );
  }
}
