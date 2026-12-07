import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../../core/widgets/status_chip.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Manage User Accounts',
        subtitle: 'ADMIN · AUDITED ACCESS CONTROL',
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: IndustrialTextField(
                label: 'Search by name or email',
                prefixIcon: Icons.search,
                onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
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
                  ],
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<AppUserModel>>(
                stream: _stream,
                builder: (_, s) {
                  if (s.hasError) return ErrorStateView(message: '${s.error}');
                  if (!s.hasData) return const Center(child: CircularProgressIndicator());
                  final items = s.data!.where((u) {
                    if (_filter != 'all' && u.status != _filter) return false;
                    if (_search.isEmpty) return true;
                    return u.name.toLowerCase().contains(_search) ||
                        u.email.toLowerCase().contains(_search);
                  }).toList();
                  if (items.isEmpty) {
                    return const EmptyStateView(
                      icon: Icons.manage_accounts_outlined,
                      title: 'No matching accounts',
                      subtitle: 'Try adjusting your search query or status filter.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final u = items[i];
                      return Material(
                        color: AppColors.pureWhite,
                        borderRadius: AppSpacing.cardBorderRadius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _manage(u),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.cardBorderRadius,
                              border: Border.all(color: AppColors.warmBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.petrolTint,
                                  backgroundImage: (u.photoUrl != null && u.photoUrl!.isNotEmpty)
                                      ? NetworkImage(u.photoUrl!)
                                      : null,
                                  child: (u.photoUrl == null || u.photoUrl!.isEmpty)
                                      ? const Icon(Icons.person, color: AppColors.petrolPrimary)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u.name.isEmpty ? '(No display name)' : u.name,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      Text(
                                        u.email,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          StatusChip(status: u.status, labelOverride: u.statusLabel.toUpperCase()),
                                          TechTag(
                                            label: u.role.toUpperCase(),
                                            backgroundColor: u.isAdmin
                                                ? AppColors.petrolDeep
                                                : AppColors.petrolTint,
                                            foregroundColor: u.isAdmin
                                                ? AppColors.ochreAccent
                                                : AppColors.petrolDeep,
                                          ),
                                        ],
                                      ),
                                      if (u.statusReason.isNotEmpty && !u.isActive) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Reason: ${u.statusReason}',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: AppColors.error,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const Icon(Icons.tune_outlined, color: AppColors.petrolPrimary),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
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

  @override
  void dispose() {
    _name.dispose();
    _reason.dispose();
    super.dispose();
  }

  Map<String, String> get _actions => {
        'name': 'Update display name',
        if (!widget.isSelf && widget.user.status == 'active') 'suspend': 'Suspend account',
        if (!widget.isSelf && widget.user.status != 'deleted')
          'remove': 'Remove account (blocks sign-in)',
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
    return IndustrialDialog(
      title: widget.user.name.isEmpty ? widget.user.email : widget.user.name,
      subtitle: widget.user.email,
      icon: Icons.manage_accounts_outlined,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              const Text('Current status:'),
              StatusChip(
                status: widget.user.status,
                labelOverride: widget.user.statusLabel.toUpperCase(),
              ),
            ],
          ),
          if (widget.isSelf) ...[
            const SizedBox(height: AppSpacing.sm),
            const InlineFeedbackBanner(
              message:
                  'This is your own account. Self-suspension and removal are blocked; only your display name can be updated.',
              tone: FeedbackTone.info,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          IndustrialDropdown<String>(
            label: 'Action',
            value: _action,
            prefixIcon: Icons.tune_outlined,
            items: [
              for (final e in _actions.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: _busy ? null : (v) => setState(() => _action = v!),
          ),
          if (_action == 'name') ...[
            const SizedBox(height: AppSpacing.sm),
            IndustrialTextField(
              controller: _name,
              label: 'New display name',
              enabled: !_busy,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          IndustrialTextField(
            controller: _reason,
            label: 'Audit reason (required)',
            hint: 'Document why this account change is being made...',
            maxLines: 2,
            enabled: !_busy,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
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
          label: 'Save changes',
          busy: _busy,
          fullWidth: false,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
