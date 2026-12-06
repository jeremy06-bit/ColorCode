import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../../account_access/models/app_user_model.dart';
import '../controllers/administration_controller.dart';

class ManageUserAccountsView extends StatefulWidget {
  const ManageUserAccountsView({super.key});
  @override
  State<ManageUserAccountsView> createState() => _ManageUserAccountsViewState();
}

class _ManageUserAccountsViewState extends State<ManageUserAccountsView> {
  late final _stream = context.read<AdministrationController>().users;
  String _filter = 'all'; // all | active | suspended | deleted
  String _search = '';

  void _manage(AppUserModel u) {
    final admin = context.read<AdministrationController>();
    final adminUid = context.read<AccountAccessController>().user!.uid;
    showDialog(
      context: context,
      builder: (_) => _ManageUserDialog(
        user: u,
        isSelf: u.uid == adminUid,
        onSave: (action, name, reason) async {
          final ok = await admin.updateUserAccount(
            u.uid,
            adminUid: adminUid,
            reason: reason,
            name: action == 'name' ? name : null,
            status: switch (action) {
              'suspend' => 'suspended',
              'remove' => 'deleted',
              'reactivate' => 'active',
              _ => null,
            },
          );
          return ok ? null : (admin.error ?? 'Could not save.');
        },
      ),
    );
  }

  Color _chipColor(String status) => switch (status) {
        'suspended' => Colors.orange.shade100,
        'deleted' => Colors.red.shade100,
        _ => Colors.green.shade100,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage User Accounts')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Search by name or email',
            ),
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(spacing: 8, children: [
            for (final f in const {
              'all': 'All',
              'active': 'Active',
              'suspended': 'Suspended',
              'deleted': 'Removed',
            }.entries)
              ChoiceChip(
                label: Text(f.value),
                selected: _filter == f.key,
                onSelected: (_) => setState(() => _filter = f.key),
              ),
          ]),
        ),
        Expanded(
          child: StreamBuilder<List<AppUserModel>>(
            stream: _stream,
            builder: (_, s) {
              if (s.hasError) return Center(child: Text('${s.error}'));
              if (!s.hasData) return const Center(child: CircularProgressIndicator());
              final items = s.data!.where((u) {
                if (_filter != 'all' && u.status != _filter) return false;
                if (_search.isEmpty) return true;
                return u.name.toLowerCase().contains(_search) ||
                    u.email.toLowerCase().contains(_search);
              }).toList();
              if (items.isEmpty) return const Center(child: Text('No accounts match.'));
              return ListView(children: [
                for (final u in items)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundImage: u.photoUrl == null ? null : NetworkImage(u.photoUrl!),
                      child: u.photoUrl == null ? const Icon(Icons.person) : null,
                    ),
                    title: Text(u.name.isEmpty ? '(no name)' : u.name),
                    subtitle: Text('${u.email}\nRole: ${u.role}'
                        '${u.statusReason.isEmpty || u.isActive ? "" : "\nReason: ${u.statusReason}"}'),
                    isThreeLine: true,
                    trailing: Chip(
                      label: Text(u.statusLabel),
                      backgroundColor: _chipColor(u.status),
                    ),
                    onTap: () => _manage(u),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _ManageUserDialog extends StatefulWidget {
  const _ManageUserDialog({required this.user, required this.isSelf, required this.onSave});
  final AppUserModel user;
  final bool isSelf;

  /// action: name | suspend | remove | reactivate. Returns null on success, or an error message.
  final Future<String?> Function(String action, String name, String reason) onSave;

  @override
  State<_ManageUserDialog> createState() => _ManageUserDialogState();
}

class _ManageUserDialogState extends State<_ManageUserDialog> {
  late final _name = TextEditingController(text: widget.user.name);
  final _reason = TextEditingController();
  late String _action = 'name';
  bool _busy = false;
  String? _error;

  Map<String, String> get _actions => {
        'name': 'Update name',
        if (!widget.isSelf && widget.user.status == 'active') 'suspend': 'Suspend account',
        if (!widget.isSelf && widget.user.status != 'deleted') 'remove': 'Remove account (blocks sign-in)',
        if (!widget.isSelf && widget.user.status != 'active') 'reactivate': 'Reactivate account',
      };

  Future<void> _save() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _error = 'A reason is required for every change.');
      return;
    }
    if (_action == 'name' && _name.text.trim().isEmpty) {
      setState(() => _error = 'Name cannot be empty.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.onSave(_action, _name.text.trim(), _reason.text.trim());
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
      title: Text(widget.user.name.isEmpty ? widget.user.email : widget.user.name),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Status: ${widget.user.statusLabel}'),
          if (widget.isSelf)
            const Text('This is your own account, so only the name can be changed.',
                style: TextStyle(fontSize: 12)),
          DropdownButton<String>(
            isExpanded: true,
            value: _action,
            items: [
              for (final e in _actions.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _action = v!),
          ),
          if (_action == 'name')
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'New name')),
          TextField(
            controller: _reason,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Reason (required)'),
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
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Save changes')),
      ],
    );
  }
}