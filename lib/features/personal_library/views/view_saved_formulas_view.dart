import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/formula_card.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../controllers/personal_library_controller.dart';
import '../models/saved_formula_model.dart';

class ViewSavedFormulasView extends StatelessWidget {
  const ViewSavedFormulasView({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.read<PersonalLibraryController>();
    return Scaffold(
      appBar: const IndustrialAppBar(title: 'Saved Formulas'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: StreamBuilder<List<SavedFormulaModel>>(
        stream: lib.saved,
        builder: (_, s) {
          if (s.hasError) return ErrorStateView(message: '${s.error}');
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) {
            return EmptyStateView(
              icon: Icons.bookmark_border,
              title: 'No bookmarked formulas',
              subtitle:
                  'Tap "Bookmark" on any paint formula sheet to pin it here for fast repeat jobs.',
              actionLabel: 'Search formulas',
              onAction: () => context.push('/search-code'),
            );
          }
          return ResponsivePageBody(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final f = items[i];
                return FormulaCard(
                  colorCode: f.colorCode,
                  brandAndLine: '${f.brandName} ${f.productLineName}'.trim(),
                  variantName: f.variantName,
                  version: f.version,
                  isDemo: f.isDemo,
                  onTap: () => context.push('/formula/${f.id}'),
                  trailing: IconButton(
                    tooltip: 'Remove bookmark',
                    icon: const Icon(Icons.bookmark_remove, color: AppColors.ochreHover),
                    onPressed: () => lib.removeSaved(f.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
