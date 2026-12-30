import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/assistant/presentation/assistant_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/Invite_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/faqs_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/help_center_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/privacy_policy_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/setting_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/terms_conditions_screen.dart';
import 'package:blood_donor/features/dashboard/widgets/logout.dart';
import 'package:flutter/material.dart';

class MenuSettingScreen extends StatelessWidget {
  const MenuSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, String title, Widget page) =>
        MenuRow(icon: icon, title: title, onTap: () => openPage(context, page));
    return Scaffold(
      appBar: const AppTopBar('Menu'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            row(Icons.settings_outlined, 'Settings', const SettingsScreen()),
            row(Icons.person_add_alt_outlined, 'Invite by SMS',
                const InviteScreen()),
            row(Icons.support_agent_rounded, 'Help center',
                const HelpCenterScreen()),
            row(Icons.question_answer_outlined, 'Ask about blood',
                const AssistantScreen()),
            row(Icons.help_outline_rounded, 'Questions and answers',
                const FAQsScreen()),
            row(Icons.description_outlined, 'Terms and conditions',
                const TermsConditionScreen()),
            row(Icons.privacy_tip_outlined, 'Privacy policy',
                const PrivacyPolicyScreen()),
            const SizedBox(height: 22),
            AppButton('Log out',
                icon: Icons.logout_rounded,
                style: AppButtonStyle.outline,
                onPressed: () => confirmLogout(context)),
          ],
        ),
      ),
    );
  }
}
