import 'package:colorcode_v2/core/widgets/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Official ColorCode design tokens match specification', () {
    // Official spacing scale: 4, 8, 12, 16, 24, 32, 48
    expect(AppSpacing.xxs, 4);
    expect(AppSpacing.xs, 8);
    expect(AppSpacing.sm, 12);
    expect(AppSpacing.md, 16);
    expect(AppSpacing.lg, 24);
    expect(AppSpacing.xl, 32);
    expect(AppSpacing.xxl, 48);

    // Official corner radii
    expect(AppRadius.chip, 8);
    expect(AppRadius.control, 12);
    expect(AppRadius.card, 16);
    expect(AppRadius.modal, 20);
    expect(AppRadius.sheet, 24);

    // Official component dimensions
    expect(AppDimensions.minTouchTarget, 48);
    expect(AppDimensions.standardControlHeight, 52);
    expect(AppDimensions.operationalButtonHeight, 56);
    expect(AppDimensions.appBarHeight, 56);
    expect(AppDimensions.iconButton, 20);
    expect(AppDimensions.iconMd, 24);
    expect(AppDimensions.iconLabelGap, 8);
  });

  testWidgets('Shared button hierarchy enforces dimensions, icons, loading, and disabled states',
      (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OchrePrimaryButton(
                  label: 'Primary Action',
                  icon: Icons.calculate_outlined,
                  onPressed: () => taps++,
                ),
                const SizedBox(height: AppSpacing.sm),
                OchrePrimaryButton(
                  label: 'Operational CTA',
                  icon: Icons.check_rounded,
                  operational: true,
                  onPressed: () => taps++,
                ),
                const SizedBox(height: AppSpacing.sm),
                const OchrePrimaryButton(
                  label: 'Loading CTA',
                  busy: true,
                  onPressed: null,
                ),
                const SizedBox(height: AppSpacing.sm),
                PetrolPrimaryButton(
                  label: 'Secondary Action',
                  icon: Icons.search,
                  onPressed: () => taps++,
                ),
                const SizedBox(height: AppSpacing.sm),
                IndustrialOutlinedButton(
                  label: 'Outlined Action',
                  icon: Icons.print_outlined,
                  onPressed: () => taps++,
                ),
                const SizedBox(height: AppSpacing.sm),
                IndustrialTextButton(
                  label: 'Tertiary Action',
                  icon: Icons.undo_rounded,
                  fullWidth: true,
                  onPressed: () => taps++,
                ),
                const SizedBox(height: AppSpacing.sm),
                const DestructiveButton(
                  label: 'Disabled Destructive',
                  icon: Icons.delete_outline,
                  onPressed: null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);

    // Height verification: >= 52dp standard, >= 56dp operational, >= 48dp tertiary
    expect(
      tester.getSize(find.byType(OchrePrimaryButton).at(0)).height,
      greaterThanOrEqualTo(AppDimensions.standardControlHeight),
    );
    expect(
      tester.getSize(find.byType(OchrePrimaryButton).at(1)).height,
      greaterThanOrEqualTo(AppDimensions.operationalButtonHeight),
    );
    expect(
      tester.getSize(find.byType(OchrePrimaryButton).at(2)).height,
      greaterThanOrEqualTo(AppDimensions.standardControlHeight),
    );
    expect(
      tester.getSize(find.byType(PetrolPrimaryButton)).height,
      greaterThanOrEqualTo(AppDimensions.standardControlHeight),
    );
    expect(
      tester.getSize(find.byType(IndustrialOutlinedButton)).height,
      greaterThanOrEqualTo(AppDimensions.standardControlHeight),
    );
    expect(
      tester.getSize(find.byType(IndustrialTextButton)).height,
      greaterThanOrEqualTo(AppDimensions.minTouchTarget),
    );
    expect(
      tester.getSize(find.byType(DestructiveButton)).height,
      greaterThanOrEqualTo(AppDimensions.standardControlHeight),
    );

    // Spinner shown for busy state
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Active buttons fire; disabled destructive does not
    await tester.tap(find.text('Primary Action'));
    await tester.tap(find.text('Secondary Action'));
    await tester.tap(find.text('Outlined Action'));
    await tester.tap(find.text('Tertiary Action'));
    await tester.tap(find.text('Disabled Destructive'));
    await tester.pump();
    expect(taps, 4);
  });

  testWidgets(
      'Personal Library bottom sheet renders all 5 destinations without overflow across viewports & 1.4x text scale',
      (tester) async {
    final testCases = <(Size, double)>[
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 1.4),
      (const Size(360, 800), 1.0),
      (const Size(390, 844), 1.0),
      (const Size(768, 1024), 1.0),
    ];

    for (final (size, textScale) in testCases) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      String? navigatedTo;
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const Scaffold(
              body: Center(child: Text('Home')),
              bottomNavigationBar: AppBottomNav(currentIndex: 0),
            ),
          ),
          for (final path in const [
            '/library/recent',
            '/library/saved',
            '/library/offline',
            '/library/custom',
            '/library/jobs',
            '/search-code',
            '/requests',
          ])
            GoRoute(
              path: path,
              builder: (_, _) {
                navigatedTo = path;
                return Scaffold(
                  body: Text('Dest:$path'),
                  bottomNavigationBar: const AppBottomNav(currentIndex: 2),
                );
              },
            ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Personal Library bottom sheet via bottom navigation bar
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();

      // CRITICAL: Zero BOTTOM OVERFLOWED exceptions at every viewport and scale
      expect(
        tester.takeException(),
        isNull,
        reason: 'Overflow detected on ${size.width}x${size.height} @ ${textScale}x',
      );

      // All 5 library destinations must be present in the scrollable sheet
      expect(find.text('Recent Formulas'), findsOneWidget);
      expect(find.text('Saved Formulas'), findsOneWidget);
      expect(find.text('Offline Formulas & Sync'), findsOneWidget);
      expect(find.text('Custom Formulas'), findsOneWidget);
      expect(find.text('Paint Job History'), findsOneWidget);

      // Ensure final 5th destination can be scrolled into view and tapped cleanly
      await tester.ensureVisible(find.text('Paint Job History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paint Job History'));
      await tester.pumpAndSettle();

      expect(navigatedTo, '/library/jobs');
      expect(tester.takeException(), isNull);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('IndustrialBottomSheet handles simulated keyboard open on compact 320x568 viewport',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            viewInsets: EdgeInsets.only(bottom: 240),
          ),
          child: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: OchrePrimaryButton(
                  label: 'Open Sheet',
                  fullWidth: false,
                  onPressed: () {
                    showIndustrialBottomSheet<void>(
                      context: ctx,
                      overline: 'NEW RECORD',
                      title: 'Add Vehicle',
                      builder: (_) => const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IndustrialTextField(label: 'Make *'),
                          SizedBox(height: AppSpacing.sm),
                          IndustrialTextField(label: 'Model *'),
                          SizedBox(height: AppSpacing.sm),
                          IndustrialTextField(label: 'Year *'),
                          SizedBox(height: AppSpacing.md),
                          OchrePrimaryButton(label: 'Save Record', onPressed: null),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Add Vehicle'), findsOneWidget);
  });

  testWidgets('IndustrialDialog and RespondDialog render without overflow on 320x568 at 1.35x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.35),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OchrePrimaryButton(
                  label: 'Open Respond',
                  fullWidth: false,
                  onPressed: () => showDialog<void>(
                    context: ctx,
                    builder: (_) => RespondDialog(
                      title: 'Respond: Toyota Vios 2020 Super White',
                      statuses: const ['Pending', 'Under Review', 'Completed'],
                      initialStatus: 'Completed',
                      initialResponse: '',
                      askFormulaId: true,
                      onSave: (_, _, _) async => null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                DestructiveButton(
                  label: 'Open Delete',
                  fullWidth: false,
                  onPressed: () => showConfirmDeleteDialog(
                    ctx,
                    title: 'Delete custom formula?',
                    message: 'Remove this custom blend permanently? This cannot be undone.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Respond'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Save and respond'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Delete'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Delete custom formula?'), findsOneWidget);
  });
}
