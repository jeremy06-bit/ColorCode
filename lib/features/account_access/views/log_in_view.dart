import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/account_access_controller.dart';

class LogInView extends StatefulWidget {
  const LogInView({super.key});
  @override
  State<LogInView> createState() => _LogInViewState();
}

class _LogInViewState extends State<LogInView> {
  final _email = TextEditingController();
  final _pw = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    return Scaffold(
      appBar: AppBar(title: const Text('ColorCode')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: _pw, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
              if (c.error != null) Text(c.error!, style: const TextStyle(color: Colors.red)),
              if (c.blockedMessage != null) Text(c.blockedMessage!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: c.busy ? null : () => c.logIn(_email.text.trim(), _pw.text),
                child: const Text('Log in'),
              ),
              TextButton(onPressed: () => context.go('/register'), child: const Text('Create account')),
              TextButton(onPressed: () => context.go('/reset-password'), child: const Text('Forgot password?')),
            ]),
          ),
        ),
      ),
    );
  }
}