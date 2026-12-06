import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../formula_code_guide/controllers/formula_code_guide_controller.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_report_model.dart';

class ReportIncorrectFormulaView extends StatefulWidget {
  const ReportIncorrectFormulaView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<ReportIncorrectFormulaView> createState() => _ReportIncorrectFormulaViewState();
}

class _ReportIncorrectFormulaViewState extends State<ReportIncorrectFormulaView> {
  static const _types = [
    'Incorrect quantity',
    'Missing component',
    'Incorrect vehicle information',
    'Unexpected color result',
    'Other',
  ];
  late final Future<PaintFormulaModel?> _future =
      context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
  final _message = TextEditingController();
  String? _type;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<FormulaRequestFeedbackController>().clearPhoto());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FormulaRequestFeedbackController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Report a Formula Issue')),
      body: FutureBuilder<PaintFormulaModel?>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final f = snap.data;
          if (f == null) return const Center(child: Text('Formula not found.'));
          final label = '${f.colorCode} · ${f.brandName} ${f.productLineName}';
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            Text('Version ${f.version}'),
            const SizedBox(height: 12),
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Issue type'),
              value: _type,
              items: [for (final t in _types) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setState(() => _type = v),
            ),
            TextField(
              controller: _message,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Explain the concern',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo),
              label: const Text('Add reference photo (optional)'),
              onPressed: () => c.pickPhoto(),
            ),
            if (c.pickedPhoto != null)
              FutureBuilder<Uint8List>(
                future: c.pickedPhoto!.readAsBytes(),
                builder: (_, s) => s.hasData
                    ? Image.memory(s.data!, height: 120)
                    : const CircularProgressIndicator(),
              ),
            if (c.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(c.error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: c.busy
                  ? null
                  : () async {
                      if (_type == null || _message.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Choose an issue type and explain the concern.')));
                        return;
                      }
                      final uid = context.read<AccountAccessController>().user!.uid;
                      final ok = await c.submitReport(FormulaReportModel(
                        userId: uid,
                        formulaId: f.id,
                        formulaLabel: label,
                        formulaVersion: f.version,
                        issueType: _type!,
                        message: _message.text.trim(),
                      ));
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Report sent to the Admin.')));
                        context.pop();
                      }
                    },
              child: c.busy
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Submit report'),
            ),
          ]);
        },
      ),
    );
  }
}