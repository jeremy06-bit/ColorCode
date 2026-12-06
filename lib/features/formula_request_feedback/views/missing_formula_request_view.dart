import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_request_model.dart';

class MissingFormulaRequestView extends StatefulWidget {
  const MissingFormulaRequestView({super.key});
  @override
  State<MissingFormulaRequestView> createState() => _MissingFormulaRequestViewState();
}

class _MissingFormulaRequestViewState extends State<MissingFormulaRequestView> {
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _code = TextEditingController();
  final _brand = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<FormulaRequestFeedbackController>().clearPhoto());
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FormulaRequestFeedbackController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Request a Formula')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _make, decoration: const InputDecoration(labelText: 'Make')),
        TextField(controller: _model, decoration: const InputDecoration(labelText: 'Model')),
        TextField(controller: _year, decoration: const InputDecoration(labelText: 'Year')),
        TextField(controller: _code, decoration: const InputDecoration(labelText: 'Factory color code (optional)')),
        TextField(controller: _brand, decoration: const InputDecoration(labelText: 'Preferred paint brand (optional)')),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.photo),
          label: const Text('Add reference photo'),
          onPressed: () => c.pickPhoto(),
        ),
        if (c.pickedPhoto != null)
          FutureBuilder<Uint8List>(
            future: c.pickedPhoto!.readAsBytes(),
            builder: (_, s) => s.hasData
                ? Image.memory(s.data!, height: 120)
                : const CircularProgressIndicator(),
          ),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: c.busy
              ? null
              : () async {
                  if (_make.text.trim().isEmpty ||
                      _model.text.trim().isEmpty ||
                      _year.text.trim().isEmpty) {
                    _toast('Make, model and year are required.');
                    return;
                  }
                  final uid = context.read<AccountAccessController>().user!.uid;
                  final ok = await c.submit(FormulaRequestModel(
                    userId: uid,
                    make: _make.text.trim(),
                    model: _model.text.trim(),
                    year: _year.text.trim(),
                    colorCode: _code.text.trim().toUpperCase(),
                    preferredBrand: _brand.text.trim(),
                  ));
                  if (ok && context.mounted) {
                    _toast('Request submitted. Track it under Requests & feedback.');
                    context.pop();
                  }
                },
          child: c.busy
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Submit formula request'),
        ),
      ]),
    );
  }
}