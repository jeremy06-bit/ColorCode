import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/color_search_controller.dart';

class SearchByFactoryColorCodeView extends StatefulWidget {
  const SearchByFactoryColorCodeView({super.key, this.initialCode});
  final String? initialCode;
  @override
  State<SearchByFactoryColorCodeView> createState() => _SearchByFactoryColorCodeViewState();
}

class _SearchByFactoryColorCodeViewState extends State<SearchByFactoryColorCodeView> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode?.trim() ?? '';
    if (code.isNotEmpty) {
      _code.text = code;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => context.read<ColorSearchController>().searchByCode(code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Search by Factory Color Code')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Factory color code (e.g. 040)'),
          onSubmitted: (v) => c.searchByCode(v),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: c.busy ? null : () => c.searchByCode(_code.text),
          child: const Text('Search code'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.document_scanner),
          label: const Text('Scan label'),
          onPressed: () => context.push('/scan-code'),
        ),
        TextButton(
          onPressed: () => context.push('/browse-vehicle'),
          child: const Text('Code missing or unreadable? Browse by vehicle'),
        ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        const Divider(height: 32),
        if (c.busy) const Center(child: CircularProgressIndicator()),
        if (!c.busy && c.codeSearched && c.codeResults.isEmpty) ...[
          const Text('No matching color found. Check the code, try browsing by vehicle, or request a formula.'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/request-formula'),
            child: const Text('Request a formula'),
          ),
        ],
        for (final color in c.codeResults)
          ListTile(
            leading: const Icon(Icons.palette),
            title: Text(color.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/color/${color.id}'),
          ),
      ]),
    );
  }
}