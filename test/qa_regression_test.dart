import 'package:colorcode_v2/core/services/offline_store_service.dart';
import 'package:colorcode_v2/core/theme/app_theme.dart';
import 'package:colorcode_v2/core/widgets/industrial_app_bar.dart';
import 'package:colorcode_v2/core/widgets/industrial_inputs.dart';
import 'package:colorcode_v2/core/widgets/layout_chrome.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/formula_component_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/paint_formula_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/product_line_model.dart';
import 'package:colorcode_v2/features/paint_calculation_mixing/controllers/paint_calculation_mixing_controller.dart';
import 'package:colorcode_v2/features/paint_calculation_mixing/models/mixing_session_model.dart';
import 'package:colorcode_v2/features/paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import 'package:colorcode_v2/features/paint_calculation_mixing/views/quantity_calculator_view.dart';
import 'package:colorcode_v2/features/paint_calculation_mixing/views/step_by_step_mixing_guide_view.dart';
import 'package:colorcode_v2/features/personal_library/controllers/personal_library_controller.dart';
import 'package:colorcode_v2/features/personal_library/models/offline_formula_model.dart';
import 'package:colorcode_v2/features/personal_library/services/personal_library_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Isolated fake service backed by the REAL [OfflineStoreService] (no Firebase calls).
class _FakePersonalLibraryService implements PersonalLibraryService {
  _FakePersonalLibraryService({required this.currentUid});

  String currentUid;
  final Set<String> failDocIds = {};
  final Map<String, Map<String, dynamic>> uploadedDocs = {};
  final _store = OfflineStoreService.instance;

  @override
  Future<bool> offlineEnabled() => _store.isEnabled(currentUid);

  @override
  Future<void> setOfflineEnabled(bool v) => _store.setEnabled(currentUid, v);

  @override
  Future<int> pendingCount() async => (await _store.outbox(currentUid)).length;

  @override
  Future<List<OfflineFormulaModel>> offlineFormulas() async => [];

  @override
  Future<({int sent, int failed})> syncOfflineRecords() async {
    final pending = await _store.outbox(currentUid);
    var sent = 0, failed = 0;
    for (final e in pending.entries) {
      if (failDocIds.contains(e.key)) {
        failed++;
        continue;
      }
      // Idempotent keyed write (same doc id never duplicates)
      uploadedDocs['$currentUid/${e.key}'] = Map<String, dynamic>.from(e.value['data'] as Map);
      await _store.removeRecord(currentUid, e.key);
      sent++;
    }
    return (sent: sent, failed: failed);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMixingService implements PaintCalculationMixingService {
  @override
  Future<PaintFormulaModel?> getFormula(String id) async => null;

  @override
  Future<ProductLineModel?> getProductLine(String id) async => null;

  @override
  Future<bool> saveMixingSession(String uid, MixingSessionModel s) async => true;
}

PaintFormulaModel _sampleFormula({required String unit}) => PaintFormulaModel(
      id: 'f1',
      colorId: 'c1',
      colorCode: '040',
      variantName: 'Standard',
      brandId: 'b1',
      brandName: 'PPG',
      productLineId: 'p1',
      productLineName: 'Deltron',
      status: 'published',
      source: 'OEM Reference',
      version: 2,
      components: [
        FormulaComponentModel(name: 'White Base', amount: 20, unit: unit),
        FormulaComponentModel(name: 'Pearl Toner', amount: 30, unit: unit),
        FormulaComponentModel(name: 'Binder Clear', amount: 50, unit: unit),
      ],
    );

const _sampleLine = ProductLineModel(
  id: 'p1',
  brandId: 'b1',
  name: 'Deltron',
  tdsSource: 'PPG-TDS-2025',
  reducerRatio: 0.5,
  hardenerRatio: 0.0,
);

void main() {
  testWidgets('StickyBottomActionBar never swallows Scaffold body height', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          appBar: const IndustrialAppBar(title: 'Formula Sheet'),
          bottomNavigationBar: StickyBottomActionBar(
            child: OchrePrimaryButton(
              label: 'Open Quantity Calculator',
              onPressed: () {},
            ),
          ),
          body: const ResponsivePageBody(
            child: Center(child: Text('VISIBLE_BODY_CONTENT')),
          ),
        ),
      ),
    );

    final bodyFinder = find.text('VISIBLE_BODY_CONTENT');
    final btnFinder = find.text('Open Quantity Calculator');
    expect(bodyFinder, findsOneWidget);
    expect(btnFinder, findsOneWidget);

    final bodyPos = tester.getCenter(bodyFinder);
    final btnPos = tester.getCenter(btnFinder);
    final barBox = tester.getSize(find.byType(StickyBottomActionBar));

    // Bottom bar must stay compact (< 120dp) and below body content (> 700dp).
    expect(barBox.height, lessThan(120));
    expect(btnPos.dy, greaterThan(700));
    expect(bodyPos.dy, lessThan(btnPos.dy - 100));
  });

  testWidgets('QuantityCalculatorView restricts unit family and renders full content + bottom bar',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mixingCtrl = PaintCalculationMixingController(_FakeMixingService());
    mixingCtrl.useLoaded(_sampleFormula(unit: 'g'), _sampleLine);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: mixingCtrl,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const QuantityCalculatorView(preloaded: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mass formula must show g & kg ONLY, never ml or l.
    expect(find.text('g'), findsWidgets);
    expect(find.text('kg'), findsOneWidget);
    expect(find.text('ml'), findsNothing);
    expect(find.text('l'), findsNothing);

    // Enter 250 and calculate.
    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.text('Calculate Quantities'));
    await tester.pumpAndSettle();

    // Both body content (formula info & scaled quantities) and bottom CTA must render together.
    expect(find.text('PPG Deltron'), findsOneWidget);
    expect(find.text('White Base'), findsOneWidget);
    expect(find.text('Reducer'), findsOneWidget);
    expect(find.text('Start Step-by-Step Mixing'), findsOneWidget);

    final ctaPos = tester.getCenter(find.text('Start Step-by-Step Mixing'));
    expect(ctaPos.dy, greaterThan(700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('QuantityCalculatorView shows only ml and l for volume-based formulas',
      (tester) async {
    final mixingCtrl = PaintCalculationMixingController(_FakeMixingService());
    mixingCtrl.useLoaded(_sampleFormula(unit: 'ml'), _sampleLine);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: mixingCtrl,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const QuantityCalculatorView(preloaded: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ml'), findsWidgets);
    expect(find.text('l'), findsOneWidget);
    expect(find.text('g'), findsNothing);
    expect(find.text('kg'), findsNothing);
  });

  testWidgets('StepByStepMixingGuideView renders full scale readout + sticky thumb-zone controls',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mixingCtrl = PaintCalculationMixingController(_FakeMixingService());
    mixingCtrl.useLoaded(_sampleFormula(unit: 'g'), _sampleLine);
    mixingCtrl.calculate('250', 'g');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: mixingCtrl,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const StepByStepMixingGuideView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 OF 4 CONFIRMED'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsWidgets);
    expect(find.text('White Base'), findsWidgets);
    expect(find.text('Mark Step 1 Complete'), findsOneWidget);
    expect(find.text('Undo Last Step'), findsOneWidget);
    expect(tester.getCenter(find.text('Mark Step 1 Complete')).dy, greaterThan(680));

    // Confirm step 1 -> advances to step 2.
    await tester.tap(find.text('Mark Step 1 Complete'));
    await tester.pumpAndSettle();
    expect(find.text('1 OF 4 CONFIRMED'), findsOneWidget);
    expect(find.text('STEP 2 OF 4'), findsWidgets);

    // Undo step -> returns to step 1.
    await tester.tap(find.text('Undo Last Step'));
    await tester.pumpAndSettle();
    expect(find.text('0 OF 4 CONFIRMED'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  group('Offline synchronization authoritative state regression tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('queues, syncs, handles partial failure, prevents duplicates, and isolates accounts',
        () async {
      final svc = _FakePersonalLibraryService(currentUid: 'user_a');
      final ctrl = PersonalLibraryController(svc);
      var notifications = 0;
      ctrl.addListener(() => notifications++);

      // 1. Start with 0 pending records.
      await ctrl.ensureOfflineStateLoaded('user_a');
      expect(ctrl.pendingOfflineCount, 0);

      // 2. Queue 1 offline mixing record -> refresh updates authoritative count immediately.
      await OfflineStoreService.instance.queueRecord(
        'user_a',
        'job_1',
        'paint_jobs',
        {'colorCode': '040', 'type': 'mixing'},
      );
      await ctrl.refreshOfflineState(uid: 'user_a');
      expect(ctrl.pendingOfflineCount, 1);
      expect(notifications, greaterThan(0));

      // 3. Synchronize successfully -> count drops to 0 and listeners notified.
      final msgOk = await ctrl.syncOfflineRecords();
      expect(msgOk, contains('Synchronized 1'));
      expect(ctrl.pendingOfflineCount, 0);
      expect(svc.uploadedDocs.containsKey('user_a/job_1'), isTrue);

      // 4. Repeated sync is idempotent and does not duplicate records.
      final msgAgain = await ctrl.syncOfflineRecords();
      expect(msgAgain, 'All records are synchronized.');
      expect(svc.uploadedDocs.length, 1);

      // 5. Partial sync failure retains failed record and reports accurate remaining count.
      await OfflineStoreService.instance.queueRecord(
        'user_a',
        'job_2',
        'paint_jobs',
        {'colorCode': '1G3'},
      );
      await OfflineStoreService.instance.queueRecord(
        'user_a',
        'job_3',
        'paint_jobs',
        {'colorCode': 'NH-731P'},
      );
      svc.failDocIds.add('job_3');
      await ctrl.refreshOfflineState(uid: 'user_a');
      expect(ctrl.pendingOfflineCount, 2);

      final msgPartial = await ctrl.syncOfflineRecords();
      expect(msgPartial, contains('Synchronized 1. 1 still waiting'));
      expect(ctrl.pendingOfflineCount, 1);
      final remainingOutbox = await OfflineStoreService.instance.outbox('user_a');
      expect(remainingOutbox.keys, ['job_3']);

      // 6. Account isolation: switching to user_b immediately shows user_b's 0 count.
      svc.currentUid = 'user_b';
      await ctrl.ensureOfflineStateLoaded('user_b');
      expect(ctrl.pendingOfflineCount, 0);

      // Switching back to user_a restores user_a's true 1 remaining record.
      svc.currentUid = 'user_a';
      await ctrl.ensureOfflineStateLoaded('user_a');
      expect(ctrl.pendingOfflineCount, 1);

      // 7. Clearing failure and retrying finishes syncing job_3 cleanly.
      svc.failDocIds.clear();
      await ctrl.syncOfflineRecords();
      expect(ctrl.pendingOfflineCount, 0);
      expect(svc.uploadedDocs.keys, containsAll(['user_a/job_1', 'user_a/job_2', 'user_a/job_3']));
    });
  });
}
