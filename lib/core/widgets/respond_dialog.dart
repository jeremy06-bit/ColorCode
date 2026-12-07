import 'package:material_ui/material_ui.dart';
import '../theme/app_spacing.dart';
import 'dialogs/industrial_dialog.dart';
import 'industrial_inputs.dart';
import 'safety_banners.dart';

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

  @override
  void dispose() {
    _response.dispose();
    _formulaId.dispose();
    super.dispose();
  }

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
    return IndustrialDialog(
      title: widget.title,
      icon: Icons.reply_outlined,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IndustrialDropdown<String>(
            label: 'Status',
            value: _status,
            prefixIcon: Icons.flag_outlined,
            items: [
              for (final s in widget.statuses)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: _busy ? null : (v) => setState(() => _status = v!),
          ),
          const SizedBox(height: AppSpacing.md),
          IndustrialTextField(
            controller: _response,
            label: 'Response to user',
            hint: 'Add helpful context or next steps...',
            maxLines: 3,
            enabled: !_busy,
          ),
          if (widget.askFormulaId && _status == 'Completed') ...[
            const SizedBox(height: AppSpacing.md),
            IndustrialTextField(
              controller: _formulaId,
              label: 'Published formula ID (required)',
              hint: 'Paste Firestore published formula ID',
              prefixIcon: Icons.tag,
              isMonospace: true,
              enabled: !_busy,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            InlineFeedbackBanner(message: _error!, tone: FeedbackTone.error),
          ],
        ],
      ),
      actions: [
        IndustrialTextButton(
          label: 'Cancel',
          onPressed: _busy ? null : () => Navigator.pop(context),
        ),
        OchrePrimaryButton(
          label: 'Save and respond',
          busy: _busy,
          fullWidth: false,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
