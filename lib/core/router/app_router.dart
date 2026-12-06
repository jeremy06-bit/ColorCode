import 'package:go_router/go_router.dart';
import '../../features/account_access/controllers/account_access_controller.dart';
import '../../features/account_access/views/log_in_view.dart';
import '../../features/account_access/views/register_account_view.dart';
import '../../features/account_access/views/reset_password_view.dart';
import '../../features/personal_library/views/view_dashboard_view.dart';
import '../../features/administration/views/manage_user_accounts_view.dart';
import '../../features/administration/views/manage_paint_brands_view.dart';
import '../../features/administration/views/manage_vehicle_records_view.dart';
import '../../features/administration/views/manage_color_variants_view.dart';
import '../../features/administration/views/manage_formula_database_view.dart';
import '../../features/administration/views/verify_formula_information_view.dart';
import '../../features/color_search/views/search_by_factory_color_code_view.dart';
import '../../features/color_search/views/browse_colors_by_vehicle_view.dart';
import '../../features/color_search/views/color_variant_finder_view.dart';
import '../../features/formula_request_feedback/views/missing_formula_request_view.dart';
import '../../features/formula_code_guide/views/paint_brand_selection_view.dart';
import '../../features/formula_code_guide/views/view_paint_formula_view.dart';
import '../../features/formula_code_guide/views/view_code_location_guide_view.dart';
import '../../features/paint_calculation_mixing/views/quantity_calculator_view.dart';
import '../../features/paint_calculation_mixing/views/step_by_step_mixing_guide_view.dart';
import '../../features/paint_calculation_mixing/views/complete_mixing_session_view.dart';
import '../../features/personal_library/views/view_recent_formulas_view.dart';
import '../../features/personal_library/views/view_saved_formulas_view.dart';
import '../../features/personal_library/views/save_custom_formula_view.dart';
import '../../features/personal_library/views/paint_job_history_view.dart';
import '../../features/personal_library/views/view_paint_job_details_view.dart';
import '../../features/formula_request_feedback/views/track_request_status_view.dart';
import '../../features/formula_request_feedback/views/formula_feedback_view.dart';
import '../../features/formula_request_feedback/views/report_incorrect_formula_view.dart';
import '../../features/administration/views/manage_formula_requests_view.dart';
import '../../features/administration/views/review_formula_feedback_and_reports_view.dart';
import '../../features/account_access/views/manage_personal_profile_view.dart';
import '../../features/administration/views/administration_menu_view.dart';
import '../../features/personal_library/views/offline_saved_formulas_view.dart';
import '../../features/color_search/views/scan_factory_color_code_view.dart';

GoRouter buildRouter(AccountAccessController auth) => GoRouter(
      initialLocation: '/login',
      refreshListenable: auth,
      redirect: (context, state) {
        if (auth.loading) return null;
        const publicRoutes = ['/login', '/register', '/reset-password'];
        final isPublic = publicRoutes.contains(state.matchedLocation);
        if (!auth.isLoggedIn) return isPublic ? null : '/login';
        if (isPublic) return auth.isAdmin ? '/admin' : '/home';
        if (state.matchedLocation.startsWith('/admin') && !auth.isAdmin) return '/home';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LogInView()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterAccountView()),
        GoRoute(path: '/reset-password', builder: (_, __) => const ResetPasswordView()),
        GoRoute(path: '/home', builder: (_, __) => const ViewDashboardView()),
        GoRoute(path: '/admin', builder: (_, __) => const AdministrationMenuView()),
        GoRoute(path: '/admin/brands', builder: (_, __) => const ManagePaintBrandsView()),
        GoRoute(path: '/admin/vehicles', builder: (_, __) => const ManageVehicleRecordsView()),
        GoRoute(path: '/admin/variants', builder: (_, __) => const ManageColorVariantsView()),
        GoRoute(path: '/admin/formulas', builder: (_, __) => const ManageFormulaDatabaseView()),
        GoRoute(path: '/admin/verify', builder: (_, __) => const VerifyFormulaInformationView()),
        GoRoute(
          path: '/search-code',
          builder: (_, state) =>
              SearchByFactoryColorCodeView(initialCode: state.uri.queryParameters['code']),
        ),
        GoRoute(path: '/browse-vehicle', builder: (_, __) => const BrowseColorsByVehicleView()),
        GoRoute(  
          path: '/color/:id', 
          builder: (_, state) => ColorVariantFinderView(colorId: state.pathParameters['id']!),
          ),
        GoRoute(path: '/request-formula', builder: (_, __) => const MissingFormulaRequestView()),   
        GoRoute(
          path: '/color/:id/select',
          builder: (_, state) => PaintBrandSelectionView(colorId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/formula/:id',
          builder: (_, state) => ViewPaintFormulaView(formulaId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/code-guide', builder: (_, __) => const ViewCodeLocationGuideView()),
        GoRoute(
          path: '/calculate/:formulaId',
          builder: (_, state) => QuantityCalculatorView(formulaId: state.pathParameters['formulaId']!),
        ),
        GoRoute(path: '/mixing-guide', builder: (_, __) => const StepByStepMixingGuideView()),
        GoRoute(path: '/mixing-review', builder: (_, __) => const CompleteMixingSessionView()),  
        GoRoute(path: '/library/recent', builder: (_, __) => const ViewRecentFormulasView()),
        GoRoute(path: '/library/saved', builder: (_, __) => const ViewSavedFormulasView()),
        GoRoute(path: '/library/custom', builder: (_, __) => const SaveCustomFormulaView()),
        GoRoute(path: '/library/jobs', builder: (_, __) => const PaintJobHistoryView()),
        GoRoute(
          path: '/jobs/:id',
          builder: (_, state) => ViewPaintJobDetailsView(jobId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/requests', builder: (_, __) => const TrackRequestStatusView()),
        GoRoute(
          path: '/formula/:id/feedback',
          builder: (_, state) => FormulaFeedbackView(formulaId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/formula/:id/report',
          builder: (_, state) => ReportIncorrectFormulaView(formulaId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/admin/requests', builder: (_, __) => const ManageFormulaRequestsView()),
        GoRoute(path: '/admin/reviews', builder: (_, __) => const ReviewFormulaFeedbackAndReportsView()), 
        GoRoute(path: '/admin/users', builder: (_, __) => const ManageUserAccountsView()),
        GoRoute(path: '/profile', builder: (_, __) => const ManagePersonalProfileView()),
        GoRoute(path: '/library/offline', builder: (_, __) => const OfflineSavedFormulasView()),
        GoRoute(path: '/calculate-offline', builder: (_, __) => const QuantityCalculatorView(preloaded: true)),
        GoRoute(path: '/scan-code', builder: (_, __) => const ScanFactoryColorCodeView()),
      ],
    );