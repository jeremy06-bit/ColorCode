import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Unified semantic status badge combining icon + color + readable label
/// so status communication never depends on color alone.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.labelOverride,
  });

  final String status;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final spec = _resolve(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: spec.bg,
        borderRadius: AppSpacing.chipBorderRadius,
        border: Border.all(color: spec.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(spec.icon, size: 13, color: spec.fg),
          const SizedBox(width: 5),
          Text(
            labelOverride ?? spec.label,
            style: AppTypography.labelBadge.copyWith(
              color: spec.fg,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }

  static _StatusSpec _resolve(String raw) {
    final key = raw.trim().toLowerCase();
    return switch (key) {
      'published' => const _StatusSpec(
          label: 'PUBLISHED',
          fg: AppColors.success,
          bg: AppColors.successBg,
          border: AppColors.successBorder,
          icon: Icons.public,
        ),
      'verified' => const _StatusSpec(
          label: 'VERIFIED',
          fg: AppColors.info,
          bg: AppColors.infoBg,
          border: AppColors.infoBorder,
          icon: Icons.verified_outlined,
        ),
      'draft' => const _StatusSpec(
          label: 'DRAFT',
          fg: AppColors.ochreInk,
          bg: AppColors.ochreSoft,
          border: AppColors.ochreAccent,
          icon: Icons.edit_note,
        ),
      'active' => const _StatusSpec(
          label: 'ACTIVE',
          fg: AppColors.success,
          bg: AppColors.successBg,
          border: AppColors.successBorder,
          icon: Icons.check_circle_outline,
        ),
      'suspended' => const _StatusSpec(
          label: 'SUSPENDED',
          fg: AppColors.demoWarning,
          bg: AppColors.demoWarningBg,
          border: AppColors.demoWarningBorder,
          icon: Icons.pause_circle_outline,
        ),
      'deleted' || 'removed' => const _StatusSpec(
          label: 'REMOVED',
          fg: AppColors.error,
          bg: AppColors.errorBg,
          border: AppColors.errorBorder,
          icon: Icons.block,
        ),
      'pending' || 'open' => _StatusSpec(
          label: raw.toUpperCase(),
          fg: AppColors.ochreInk,
          bg: AppColors.ochreSoft,
          border: AppColors.ochreAccent,
          icon: Icons.schedule,
        ),
      'under review' => const _StatusSpec(
          label: 'UNDER REVIEW',
          fg: AppColors.info,
          bg: AppColors.infoBg,
          border: AppColors.infoBorder,
          icon: Icons.manage_search,
        ),
      'approved' || 'completed' || 'resolved' => _StatusSpec(
          label: raw.toUpperCase(),
          fg: AppColors.success,
          bg: AppColors.successBg,
          border: AppColors.successBorder,
          icon: Icons.check_circle_outline,
        ),
      'rejected' || 'dismissed' => _StatusSpec(
          label: raw.toUpperCase(),
          fg: AppColors.error,
          bg: AppColors.errorBg,
          border: AppColors.errorBorder,
          icon: Icons.cancel_outlined,
        ),
      'mixing' => const _StatusSpec(
          label: 'MIXING',
          fg: AppColors.petrolDeep,
          bg: AppColors.petrolTint,
          border: AppColors.petrolPrimary,
          icon: Icons.science_outlined,
        ),
      'manual' => const _StatusSpec(
          label: 'MANUAL',
          fg: AppColors.ochreInk,
          bg: AppColors.ochreSoft,
          border: AppColors.ochreHover,
          icon: Icons.format_paint_outlined,
        ),
      'demo' => const _StatusSpec(
          label: 'DEMO',
          fg: AppColors.demoWarning,
          bg: AppColors.demoWarningBg,
          border: AppColors.demoWarningBorder,
          icon: Icons.warning_amber_rounded,
        ),
      _ => _StatusSpec(
          label: raw.toUpperCase(),
          fg: AppColors.petrolDeep,
          bg: AppColors.petrolTint,
          border: AppColors.warmBorder,
          icon: Icons.label_outline,
        ),
    };
  }
}

class _StatusSpec {
  const _StatusSpec({
    required this.label,
    required this.fg,
    required this.bg,
    required this.border,
    required this.icon,
  });

  final String label;
  final Color fg;
  final Color bg;
  final Color border;
  final IconData icon;
}
