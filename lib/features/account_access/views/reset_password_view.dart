import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/colorcode_logo.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/account_access_controller.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});
  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit(AccountAccessController c) async {
    if (c.busy) return;
    final ok = await c.resetPassword(_email.text.trim());
    if (ok && mounted) {
      setState(() => _sent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reset link sent. Check your email.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Reset Password',
        subtitle: 'ACCOUNT RECOVERY',
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxAuthWidth),
            child: SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: AppColors.petrolTint,
                        shape: BoxShape.circle,
                      ),
                      child: const ColorCodeLogo(
                        variant: ColorCodeLogoVariant.symbolLight,
                        height: AppBranding.resetSymbolSize,
                        semanticLabel: 'ColorCode symbol',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Recover your account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter the email linked to your ColorCode account and we will send a reset link.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  IndustrialTextField(
                    controller: _email,
                    label: 'Email address',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    enabled: !c.busy,
                    onSubmitted: (_) => _submit(c),
                  ),
                  if (c.error != null) ...[
                    const SizedBox(height: 12),
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                  ],
                  if (_sent && c.error == null) ...[
                    const SizedBox(height: 12),
                    const InlineFeedbackBanner(
                      message: 'Reset link sent. Check your inbox and spam folder.',
                      tone: FeedbackTone.success,
                    ),
                  ],
                  const SizedBox(height: 18),
                  OchrePrimaryButton(
                    label: 'Send Reset Link',
                    icon: Icons.send_outlined,
                    busy: c.busy,
                    operational: true,
                    onPressed: () => _submit(c),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: c.busy ? null : () => context.go('/login'),
                    child: const Text('Back to sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
