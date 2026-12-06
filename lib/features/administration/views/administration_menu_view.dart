import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../account_access/controllers/account_access_controller.dart';

class AdministrationMenuView extends StatelessWidget {
  const AdministrationMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(String label, String route) => ListTile(
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(route),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(children: [
        tile('1. Manage Vehicle Records', '/admin/vehicles'),
        tile('2. Manage Paint Brands (+ product lines)', '/admin/brands'),
        tile('3. Manage Color Variants', '/admin/variants'),
        tile('4. Manage Formula Database', '/admin/formulas'),
        tile('5. Verify Formula Information', '/admin/verify'),
        tile('6. Manage Formula Requests', '/admin/requests'),
        tile('7. Review Formula Feedback and Reports', '/admin/reviews'),
        tile('8. Manage User Accounts', '/admin/users'),
        const Divider(),
        tile('My profile', '/profile'),
        ListTile(
          title: const Text('Log out'),
          onTap: () => context.read<AccountAccessController>().logOut(),
        ),
      ]),
    );
  }
}