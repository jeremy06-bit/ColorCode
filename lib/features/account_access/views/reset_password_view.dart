import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/account_access_controller.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});
  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _email = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: c.busy ? null : () async {
                  final ok = await c.resetPassword(_email.text.trim());
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reset link sent. Check your email.')));
                  }
                },
                child: const Text('Send reset link'),
              ),
              TextButton(onPressed: () => context.go('/login'), child: const Text('Back to log in')),
            ]),
          ),
        ),
      ),
    );
  }
}