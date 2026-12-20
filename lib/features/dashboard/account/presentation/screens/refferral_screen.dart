import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/Invite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const String _appLink =
    'https://play.google.com/store/apps/details?id=com.pakistan.Ebloodpakistan&pcampaignid=web_share';

class RefferalInvitationScreen extends StatelessWidget {
  const RefferalInvitationScreen({super.key});

  Future<void> _open(String url) async {
    bool opened = false;
    try {
      opened = await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened) AppSnack.error('No app on this phone can open that.');
  }

  @override
  Widget build(BuildContext context) {
    final String text =
        Uri.encodeComponent('Check out this blood donation app: $_appLink');
    return Scaffold(
      appBar: const AppTopBar('Invite friends'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Reveal(child: _SharedDrop()),
            const SizedBox(height: 26),
            Text('Bring one more donor',
                textAlign: TextAlign.center,
                style: AppText.display.copyWith(fontSize: 28)),
            const SizedBox(height: 10),
            Text('Every new donor is one more chance for a patient.',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.inkSoft)),
            const SizedBox(height: 28),
            MenuRow(
                icon: Icons.contacts_outlined,
                title: 'Choose from contacts',
                subtitle: 'Send an SMS',
                onTap: () => openPage(context, const InviteScreen())),
            MenuRow(
                icon: FontAwesomeIcons.whatsapp,
                title: 'WhatsApp',
                onTap: () => _open('https://wa.me/?text=$text')),
            MenuRow(
                icon: Icons.mail_outline_rounded,
                title: 'Email',
                onTap: () => _open(
                    'mailto:?subject=${Uri.encodeComponent('E Blood app')}&body=$text')),
            MenuRow(
                icon: Icons.link_rounded,
                title: 'Copy the app link',
                trailing: const Icon(Icons.copy_rounded,
                    size: 20, color: AppColors.red),
                onTap: () {
                  Clipboard.setData(const ClipboardData(text: _appLink));
                  AppSnack.success('The app link has been copied.');
                }),
          ],
        ),
      ),
    );
  }
}

/// One drop in the middle, smaller ones it has reached around it.
class _SharedDrop extends StatelessWidget {
  const _SharedDrop();

  @override
  Widget build(BuildContext context) {
    Widget person(Alignment at, double size, Color color, IconData icon) =>
        Align(
          alignment: at,
          child: Container(
            width: size,
            height: size,
            decoration:
                BoxDecoration(color: color, borderRadius: dropRadius(size / 2)),
            child: Icon(icon,
                size: size * .46,
                color: color == AppColors.red
                    ? AppColors.white
                    : AppColors.red),
          ),
        );
    return ExcludeSemantics(
      child: SizedBox(
        height: 210,
        child: Stack(children: [
          Align(
            child: RippleRings(
              spread: 46,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                    color: AppColors.red, borderRadius: dropRadius(48)),
                child: const Icon(Icons.favorite_rounded,
                    color: AppColors.white, size: 42),
              ),
            ),
          ),
          person(const Alignment(-.86, -.7), 54, AppColors.blushStrong,
              Icons.person_rounded),
          person(const Alignment(.9, -.45), 44, AppColors.red,
              Icons.person_rounded),
          person(const Alignment(-.72, .9), 42, AppColors.red,
              Icons.person_rounded),
          person(const Alignment(.74, .95), 56, AppColors.blushStrong,
              Icons.person_rounded),
        ]),
      ),
    );
  }
}
