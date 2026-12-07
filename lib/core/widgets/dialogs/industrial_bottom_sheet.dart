import 'package:material_ui/material_ui.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Standard modal bottom sheet launcher for ColorCode.
/// Enforces:
/// - `isScrollControlled: true` (prevents Flutter's 9/16 viewport height cap overflow)
/// - `useSafeArea: true` (never collides with Android status bar)
/// - Adaptive max height (`maxHeightFactor`, default 88% of viewport)
/// - Keyboard inset padding (`MediaQuery.viewInsetsOf(context).bottom`)
/// - Internal `SingleChildScrollView` so compact viewports and large font scales never overflow
/// - Official 24dp top corner radius, drag handle, and bottom `SafeArea`
Future<T?> showIndustrialBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? overline,
  String? title,
  bool isDismissible = true,
  bool enableDrag = true,
  double maxHeightFactor = AppDimensions.maxBottomSheetHeightFactor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: AppColors.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.sheetTopBorderRadius,
    ),
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
    builder: (sheetContext) => IndustrialBottomSheet(
      overline: overline,
      title: title,
      maxHeightFactor: maxHeightFactor,
      child: builder(sheetContext),
    ),
  );
}

/// Adaptive, keyboard-safe, scrollable modal bottom sheet surface.
class IndustrialBottomSheet extends StatelessWidget {
  const IndustrialBottomSheet({
    super.key,
    required this.child,
    this.overline,
    this.title,
    this.maxHeightFactor = AppDimensions.maxBottomSheetHeightFactor,
    this.contentPadding = const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.xs,
      AppSpacing.md,
      AppSpacing.lg,
    ),
  });

  final Widget child;
  final String? overline;
  final String? title;
  final double maxHeightFactor;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * maxHeightFactor;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: maxHeight,
          maxWidth: AppDimensions.maxContentWidth,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Standardized drag handle
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                ),
                child: Center(
                  child: Container(
                    width: AppDimensions.sheetDragHandleWidth,
                    height: AppDimensions.sheetDragHandleHeight,
                    decoration: BoxDecoration(
                      color: AppColors.warmBorder,
                      borderRadius: AppRadius.handleBorderRadius,
                    ),
                  ),
                ),
              ),
              if (overline != null || title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xxs,
                    AppSpacing.xs,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (overline != null)
                              Text(
                                overline!.toUpperCase(),
                                style: AppTypography.sectionOverline,
                              ),
                            if (overline != null && title != null)
                              const SizedBox(height: 2),
                            if (title != null)
                              Text(
                                title!,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        icon: const Icon(
                          Icons.close,
                          size: AppDimensions.iconButton,
                          color: AppColors.inkSecondary,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: contentPadding,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
