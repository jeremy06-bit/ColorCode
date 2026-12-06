import 'dart:io';

const spec = <String, Map<String, List<String>>>{
  'account_access': {
    'models': ['app_user'],
    'views': ['register_account', 'log_in', 'reset_password', 'manage_personal_profile'],
  },
  'color_search': {
    'models': ['factory_color', 'color_variant', 'vehicle'],
    'views': ['scan_factory_color_code', 'search_by_factory_color_code',
              'browse_colors_by_vehicle', 'color_variant_finder'],
  },
  'formula_code_guide': {
    'models': ['paint_formula', 'formula_component', 'paint_brand', 'product_line'],
    'views': ['view_paint_formula', 'view_code_location_guide', 'paint_brand_selection'],
  },
  'paint_calculation_mixing': {
    'models': ['mixing_session', 'mixing_step'],
    'views': ['quantity_calculator', 'step_by_step_mixing_guide', 'complete_mixing_session'],
  },
  'personal_library': {
    'models': ['paint_job', 'saved_formula', 'custom_formula'],
    'views': ['view_dashboard', 'view_recent_formulas', 'view_saved_formulas',
              'save_custom_formula', 'paint_job_history', 'view_paint_job_details',
              'offline_saved_formulas'],
  },
  'formula_request_feedback': {
    'models': ['formula_request', 'formula_feedback', 'formula_report'],
    'views': ['missing_formula_request', 'track_request_status',
              'formula_feedback', 'report_incorrect_formula'],
  },
  'administration': {
    'models': [],
    'views': ['manage_user_accounts', 'manage_formula_database', 'manage_vehicle_records',
              'manage_color_variants', 'manage_paint_brands', 'verify_formula_information',
              'manage_formula_requests', 'review_formula_feedback_and_reports'],
  },
};

String pascal(String s) =>
    s.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join();
String title(String s) =>
    s.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');

void write(String path, String content) {
  final f = File(path);
  if (f.existsSync()) return; // never overwrites your work
  f.createSync(recursive: true);
  f.writeAsStringSync(content);
}

void main() {
  spec.forEach((module, parts) {
    final base = 'lib/features/$module';
    for (final m in parts['models']!) {
      write('$base/models/${m}_model.dart',
          'class ${pascal(m)}Model {\n  const ${pascal(m)}Model();\n}\n');
    }
    for (final v in parts['views']!) {
      final c = '${pascal(v)}View';
      write('$base/views/${v}_view.dart', '''
import 'package:flutter/material.dart';

class $c extends StatelessWidget {
  const $c({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('${title(v)}')),
      body: const Center(child: Text('TODO')),
    );
  }
}
''');
    }
    write('$base/controllers/${module}_controller.dart', '''
import 'package:flutter/foundation.dart';

class ${pascal(module)}Controller extends ChangeNotifier {}
''');
    write('$base/services/${module}_service.dart',
        'class ${pascal(module)}Service {}\n');
  });
  for (final p in ['core/config', 'core/router', 'core/services']) {
    Directory('lib/$p').createSync(recursive: true);
  }
  stdout.writeln('Scaffold done.');
}