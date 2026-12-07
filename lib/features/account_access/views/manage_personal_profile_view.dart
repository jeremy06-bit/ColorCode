import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/color_code_badge.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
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
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<AccountAccessController>().clearProfileForm());
  }

  @override
  void dispose() {
    _name.dispose();
    _newEmail.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountAccessController>();
    final u = c.user;
    if (u == null) {
      return const Scaffold(
        appBar: IndustrialAppBar(title: 'My Profile'),
        body: BrandedLoadingView(label: 'Loading profile...'),
      );
    }

    return Scaffold(
      appBar: const IndustrialAppBar(title: 'My Profile', showAccentLine: false),
      body: ResponsivePageBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Deep Petrol Teal Profile Header Banner with overlapping 88dp avatar
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: double.infinity,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: AppColors.petrolDeep,
                    border: Border(
                      bottom: BorderSide(color: AppColors.ochreAccent, width: 2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 44, 16, 0),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: AppColors.pureWhite,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.warmBorder, width: 1.5),
                            ),
                            child: ClipOval(
                              child: c.pickedProfilePhoto != null
                                  ? FutureBuilder<Uint8List>(
                                      future: c.pickedProfilePhoto!.readAsBytes(),
                                      builder: (_, s) => s.hasData
                                          ? Image.memory(s.data!, fit: BoxFit.cover)
                                          : const Center(
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                    )
                                  : (u.photoUrl != null && u.photoUrl!.isNotEmpty)
                                      ? SafeNetworkImage(url: u.photoUrl!, fit: BoxFit.cover)
                                      : Container(
                                          color: AppColors.petrolTint,
                                          child: const Icon(
                                            Icons.person,
                                            size: 44,
                                            color: AppColors.petrolPrimary,
                                          ),
                                        ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Material(
                              color: AppColors.ochreAccent,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: c.busy ? null : c.pickProfilePhoto,
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.camera_alt_outlined,
                                    size: 18,
                                    color: AppColors.petrolDeep,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        u.name.isEmpty ? 'ColorCode Member' : u.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(u.email, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          TechTag(
                            label: u.role.toUpperCase(),
                            backgroundColor:
                                u.isAdmin ? AppColors.petrolDeep : AppColors.petrolTint,
                            foregroundColor:
                                u.isAdmin ? AppColors.ochreAccent : AppColors.petrolDeep,
                            icon: u.isAdmin ? Icons.admin_panel_settings : Icons.badge_outlined,
                          ),
                          if (c.pickedProfilePhoto != null)
                            TechTag(
                              label: 'NEW PHOTO READY',
                              backgroundColor: AppColors.ochreSoft,
                              foregroundColor: AppColors.ochreInk,
                              icon: Icons.photo_outlined,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (c.error != null) ...[
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                    const SizedBox(height: 12),
                  ],
                  if (c.info != null) ...[
                    InlineFeedbackBanner(message: c.info!, tone: FeedbackTone.success),
                    const SizedBox(height: 12),
                  ],
                  // Card 1: Personal Info & Verified Email Change
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'PERSONAL INFORMATION',
                          title: 'Profile details',
                        ),
                        const SizedBox(height: 14),
                        IndustrialTextField(
                          controller: _name,
                          label: 'Display name',
                          prefixIcon: Icons.person_outline,
                          enabled: !c.busy,
                        ),
                        const SizedBox(height: 10),
                        IndustrialOutlinedButton(
                          label: c.pickedProfilePhoto == null
                              ? 'Change profile photo'
                              : 'Selected: ${c.pickedProfilePhoto!.name}',
                          icon: Icons.photo_library_outlined,
                          onPressed: c.busy ? null : c.pickProfilePhoto,
                        ),
                        const SizedBox(height: 14),
                        OchrePrimaryButton(
                          label: 'Save profile',
                          icon: Icons.save_outlined,
                          busy: c.busy,
                          onPressed: () => c.saveProfile(_name.text),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Divider(),
                        ),
                        const SectionHeader(
                          overline: 'SECURITY',
                          title: 'Verified email change',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'A verification link is sent to the new address. Your email changes only after you open the link.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        IndustrialTextField(
                          controller: _newEmail,
                          label: 'New email address',
                          prefixIcon: Icons.alternate_email,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !c.busy,
                        ),
                        const SizedBox(height: 12),
                        IndustrialTextField(
                          controller: _password,
                          label: 'Current password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscure,
                          enabled: !c.busy,
                          suffixIcon: IconButton(
                            tooltip: _obscure ? 'Show password' : 'Hide password',
                            icon: Icon(
                              _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        const SizedBox(height: 14),
                        PetrolPrimaryButton(
                          label: 'Verify new email',
                          icon: Icons.mark_email_read_outlined,
                          busy: c.busy,
                          onPressed: () async {
                            final ok = await c.changeEmail(_newEmail.text, _password.text);
                            if (ok) {
                              _newEmail.clear();
                              _password.clear();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Card 2: Account Actions
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(
                          overline: 'SESSION',
                          title: 'Account actions',
                        ),
                        const SizedBox(height: 12),
                        DestructiveButton(
                          label: 'Sign out',
                          icon: Icons.logout,
                          outlined: true,
                          onPressed: c.logOut,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
