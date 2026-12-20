import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/card_scanning_controller.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CardScanningScreen extends StatelessWidget {
  const CardScanningScreen({super.key});

  Future<void> _confirm(
      BuildContext context, CardScanningController controller) async {
    final bool eligible;
    try {
      eligible = controller.isEligible(
          dob: controller.dobTEController.text,
          doi: controller.doiTEController.text);
    } on FormatException {
      return AppSnack.error(
          'The dates on the card could not be read. Please scan it again.');
    }
    controller.correctcnic = true;
    controller.update();

    if (!eligible) {
      return controller.showNotEligibleDialog(
          userType: UserController.to.userModel!.type);
    }
    final bool saved = await controller.addCnicCardDetail({
      'email': UserController.to.userModel!.email,
      'card_user_name': controller.nameTEController.text.trim(),
      'card_number':
          controller.cnicTEController.text.trim().replaceAll('-', ''),
      'date_of_birth': controller.dobTEController.text.trim(),
      'date_of_cardissue': controller.doiTEController.text.trim(),
      'date_of_cardexpire': controller.doeTEController.text.trim(),
      'card_image': '',
    });
    if (!saved) {
      return AppSnack.error('Your CNIC could not be saved. Please try again.');
    }
    AppSnack.success('Your CNIC is verified.');
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Verify your CNIC'),
      body: SafeArea(
        child: GetBuilder<CardScanningController>(
          init: CardScanningController(),
          builder: (controller) {
            final bool scanned = controller.cnicTEController.text.isNotEmpty;
            return Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Reveal(child: _CnicPreview(controller, scanned: scanned)),
                    const SizedBox(height: 26),
                    Text(
                        scanned
                            ? 'Is everything correct?'
                            : 'Scan both sides of your card',
                        style: AppText.title),
                    const SizedBox(height: 6),
                    Text(
                        scanned
                            ? 'Compare these details with your card. Scan again if something is wrong.'
                            : 'The details are read from the card and filled in above for you.',
                        style: AppText.body.copyWith(color: AppColors.inkSoft)),
                    if (!scanned) ...[
                      const SizedBox(height: 18),
                      const Reveal(
                        index: 2,
                        child: MenuRow(
                            icon: Icons.wb_sunny_outlined,
                            title: 'Use good light, without glare',
                            trailing: SizedBox()),
                      ),
                      const Reveal(
                        index: 3,
                        child: MenuRow(
                            icon: Icons.crop_free_rounded,
                            title: 'Keep the whole card inside the frame',
                            trailing: SizedBox()),
                      ),
                      const Reveal(
                        index: 4,
                        child: MenuRow(
                            icon: Icons.pan_tool_outlined,
                            title: 'Hold your phone still',
                            trailing: SizedBox()),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(children: [
                  if (scanned) ...[
                    AppButton('Confirm details',
                        onPressed: () => _confirm(context, controller)),
                    const SizedBox(height: 10),
                  ],
                  AppButton(scanned ? 'Scan again' : 'Scan CNIC',
                      icon: Icons.document_scanner_outlined,
                      style:
                          scanned ? AppButtonStyle.soft : AppButtonStyle.filled,
                      onPressed: () => controller.scanCnic(ImageSource.camera)),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// The card itself, empty with a scan line until the details are read.
class _CnicPreview extends StatefulWidget {
  final CardScanningController controller;
  final bool scanned;
  const _CnicPreview(this.controller, {required this.scanned});

  @override
  State<_CnicPreview> createState() => _CnicPreviewState();
}

class _CnicPreviewState extends State<_CnicPreview>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 3000);

  @override
  Widget build(BuildContext context) {
    final CardScanningController c = widget.controller;
    Widget value(String label, TextEditingController text) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppText.caption
                    .copyWith(fontSize: 12, color: AppColors.white)),
            const SizedBox(height: 2),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: text.text.isEmpty
                  ? Container(
                      key: const ValueKey('empty'),
                      margin: const EdgeInsets.only(top: 5, bottom: 4),
                      height: 10,
                      width: 76,
                      decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: .28),
                          borderRadius: BorderRadius.circular(5)))
                  : Text(text.text,
                      key: const ValueKey('value'),
                      style: AppText.label.copyWith(color: AppColors.white)),
            ),
          ],
        );

    return CustomPaint(
      foregroundPainter: widget.scanned ? null : _ScanLinePainter(loop),
      child: BloodSurface(
        radius: 26,
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 174),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: value('Name', c.nameTEController)),
                Container(
                  width: 56,
                  height: 64,
                  decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: .18),
                      borderRadius: dropRadius(14)),
                  child: Icon(
                      widget.scanned
                          ? Icons.verified_user_rounded
                          : Icons.person_rounded,
                      color: AppColors.white,
                      size: 32),
                ),
              ]),
              const SizedBox(height: 10),
              Text(
                widget.scanned ? c.cnicTEController.text : '•••••-•••••••-•',
                style: AppText.title.copyWith(
                    color: AppColors.white,
                    letterSpacing: 1,
                    fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              const SizedBox(height: 18),
              Wrap(spacing: 26, runSpacing: 12, children: [
                value('Date of birth', c.dobTEController),
                value('Issued', c.doiTEController),
                value('Expires', c.doeTEController),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanLinePainter extends CustomPainter {
  final Animation<double> progress;
  _ScanLinePainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final double t = 1 - (progress.value * 2 - 1).abs();
    final double y = 14 + (size.height - 28) * Curves.easeInOut.transform(t);
    canvas.drawRect(Rect.fromLTWH(0, y - 18, size.width, 36),
        Paint()..color = AppColors.white.withValues(alpha: .10));
    canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 2
          ..color = AppColors.white);
  }

  @override
  bool shouldRepaint(_ScanLinePainter oldDelegate) => false;
}
