import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/personal_library_controller.dart';
import '../models/saved_formula_model.dart';

class ViewSavedFormulasView extends StatelessWidget {
  const ViewSavedFormulasView({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.read<PersonalLibraryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Formulas')),
      body: StreamBuilder<List<SavedFormulaModel>>(
        stream: lib.saved,
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No saved formulas. Use "Bookmark formula" on a formula.'));
          }
          return ListView(children: [
            for (final f in items)
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: Text(f.title),
                subtitle: Text(f.subtitle),
                onTap: () => context.push('/formula/${f.id}'),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark_remove),
                  tooltip: 'Remove bookmark',
                  onPressed: () => lib.removeSaved(f.id),
                ),
              ),
          ]);
        },
      ),
    );
  }
}