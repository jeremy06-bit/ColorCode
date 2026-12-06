import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../formula_code_guide/controllers/formula_code_guide_controller.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_feedback_model.dart';

class FormulaFeedbackView extends StatefulWidget {
  const FormulaFeedbackView({super.key, required this.formulaId});
  final String formulaId;
  @override
  State<FormulaFeedbackView> createState() => _FormulaFeedbackViewState();
}

class _FormulaFeedbackViewState extends State<FormulaFeedbackView> {
  late final Future<PaintFormulaModel?> _future =
      context.read<FormulaCodeGuideController>().getFormula(widget.formulaId);
  final _message = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FormulaRequestFeedbackController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Formula Feedback')),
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
            TextField(
              controller: _message,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Comments, suggestions or observations',
                border: OutlineInputBorder(),
              ),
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
                      if (_message.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Write your feedback first.')));
                        return;
                      }
                      final uid = context.read<AccountAccessController>().user!.uid;
                      final ok = await c.submitFeedback(FormulaFeedbackModel(
                        userId: uid,
                        formulaId: f.id,
                        formulaLabel: label,
                        formulaVersion: f.version,
                        message: _message.text.trim(),
                      ));
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Feedback sent. Thank you!')));
                        context.pop();
                      }
                    },
              child: c.busy
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Submit feedback'),
            ),
          ]);
        },
      ),
    );
  }
}