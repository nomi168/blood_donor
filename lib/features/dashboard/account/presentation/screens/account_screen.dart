import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/auth/presentation/screens/card_scanning_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/account_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/edit_profile_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/history_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/refferral_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/voucher_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/faqs_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/privacy_policy_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/setting_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/terms_conditions_screen.dart';
import 'package:blood_donor/features/dashboard/widgets/logout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      UserController.to.updateAppStatus(false);
    } else if (state == AppLifecycleState.resumed) {
      UserController.to.updateAppStatus(true);
    }
  }

  Future<void> _verifyCnic(AccountController controller) async {
    final bool? verified = await controller
        .checkUserCnicVerification(UserController.to.userModel!.email);
    if (!mounted || verified == null) return;
    if (verified) {
      AppSnack.success('Your CNIC is already verified.');
    } else {
      openPage(context, const CardScanningScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final UserModel user = UserController.to.userModel!;
    final bool isDonor = user.type == 'donor';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GetBuilder<AccountController>(
          init: AccountController(),
          builder: (controller) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(children: [
                Expanded(
                    child: Text('Account',
                        style: AppText.display.copyWith(fontSize: 28))),
                AppButton('Edit',
                    icon: Icons.edit_outlined,
                    compact: true,
                    expand: false,
                    style: AppButtonStyle.soft,
                    onPressed: () =>
                        openPage(context, EditProfileScreen(model: user))),
              ]),
              const SizedBox(height: 16),
              Reveal(child: DonorCard(user: user)),
              if (isDonor) ...[
                const SizedBox(height: 14),
                Reveal(index: 1, child: _NextDonation(controller: controller)),
              ],
              const SizedBox(height: 26),
              const SectionTitle('Yours'),
              const SizedBox(height: 6),
              MenuRow(
                  icon: Icons.badge_outlined,
                  title: 'CNIC verification',
                  subtitle: isDonor
                      ? 'Needed before you give blood'
                      : 'Needed before you request blood',
                  onTap: () => _verifyCnic(controller)),
              MenuRow(
                  icon: Icons.history_rounded,
                  title: 'History',
                  onTap: () => openPage(context, const HistoryScreen())),
              if (isDonor)
                MenuRow(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Vouchers',
                    onTap: () => openPage(context, const VoucherScreen())),
              MenuRow(
                  icon: Icons.person_add_alt_outlined,
                  title: 'Invite friends',
                  onTap: () =>
                      openPage(context, const RefferalInvitationScreen())),
              const SizedBox(height: 22),
              const SectionTitle('About the app'),
              const SizedBox(height: 6),
              MenuRow(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () => openPage(context, const SettingsScreen())),
              MenuRow(
                  icon: Icons.help_outline_rounded,
                  title: 'Questions and answers',
                  onTap: () => openPage(context, const FAQsScreen())),
              MenuRow(
                  icon: Icons.description_outlined,
                  title: 'Terms and conditions',
                  onTap: () => openPage(context, const TermsConditionScreen())),
              MenuRow(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  onTap: () => openPage(context, const PrivacyPolicyScreen())),
              const SizedBox(height: 22),
              AppButton('Log out',
                  icon: Icons.logout_rounded,
                  style: AppButtonStyle.outline,
                  onPressed: () => confirmLogout(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The user as a blood donor card.
class DonorCard extends StatelessWidget {
  final UserModel user;
  const DonorCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isDonor = user.type == 'donor';
    return BloodSurface(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
          child: Row(children: [
            DropAvatar(
                url: user.image,
                name: '${user.firstname} ${user.lastname}',
                size: 72,
                ring: AppColors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${user.firstname} ${user.lastname}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppText.heading.copyWith(color: AppColors.white)),
                  if (user.status && user.phonenumber.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(user.phonenumber,
                        style:
                            AppText.caption.copyWith(color: AppColors.white)),
                  ],
                ],
              ),
            ),
          ]),
        ),
        const PulseLine(color: AppColors.white, height: 30, strokeWidth: 1.6),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Row(children: [
            Expanded(child: _fact('Blood group', user.bloodgroup)),
            Expanded(
                child: isDonor
                    ? _fact('Lives helped', '${user.bloodcount}')
                    : _fact('Account', 'Taker')),
          ]),
        ),
      ]),
    );
  }

  Widget _fact(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppText.title.copyWith(color: AppColors.white)),
          Text(label, style: AppText.caption.copyWith(color: AppColors.white)),
        ],
      );
}

/// A drop that fills up again over the 90 days after a donation.
class _NextDonation extends StatelessWidget {
  final AccountController controller;
  const _NextDonation({required this.controller});

  @override
  Widget build(BuildContext context) {
    final Duration left = controller.remainingTime;
    final bool resting = left > Duration.zero;
    final bool available = !controller.availablility;
    return AppCard(
      color: AppColors.blush,
      child: Row(children: [
        ClipPath(
          clipper: const BloodDropClipper(),
          child: SizedBox(
            width: 46,
            height: 58,
            child: ColoredBox(
              color: AppColors.blushStrong,
              child: LiquidFill(
                  amplitude: 2,
                  level: resting
                      ? (1 - left.inHours / (90 * 24)).clamp(.06, .94)
                      : 1),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  !resting
                      ? 'Ready to donate'
                      : left.inDays == 0
                          ? 'Less than a day left'
                          : '${left.inDays} days left',
                  style: AppText.heading),
              const SizedBox(height: 2),
              Text(
                  resting
                      ? 'Until your next donation'
                      : 'You can accept a request now',
                  style: AppText.caption),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatusPill(available ? 'Available' : 'Resting', filled: available),
      ]),
    );
  }
}
