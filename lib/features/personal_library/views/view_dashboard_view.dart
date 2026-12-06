import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../controllers/personal_library_controller.dart';
import '../models/paint_job_model.dart';
import '../models/saved_formula_model.dart';

class ViewDashboardView extends StatelessWidget {
  const ViewDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AccountAccessController>();
    final lib = context.read<PersonalLibraryController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.person), tooltip: 'My profile', onPressed: () => context.push('/profile')),
          IconButton(icon: const Icon(Icons.logout), onPressed: auth.logOut),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Welcome, ${auth.user?.name ?? ''}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.search),
          label: const Text('Search by factory color code'),
          onPressed: () => context.push('/search-code'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.directions_car),
          label: const Text('Browse colors by vehicle'),
          onPressed: () => context.push('/browse-vehicle'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.help_outline),
          label: const Text('Request a missing formula'),
          onPressed: () => context.push('/request-formula'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.location_searching),
          label: const Text('Where is my paint code?'),
          onPressed: () => context.push('/code-guide'),
        ),
        const Divider(height: 32),
        Text('My library', style: Theme.of(context).textTheme.titleMedium),
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Recent formulas'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/library/recent'),
        ),
        ListTile(
          leading: const Icon(Icons.bookmark),
          title: const Text('Saved formulas'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/library/saved'),
        ),
        ListTile(
          leading: const Icon(Icons.download_for_offline),
          title: const Text('Offline formulas'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/library/offline'),
        ),
        ListTile(
          leading: const Icon(Icons.science),
          title: const Text('Custom formulas'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/library/custom'),
        ),
        ListTile(
          leading: const Icon(Icons.work_history),
          title: const Text('Paint job history'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/library/jobs'),
        ),
        ListTile(
          leading: const Icon(Icons.forum),
          title: const Text('Requests & feedback'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/requests'),
        ),
        const Divider(height: 32),
        Text('Recently opened', style: Theme.of(context).textTheme.titleMedium),
        StreamBuilder<List<SavedFormulaModel>>(
          stream: lib.recent(limit: 3),
          builder: (_, s) {
            if (s.hasError) return Text('${s.error}', style: const TextStyle(color: Colors.red));
            final items = s.data ?? [];
            if (items.isEmpty) return const Text('Nothing yet. Open a formula and it appears here.');
            return Column(children: [
              for (final f in items)
                ListTile(
                  dense: true,
                  title: Text(f.title),
                  subtitle: Text(f.subtitle),
                  onTap: () => context.push('/formula/${f.id}'),
                ),
            ]);
          },
        ),
        const SizedBox(height: 8),
        Text('Latest paint jobs', style: Theme.of(context).textTheme.titleMedium),
        StreamBuilder<List<PaintJobModel>>(
          stream: lib.jobs(limit: 3),
          builder: (_, s) {
            if (s.hasError) return Text('${s.error}', style: const TextStyle(color: Colors.red));
            final items = s.data ?? [];
            if (items.isEmpty) return const Text('No paint jobs yet.');
            return Column(children: [
              for (final j in items)
                ListTile(
                  dense: true,
                  title: Text(j.title.isEmpty ? 'Paint job' : j.title),
                  subtitle: Text('${j.isMixing ? "Mixing session" : "Manual job"} · ${j.dateLabel}'),
                  onTap: () => context.push('/jobs/${j.id}'),
                ),
            ]);
          },
        ),
      ]),
    );
  }
}