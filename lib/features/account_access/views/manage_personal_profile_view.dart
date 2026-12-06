import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/account_access_controller.dart';

class ManagePersonalProfileView extends StatefulWidget {
  const ManagePersonalProfileView({super.key});
  @override
  State<ManagePersonalProfileView> createState() => _ManagePersonalProfileViewState();
}

class _ManagePersonalProfileViewState extends State<ManagePersonalProfileView> {
  late final _name =
      TextEditingController(text: context.read<AccountAccessController>().user?.name ?? '');
  final _newEmail = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<AccountAccessController>().clearProfileForm());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    final u = c.user;
    if (u == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundImage: u.photoUrl == null ? null : NetworkImage(u.photoUrl!),
            child: u.photoUrl == null ? const Icon(Icons.person, size: 44) : null,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.photo),
            label: Text(c.pickedProfilePhoto == null
                ? 'Change profile photo'
                : 'Selected: ${c.pickedProfilePhoto!.name}'),
            onPressed: () => c.pickProfilePhoto(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 8),
        Text('Email: ${u.email}'),
        Text('Role: ${u.role}'),
        const SizedBox(height: 12),
        if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
        if (c.info != null) Text(c.info!, style: const TextStyle(color: Colors.green)),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: c.busy ? null : () => c.saveProfile(_name.text),
          child: c.busy
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save profile'),
        ),
        const Divider(height: 40),
        Text('Change email', style: Theme.of(context).textTheme.titleMedium),
        const Text('A verification link is sent to the new address. Your email changes after you open it.',
            style: TextStyle(fontSize: 12)),
        TextField(
          controller: _newEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'New email address'),
        ),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Current password'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: c.busy
              ? null
              : () async {
                  final ok = await c.changeEmail(_newEmail.text, _password.text);
                  if (ok) {
                    _newEmail.clear();
                    _password.clear();
                  }
                },
          child: const Text('Verify new email'),
        ),
        const Divider(height: 40),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          onPressed: c.logOut,
        ),
      ]),
    );
  }
}