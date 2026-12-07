import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/colorcode_logo.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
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
  final _confirmPw = TextEditingController();
  bool _obscurePw = true;
  bool _obscureConfirm = true;
  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pw.dispose();
    _confirmPw.dispose();
    super.dispose();
  }

  void _submit(AccountAccessController c) {
    if (c.busy) return;
    setState(() => _localError = null);
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty || email.isEmpty || _pw.text.isEmpty) {
      setState(() => _localError = 'Please complete all required fields.');
      return;
    }
    if (_confirmPw.text.isNotEmpty && _pw.text != _confirmPw.text) {
      setState(() => _localError = 'Passwords do not match.');
      return;
    }
    c.register(name, email, _pw.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    final errorMsg = _localError ?? c.error;

    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Create Account',
        subtitle: 'COLORCODE REGISTRATION',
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
                  const Center(
                    child: ColorCodeLogo(
                      variant: ColorCodeLogoVariant.primary,
                      height: AppBranding.registerLogoHeight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Set up your technician profile',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Save formulas, track mixing sessions, and request new paint codes.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  IndustrialTextField(
                    controller: _name,
                    label: 'Full name',
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 14),
                  IndustrialTextField(
                    controller: _email,
                    label: 'Email address',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 14),
                  IndustrialTextField(
                    controller: _pw,
                    label: 'Password (6+ chars)',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscurePw,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                    suffixIcon: IconButton(
                      tooltip: _obscurePw ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscurePw ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _obscurePw = !_obscurePw),
                    ),
                  ),
                  const SizedBox(height: 14),
                  IndustrialTextField(
                    controller: _confirmPw,
                    label: 'Confirm password',
                    prefixIcon: Icons.lock_reset_outlined,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    enabled: !c.busy,
                    onSubmitted: (_) => _submit(c),
                    suffixIcon: IconButton(
                      tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const InlineFeedbackBanner(
                    message:
                        'A verification email will be sent to your address after registration.',
                    tone: FeedbackTone.info,
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 12),
                    InlineFeedbackBanner(message: errorMsg, tone: FeedbackTone.error),
                  ],
                  const SizedBox(height: 18),
                  PetrolPrimaryButton(
                    label: 'Create account',
                    icon: Icons.person_add_outlined,
                    busy: c.busy,
                    operational: true,
                    onPressed: () => _submit(c),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: c.busy ? null : () => context.go('/login'),
                    child: const Text(
                      'Already have an account? Back to sign in',
                      textAlign: TextAlign.center,
                    ),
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
