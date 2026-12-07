import 'package:colorcode_v2/core/theme/app_branding.dart';
import 'package:colorcode_v2/core/theme/app_colors.dart';
import 'package:colorcode_v2/core/theme/app_theme.dart';
import 'package:colorcode_v2/core/widgets/color_code_badge.dart';
import 'package:colorcode_v2/core/widgets/colorcode_logo.dart';
import 'package:colorcode_v2/core/widgets/formula_card.dart';
import 'package:colorcode_v2/core/widgets/industrial_app_bar.dart';
import 'package:colorcode_v2/core/widgets/industrial_inputs.dart';
import 'package:colorcode_v2/core/widgets/layout_chrome.dart';
import 'package:colorcode_v2/core/widgets/precision_scale_panel.dart';
import 'package:colorcode_v2/core/widgets/respond_dialog.dart';
import 'package:colorcode_v2/core/widgets/safety_banners.dart';
import 'package:colorcode_v2/core/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('ColorCodeBadge uppercases factory code', (tester) async {
    await tester.pumpWidget(_wrap(const ColorCodeBadge(code: 'nh-731p', large: true)));
    expect(find.text('NH-731P'), findsOneWidget);
  });

  testWidgets('DemoDataBanner and TdsGuardBanner display safety notices', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: [
            DemoDataBanner(),
            TdsGuardBanner(reason: 'Missing TDS source.'),
          ],
        ),
      ),
    );
    expect(find.textContaining('DEMO DATA ONLY'), findsOneWidget);
    expect(find.text('GUIDED MIXING BLOCKED'), findsOneWidget);
    expect(find.text('Missing TDS source.'), findsOneWidget);
  });

  testWidgets('PrecisionScalePanel renders without overflow on 320px narrow screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(
        const SingleChildScrollView(
          child: PrecisionScalePanel(
            stepIndex: 2,
            totalSteps: 5,
            componentName: 'Reducer Fast 2K',
            addAmountFormatted: '125',
            cumulativeFormatted: '375.5',
            unit: 'g',
            isAdditive: true,
          ),
        ),
        size: const Size(320, 640),
      ),
    );

    expect(find.text('STEP 2 OF 5'), findsOneWidget);
    expect(find.text('ADDITIVE (TDS)'), findsOneWidget);
    expect(find.text('375.5'), findsOneWidget);
    expect(find.text('+125 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FormulaCard and FormulaComponentTable render cleanly across breakpoints',
      (tester) async {
    for (final width in const [320.0, 375.0, 390.0, 430.0, 768.0, 1280.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            appBar: IndustrialAppBar(title: 'Formula Sheet', subtitle: '040 · v1'),
            body: ResponsivePageBody(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    FormulaCard(
                      colorCode: '040',
                      brandAndLine: 'PPG Deltron',
                      variantName: 'Slightly yellow',
                      version: 2,
                      isDemo: true,
                    ),
                    SizedBox(height: 12),
                    FormulaComponentTable(
                      amountHeader: '+ ADD',
                      cumulativeHeader: 'TARGET',
                      rows: [
                        ComponentTableRow(
                          index: 1,
                          name: 'White Base',
                          amountText: '+100 g',
                          cumulativeText: '100 g',
                        ),
                        ComponentTableRow(
                          index: 2,
                          name: 'Reducer',
                          amountText: '+50 g',
                          cumulativeText: '150 g',
                          isAdditive: true,
                        ),
                      ],
                      totalLabel: 'Ready-to-spray total',
                      totalValueText: '150 g',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('040'), findsOneWidget);
      expect(find.text('PPG Deltron'), findsOneWidget);
      expect(find.text('White Base'), findsOneWidget);
      expect(find.text('150 g'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('StatusChip renders icon and label for domain statuses', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Wrap(
          children: [
            StatusChip(status: 'draft'),
            StatusChip(status: 'verified'),
            StatusChip(status: 'published'),
            StatusChip(status: 'suspended'),
            StatusChip(status: 'Completed'),
          ],
        ),
      ),
    );
    expect(find.text('DRAFT'), findsOneWidget);
    expect(find.text('VERIFIED'), findsOneWidget);
    expect(find.text('PUBLISHED'), findsOneWidget);
    expect(find.text('SUSPENDED'), findsOneWidget);
    expect(find.text('COMPLETED'), findsOneWidget);
  });

  testWidgets('RespondDialog preserves callback signature and formula ID requirement',
      (tester) async {
    String? savedStatus;
    String? savedResponse;
    String? savedFormulaId;

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => OchrePrimaryButton(
            label: 'Open Dialog',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => RespondDialog(
                title: 'Respond: Toyota Vios 2020',
                statuses: const ['Pending', 'Completed'],
                initialStatus: 'Completed',
                initialResponse: '',
                askFormulaId: true,
                onSave: (s, r, f) async {
                  savedStatus = s;
                  savedResponse = r;
                  savedFormulaId = f;
                  return null;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Published formula ID (required)'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Published formula ready');
    await tester.enterText(find.byType(TextField).last, 'formula_123');
    await tester.tap(find.text('Save and respond'));
    await tester.pumpAndSettle();

    expect(savedStatus, 'Completed');
    expect(savedResponse, 'Published formula ready');
    expect(savedFormulaId, 'formula_123');
  });

  test('AppTheme configures Deep Petrol Teal & Ochre Yellow tokens', () {
    final theme = AppTheme.lightTheme;
    expect(theme.colorScheme.primary, AppColors.petrolPrimary);
    expect(theme.colorScheme.secondary, AppColors.ochreAccent);
    expect(theme.scaffoldBackgroundColor, AppColors.alabasterCanvas);
  });

  testWidgets('ColorCodeLogo renders all official bundled variants with aspect ratio',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SingleChildScrollView(
          child: Column(
            children: [
              ColorCodeLogo(variant: ColorCodeLogoVariant.primary, height: 80),
              ColorCodeLogo(variant: ColorCodeLogoVariant.reverse, height: 80),
              ColorCodeLogo(variant: ColorCodeLogoVariant.symbolLight, height: 48),
              ColorCodeLogo(variant: ColorCodeLogoVariant.symbolDark, height: 48),
              ColorCodeLogo(variant: ColorCodeLogoVariant.monochromeTeal, height: 60),
              ColorCodeLogo(variant: ColorCodeLogoVariant.monochromeWhite, height: 60),
              ColorCodeLogo(variant: ColorCodeLogoVariant.appIcon, height: 48),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(ColorCodeLogo), findsNWidgets(7));
    expect(find.byType(Image), findsNWidgets(7));
    expect(AppBranding.fullLogoAspectRatio, 1.5);
    expect(AppBranding.symbolAspectRatio, 1.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mobile-first components tolerate 1.35x Android text scaling across phone widths',
      (tester) async {
    const mobileSizes = [
      Size(320, 568),
      Size(360, 800),
      Size(375, 812),
      Size(390, 844),
      Size(412, 915),
      Size(430, 932),
    ];

    for (final size in mobileSizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: const TextScaler.linear(1.35),
            ),
            child: const Scaffold(
              appBar: IndustrialAppBar(title: 'Guided Mixing', subtitle: 'STEP 2 OF 4'),
              body: ResponsivePageBody(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      DemoDataBanner(),
                      SizedBox(height: 12),
                      PrecisionScalePanel(
                        stepIndex: 2,
                        totalSteps: 4,
                        componentName: 'Basecoat White Pearl',
                        addAmountFormatted: '125.5',
                        cumulativeFormatted: '375.5',
                        unit: 'g',
                        isAdditive: true,
                      ),
                      SizedBox(height: 12),
                      FormulaCard(
                        colorCode: 'NH-731P',
                        brandAndLine: 'PPG Deltron 2K',
                        variantName: 'Slightly darker flop',
                        version: 3,
                        isDemo: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'Overflow at $size with 1.35x text scale');
    }
    await tester.binding.setSurfaceSize(null);
  });
}
