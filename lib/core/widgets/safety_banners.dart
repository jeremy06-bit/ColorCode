import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Mandatory high-visibility warning banner for demo formulas.
class DemoDataBanner extends StatelessWidget {
  const DemoDataBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.demoWarningBg,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(color: AppColors.demoWarningBorder, width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                color: AppColors.demoWarning,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(AppSpacing.radiusControl - 1),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.demoWarning,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'DEMO DATA ONLY — Not for real paint mixing.',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.demoWarning,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// High-visibility lock/error banner when guided mixing is blocked (missing product line / TDS).
class TdsGuardBanner extends StatelessWidget {
  const TdsGuardBanner({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(color: AppColors.error, width: 1.25),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GUIDED MIXING BLOCKED',
                  style: AppTypography.labelBadge.copyWith(color: AppColors.error),
                ),
                const SizedBox(height: 4),
                Text(
                  reason,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Verified Technical Data Sheet indicator shown when a product line has a documented TDS source.
class TdsVerifiedBadge extends StatelessWidget {
  const TdsVerifiedBadge({super.key, required this.tdsSource});

  final String tdsSource;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(color: AppColors.successBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_outlined, color: AppColors.success, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'TDS Verified: $tdsSource',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

enum FeedbackTone { error, warning, success, info }

/// Standardized inline alert banner for errors, blocked accounts, info, and success notices.
class InlineFeedbackBanner extends StatelessWidget {
  const InlineFeedbackBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = FeedbackTone.error,
  });

  final String message;
  final String? title;
  final FeedbackTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border, IconData icon) = switch (tone) {
      FeedbackTone.error => (
          AppColors.errorBg,
          AppColors.error,
          AppColors.errorBorder,
          Icons.error_outline,
        ),
      FeedbackTone.warning => (
          AppColors.demoWarningBg,
          AppColors.demoWarning,
          AppColors.demoWarningBorder,
          Icons.warning_amber_rounded,
        ),
      FeedbackTone.success => (
          AppColors.successBg,
          AppColors.success,
          AppColors.successBorder,
          Icons.check_circle_outline,
        ),
      FeedbackTone.info => (
          AppColors.infoBg,
          AppColors.info,
          AppColors.infoBorder,
          Icons.info_outline,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.controlBorderRadius,
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
