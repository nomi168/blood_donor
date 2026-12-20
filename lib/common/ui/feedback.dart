import 'package:blood_donor/common/ui/motion.dart';
import 'package:blood_donor/common/ui/widgets.dart';
import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Every short message in the app. Errors are red, the rest is ink.
abstract final class AppSnack {
  static void success(String message, {String title = 'Done'}) =>
      _show(title, message, Icons.check_rounded, AppColors.ink);
  static void info(String message, {String title = 'Please note'}) =>
      _show(title, message, Icons.info_outline_rounded, AppColors.ink);
  static void error(String message, {String title = 'Please check'}) =>
      _show(title, message, Icons.priority_high_rounded, AppColors.red);

  static void _show(String title, String message, IconData icon, Color color) {
    Get.snackbar(
      title,
      message,
      titleText: Text(title,
          style: AppText.label.copyWith(fontSize: 15, color: AppColors.white)),
      messageText: Text(message,
          style: AppText.body.copyWith(fontSize: 14, color: AppColors.white)),
      snackPosition: SnackPosition.TOP,
      backgroundColor: color,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      borderRadius: 18,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 450),
      icon: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Icon(icon, color: AppColors.white),
      ),
    );
  }
}

/// Asks before doing something. Returns true only when confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Not now',
  IconData icon = Icons.help_outline_rounded,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      icon: icon,
      title: title,
      message: message,
      actions: [
        AppButton(confirmLabel,
            onPressed: () => Navigator.pop(dialogContext, true)),
        AppButton(cancelLabel,
            style: AppButtonStyle.soft,
            onPressed: () => Navigator.pop(dialogContext, false)),
      ],
    ),
  );
  return result ?? false;
}

class AppDialog extends StatelessWidget {
  final IconData? icon;
  final Widget? header;
  final String title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;
  const AppDialog(
      {super.key,
      this.icon,
      this.header,
      required this.title,
      this.message,
      this.content,
      required this.actions});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (header != null) header!,
            if (icon != null) DropIcon(icon!, size: 62),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center, style: AppText.title),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: AppColors.inkSoft)),
            ],
            if (content != null) ...[const SizedBox(height: 14), content!],
            const SizedBox(height: 24),
            for (int i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              actions[i],
            ],
          ]),
        ),
      ),
    );
  }
}

/// A filled drop with a tick, for anything that finished well.
class SuccessDrop extends StatelessWidget {
  final double size;
  const SuccessDrop({super.key, this.size = 82});

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: const BloodDropClipper(),
        child: Container(
          width: size * .82,
          height: size,
          color: AppColors.blushStrong,
          child: LiquidFill(
            level: 1,
            child: Align(
              alignment: const Alignment(0, .45),
              child: Icon(Icons.check_rounded,
                  color: AppColors.white, size: size * .42),
            ),
          ),
        ),
      );
}

const String _donationNote =
    'The donor is not responsible for requesting or accepting any kind of money from the recipient. After a successful donation, the admin will issue a thank-you voucher in the coming days. It can be used at selected restaurants, clothing stores and other partner outlets.';
const String _donationNoteUrdu =
    'ڈونر کسی بھی قسم کی رقم لینے یا مانگنے کا ذمہ دار نہیں ہے۔ جب ڈونر کامیابی سے خون عطیہ کر دیتا ہے، تو ایڈمن کی جانب سے آنے والے دنوں میں شکریہ کے طور پر ایک واؤچر جاری کیا جائے گا۔ یہ واؤچر منتخب شدہ ریسٹورنٹس، کپڑوں کی دکانوں اور دیگر پارٹنر آؤٹ لیٹس پر استعمال کیا جا سکتا ہے۔';

/// A text in English and Urdu with its own switch.
class BilingualNote extends StatefulWidget {
  final String english;
  final String urdu;
  const BilingualNote(
      {super.key, this.english = _donationNote, this.urdu = _donationNoteUrdu});

  @override
  State<BilingualNote> createState() => _BilingualNoteState();
}

class _BilingualNoteState extends State<BilingualNote> {
  bool _isUrdu = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(18)),
      child: Column(children: [
        LanguageToggle(
            isUrdu: _isUrdu, onTap: () => setState(() => _isUrdu = !_isUrdu)),
        const SizedBox(height: 12),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              _isUrdu ? widget.urdu : widget.english,
              textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: AppText.caption.copyWith(
                  fontSize: 14,
                  height: _isUrdu ? 1.9 : 1.5,
                  color: AppColors.ink),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Shown after requesting or accepting, with the "no money" note.
class DonationNoteDialog extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback onContinue;
  final String continueLabel;
  const DonationNoteDialog(
      {super.key,
      required this.title,
      this.message,
      required this.onContinue,
      this.continueLabel = 'Continue'});

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      header: const SuccessDrop(),
      title: title,
      message: message,
      content: const BilingualNote(),
      actions: [AppButton(continueLabel, onPressed: onContinue)],
    );
  }
}

/// The blocking loader: a drop that keeps filling up.
class DropLoader extends StatefulWidget {
  final String message;
  const DropLoader(this.message, {super.key});

  @override
  State<DropLoader> createState() => _DropLoaderState();
}

class _DropLoaderState extends State<DropLoader>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 1500);

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      ClipPath(
        clipper: const BloodDropClipper(),
        child: Container(
          width: 44,
          height: 56,
          color: AppColors.blushStrong,
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: loop,
            builder: (_, __) => FractionallySizedBox(
              heightFactor: Curves.easeInOut.transform(loop.value),
              widthFactor: 1,
              child: const ColoredBox(color: AppColors.red),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(widget.message,
            textAlign: TextAlign.center, style: AppText.label),
      ),
    ]);
  }
}
