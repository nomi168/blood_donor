import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const String _supportEmail = 'nafeesmazhar1661@gmail.com';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  Future<void> _write() async {
    bool opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'mailto', path: _supportEmail));
    } on PlatformException {
      opened = false;
    }
    if (!opened) {
      AppSnack.info('No email app found. Copy the address instead.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Help center'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 44, 20, 24),
          children: [
            Center(
              child: RippleRings(
                spread: 34,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                      color: AppColors.red, borderRadius: dropRadius(55)),
                  child: const Icon(Icons.support_agent_rounded,
                      color: AppColors.white, size: 50),
                ),
              ),
            ),
            const SizedBox(height: 44),
            Text('How can we help?',
                textAlign: TextAlign.center,
                style: AppText.display.copyWith(fontSize: 30)),
            const SizedBox(height: 10),
            Text(
                'If something in the app is not working, write to us and tell us what happened.',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.inkSoft)),
            const SizedBox(height: 30),
            AppCard(
              color: AppColors.blush,
              child: Column(children: [
                Row(children: [
                  const DropIcon(Icons.mail_outline_rounded,
                      size: 44, filled: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email', style: AppText.caption),
                        SelectableText(_supportEmail, style: AppText.label),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 18),
                AppButton('Write an email', onPressed: _write),
                const SizedBox(height: 10),
                AppButton('Copy address',
                    icon: Icons.copy_rounded,
                    style: AppButtonStyle.outline, onPressed: () {
                  Clipboard.setData(const ClipboardData(text: _supportEmail));
                  AppSnack.success('The email address has been copied.');
                }),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
