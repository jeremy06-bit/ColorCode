import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/color_search_controller.dart';

class ScanFactoryColorCodeView extends StatefulWidget {
  const ScanFactoryColorCodeView({super.key});
  @override
  State<ScanFactoryColorCodeView> createState() => _ScanFactoryColorCodeViewState();
}

class _ScanFactoryColorCodeViewState extends State<ScanFactoryColorCodeView> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<ColorSearchController>().clearScan());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorSearchController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Factory Color Code')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text(
          'Take or choose a close, sharp photo of the paint plate or sticker. '
          'Always check the recognized code before searching.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          if (!kIsWeb)
            FilledButton.icon(
              icon: const Icon(Icons.photo_camera),
              label: const Text('Use camera'),
              onPressed: () => c.pickLabel(camera: true),
            ),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo),
            label: const Text('Choose photo'),
            onPressed: () => c.pickLabel(),
          ),
        ]),
        if (c.labelPhoto != null) ...[
          const SizedBox(height: 12),
          FutureBuilder<Uint8List>(
            future: c.labelPhoto!.readAsBytes(),
            builder: (_, s) => s.hasData
                ? Image.memory(s.data!, height: 180)
                : const Center(child: CircularProgressIndicator()),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.document_scanner),
            label: Text(c.scanning ? 'Reading...' : 'Read label'),
            onPressed: c.scanning ? null : c.readLabel,
          ),
          if (c.scanning)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(),
            ),
        ],
        if (c.scanError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(c.scanError!, style: const TextStyle(color: Colors.red)),
          ),
        if (c.candidates.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Recognized candidates (tap one):'),
          Wrap(spacing: 8, children: [
            for (final cand in c.candidates)
              ActionChip(
                label: Text(cand),
                onPressed: () => setState(() => _code.text = cand),
              ),
          ]),
        ],
        if (c.scannedText.trim().isNotEmpty)
          ExpansionTile(
            title: const Text('Recognized text'),
            children: [Padding(padding: const EdgeInsets.all(8), child: Text(c.scannedText))],
          ),
        const Divider(height: 32),
        TextField(
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Confirm or edit the code'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            final code = _code.text.trim();
            if (code.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter or pick a code first.')));
              return;
            }
            context.push('/search-code?code=${Uri.encodeQueryComponent(code)}');
          },
          child: const Text('Search this code'),
        ),
        TextButton(
          onPressed: () => context.push('/code-guide'),
          child: const Text('Cannot find the label? See the code location guide'),
        ),
      ]),
    );
  }
}