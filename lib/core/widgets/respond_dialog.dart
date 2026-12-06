import 'package:flutter/material.dart';

class RespondDialog extends StatefulWidget {
  const RespondDialog({
    super.key,
    required this.title,
    required this.statuses,
    required this.initialStatus,
    required this.initialResponse,
    required this.onSave,
    this.askFormulaId = false,
    this.initialFormulaId = '',
  });

  final String title, initialStatus, initialResponse, initialFormulaId;
  final List<String> statuses;
  final bool askFormulaId;

  /// Returns null on success, or an error message to show in the dialog.
  final Future<String?> Function(String status, String response, String formulaId) onSave;

  @override
  State<RespondDialog> createState() => _RespondDialogState();
}

class _RespondDialogState extends State<RespondDialog> {
  late String _status = widget.statuses.contains(widget.initialStatus)
      ? widget.initialStatus
      : widget.statuses.first;
  late final _response = TextEditingController(text: widget.initialResponse);
  late final _formulaId = TextEditingController(text: widget.initialFormulaId);
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.onSave(_status, _response.text.trim(), _formulaId.text.trim());
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButton<String>(
            isExpanded: true,
            value: _status,
            items: [for (final s in widget.statuses) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (v) => setState(() => _status = v!),
          ),
          TextField(
            controller: _response,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Response to user'),
          ),
          if (widget.askFormulaId && _status == 'Completed')
            TextField(
              controller: _formulaId,
              decoration: const InputDecoration(labelText: 'Published formula ID (required)'),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Save and respond')),
      ],
    );
  }
}