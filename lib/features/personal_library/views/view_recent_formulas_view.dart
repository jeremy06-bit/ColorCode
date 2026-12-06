import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/personal_library_controller.dart';
import '../models/saved_formula_model.dart';

class ViewRecentFormulasView extends StatelessWidget {
  const ViewRecentFormulasView({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.read<PersonalLibraryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Recent Formulas')),
      body: StreamBuilder<List<SavedFormulaModel>>(
        stream: lib.recent(),
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) return const Center(child: Text('No recent formulas yet.'));
          return ListView(children: [
            for (final f in items)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(f.title),
                subtitle: Text(f.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/formula/${f.id}'),
              ),
          ]);
        },
      ),
    );
  }
}