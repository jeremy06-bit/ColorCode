import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/color_search_controller.dart';

class ScanFactoryColorCodeView extends StatefulWidget {
  const ScanFactoryColorCodeView({super.key});
  @override
  State<ScanFactoryColorCodeView> createState() => _ScanFactoryColorCodeViewState();
}

class _ScanFactoryColorCodeViewState extends State<ScanFactoryColorCodeView> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<ColorSearchController>().clearScan());
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _searchCode() {
    final code = _code.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter or pick a code first.')),
      );
      return;
    }
    context.push('/search-code?code=${Uri.encodeQueryComponent(code.toUpperCase())}');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Scan Paint Label',
        subtitle: 'OPTICAL CODE SCANNER',
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Focused industrial viewfinder with rounded Ochre scanner brackets
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.petrolDeep,
                borderRadius: AppSpacing.cardBorderRadius,
                border: Border.all(color: AppColors.petrolMid, width: 1.5),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.center_focus_strong, color: AppColors.ochreAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'PAINT PLATE VIEWFINDER',
                          style: AppTypography.labelBadge.copyWith(color: AppColors.ochreAccent),
                        ),
                      ),
                      Text(
                        kIsWeb ? 'WEB OCR' : 'ML KIT',
                        style: AppTypography.labelBadge.copyWith(
                          color: AppColors.darkInkSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.darkCanvas,
                        borderRadius: AppSpacing.controlBorderRadius,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (c.labelPhoto == null)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.photo_camera_outlined,
                                      size: 40,
                                      color: AppColors.ochreAccent.withValues(alpha: 0.9),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Frame the vehicle paint plate or door-jamb code sticker sharply inside the brackets.',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.darkInkSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            FutureBuilder<Uint8List>(
                              future: c.labelPhoto!.readAsBytes(),
                              builder: (_, s) => s.hasData
                                  ? Image.memory(s.data!, fit: BoxFit.contain)
                                  : const Center(child: CircularProgressIndicator()),
                            ),
                          // Industrial corner scanner brackets overlay
                          IgnorePointer(
                            child: CustomPaint(
                              painter: _ScannerBracketsPainter(
                                color: AppColors.ochreAccent.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!kIsWeb) ...[
                    OchrePrimaryButton(
                      label: 'Capture Paint Plate',
                      icon: Icons.photo_camera_outlined,
                      operational: true,
                      onPressed: c.scanning ? null : () => c.pickLabel(camera: true),
                    ),
                    const SizedBox(height: 10),
                    PetrolPrimaryButton(
                      label: 'Choose from Gallery',
                      icon: Icons.photo_library_outlined,
                      onPressed: c.scanning ? null : () => c.pickLabel(),
                    ),
                  ] else
                    OchrePrimaryButton(
                      label: 'Choose Label Photo',
                      icon: Icons.photo_library_outlined,
                      operational: true,
                      onPressed: c.scanning ? null : () => c.pickLabel(),
                    ),
                  if (c.labelPhoto != null) ...[
                    const SizedBox(height: 10),
                    PetrolPrimaryButton(
                      label: c.scanning ? 'Reading label...' : 'Extract Paint Code (OCR)',
                      icon: Icons.document_scanner,
                      busy: c.scanning,
                      operational: true,
                      onPressed: c.scanning ? null : c.readLabel,
                    ),
                  ],
                  if (c.scanning)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: LinearProgressIndicator(
                        color: AppColors.ochreAccent,
                        backgroundColor: AppColors.petrolPrimary,
                      ),
                    ),
                ],
              ),
            ),
            if (c.scanError != null) ...[
              const SizedBox(height: 14),
              InlineFeedbackBanner(message: c.scanError!, tone: FeedbackTone.error),
            ],
            if (c.candidates.isNotEmpty) ...[
              const SizedBox(height: 18),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      overline: 'OCR CANDIDATES',
                      title: 'Tap the matching paint code',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final cand in c.candidates)
                          Material(
                            color: _code.text.trim().toUpperCase() == cand
                                ? AppColors.petrolDeep
                                : AppColors.petrolTint,
                            borderRadius: AppSpacing.controlBorderRadius,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => setState(() => _code.text = cand),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 48, minWidth: 72),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: AppSpacing.controlBorderRadius,
                                  border: Border.all(
                                    color: _code.text.trim().toUpperCase() == cand
                                        ? AppColors.ochreAccent
                                        : AppColors.petrolPrimary,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  cand,
                                  style: AppTypography.monoLarge.copyWith(
                                    fontSize: 16,
                                    color: _code.text.trim().toUpperCase() == cand
                                        ? AppColors.ochreAccent
                                        : AppColors.petrolDeep,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (c.scannedText.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(
                    'Raw recognized text',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SelectableText(
                        c.scannedText,
                        style: AppTypography.monoValue.copyWith(
                          fontSize: 12.5,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'CONFIRMATION',
                    title: 'Verify factory color code',
                  ),
                  const SizedBox(height: 10),
                  IndustrialTextField(
                    controller: _code,
                    label: 'Confirm or edit paint code',
                    hint: 'e.g. 040, 1G3, NH-731P',
                    prefixIcon: Icons.tag,
                    isMonospace: true,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _searchCode(),
                  ),
                  const SizedBox(height: 14),
                  OchrePrimaryButton(
                    label: 'Search This Code',
                    icon: Icons.search,
                    operational: true,
                    onPressed: _searchCode,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  IndustrialTextButton(
                    label: 'Where is my paint code?',
                    icon: Icons.location_searching_outlined,
                    fullWidth: true,
                    onPressed: () => context.push('/code-guide'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerBracketsPainter extends CustomPainter {
  const _ScannerBracketsPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    const inset = 14.0;
    const arm = 24.0;
    const r = 10.0;
    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    final path = Path()
      // Top-left
      ..moveTo(left, top + arm)
      ..lineTo(left, top + r)
      ..quadraticBezierTo(left, top, left + r, top)
      ..lineTo(left + arm, top)
      // Top-right
      ..moveTo(right - arm, top)
      ..lineTo(right - r, top)
      ..quadraticBezierTo(right, top, right, top + r)
      ..lineTo(right, top + arm)
      // Bottom-right
      ..moveTo(right, bottom - arm)
      ..lineTo(right, bottom - r)
      ..quadraticBezierTo(right, bottom, right - r, bottom)
      ..lineTo(right - arm, bottom)
      // Bottom-left
      ..moveTo(left + arm, bottom)
      ..lineTo(left + r, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - r)
      ..lineTo(left, bottom - arm);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScannerBracketsPainter oldDelegate) => oldDelegate.color != color;
}
