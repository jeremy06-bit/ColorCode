import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/account_access_controller.dart';

class RegisterAccountView extends StatefulWidget {
  const RegisterAccountView({super.key});
  @override
  State<RegisterAccountView> createState() => _RegisterAccountViewState();
}

class _RegisterAccountViewState extends State<RegisterAccountView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: _pw, obscureText: true, decoration: const InputDecoration(labelText: 'Password (6+ chars)')),
              if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: c.busy ? null : () => c.register(_name.text.trim(), _email.text.trim(), _pw.text),
                child: const Text('Create account'),
              ),
              TextButton(onPressed: () => context.go('/login'), child: const Text('Back to log in')),
            ]),
          ),
        ),
      ),
    );
  }
}