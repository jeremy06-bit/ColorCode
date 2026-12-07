import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/account_access/controllers/account_access_controller.dart';
import 'features/account_access/services/account_access_service.dart';
import 'features/administration/controllers/administration_controller.dart';
import 'features/administration/services/administration_service.dart';
import 'features/formula_request_feedback/controllers/formula_request_feedback_controller.dart';
import 'features/formula_request_feedback/services/formula_request_feedback_service.dart';
import 'features/color_search/controllers/color_search_controller.dart';
import 'features/color_search/services/color_search_service.dart';
import 'features/formula_code_guide/controllers/formula_code_guide_controller.dart';
import 'features/formula_code_guide/services/formula_code_guide_service.dart';
import 'features/paint_calculation_mixing/controllers/paint_calculation_mixing_controller.dart';
import 'features/paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import 'features/personal_library/controllers/personal_library_controller.dart';
import 'features/personal_library/services/personal_library_service.dart';


class ColorCodeApp extends StatefulWidget {
  const ColorCodeApp({super.key});
  @override
  State<ColorCodeApp> createState() => _ColorCodeAppState();
}

class _ColorCodeAppState extends State<ColorCodeApp> {
  late final _auth = AccountAccessController(AccountAccessService());
  late final _router = buildRouter(_auth);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(
            create: (_) => AdministrationController(AdministrationService())),
        // add the other module controllers here as you build them
        ChangeNotifierProvider(
            create: (_) => FormulaRequestFeedbackController(FormulaRequestFeedbackService()),), 
        ChangeNotifierProvider(
            create: (_) => ColorSearchController(ColorSearchService())),
        ChangeNotifierProvider(
            create: (_) => FormulaCodeGuideController(FormulaCodeGuideService())),
        ChangeNotifierProvider(
            create: (_) => PaintCalculationMixingController(PaintCalculationMixingService()),),
        ChangeNotifierProvider(
            create: (_) => PersonalLibraryController(PersonalLibraryService())),
      ],
      child: MaterialApp.router(
        title: 'ColorCode',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: _router,
      ),
    );
  }
}