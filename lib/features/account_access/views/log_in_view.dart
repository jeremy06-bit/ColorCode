import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/colorcode_logo.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/safety_banners.dart';
import '../controllers/account_access_controller.dart';

class LogInView extends StatefulWidget {
  const LogInView({super.key});
  @override
  State<LogInView> createState() => _LogInViewState();
}

class _LogInViewState extends State<LogInView> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _submit(AccountAccessController c) {
    if (c.busy) return;
    c.logIn(_email.text.trim(), _pw.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();

    return Scaffold(
      backgroundColor: AppColors.petrolDeep,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSpacing.maxAuthWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                            child: Column(
                              children: [
                                const ColorCodeLogo(
                                  variant: ColorCodeLogoVariant.reverse,
                                  height: AppBranding.authHeroLogoHeight,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Factory paint codes, verified formulas, and precision mixing.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.pureWhite.withValues(alpha: 0.8),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AppColors.alabasterCanvas,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(AppSpacing.radiusSheet),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Sign in',
                                    style: Theme.of(context).textTheme.displaySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Access your paint formulas, mixing guide, and job log.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  if (c.blockedMessage != null) ...[
                                    const SizedBox(height: 16),
                                    InlineFeedbackBanner(
                                      title: 'Account Access Restricted',
                                      message: c.blockedMessage!,
                                      tone: FeedbackTone.error,
                                    ),
                                  ],
                                  if (c.error != null) ...[
                                    const SizedBox(height: 16),
                                    InlineFeedbackBanner(
                                      message: c.error!,
                                      tone: FeedbackTone.error,
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  IndustrialTextField(
                                    controller: _email,
                                    label: 'Email address',
                                    hint: 'technician@shop.com',
                                    prefixIcon: Icons.mail_outline,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    enabled: !c.busy,
                                  ),
                                  const SizedBox(height: 14),
                                  IndustrialTextField(
                                    controller: _pw,
                                    label: 'Password',
                                    prefixIcon: Icons.lock_outline,
                                    obscureText: _obscure,
                                    textInputAction: TextInputAction.done,
                                    enabled: !c.busy,
                                    onSubmitted: (_) => _submit(c),
                                    suffixIcon: IconButton(
                                      tooltip: _obscure ? 'Show password' : 'Hide password',
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () => setState(() => _obscure = !_obscure),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed:
                                          c.busy ? null : () => context.go('/reset-password'),
                                      child: const Text('Forgot password?'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OchrePrimaryButton(
                                    label: 'Sign In',
                                    icon: Icons.login,
                                    busy: c.busy,
                                    operational: true,
                                    onPressed: () => _submit(c),
                                  ),
                                  const SizedBox(height: 18),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'New to ColorCode?',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      TextButton(
                                        onPressed: c.busy ? null : () => context.go('/register'),
                                        child: const Text('Create account'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
