import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/emergency_taker_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/emergency_help/emergency_donor_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmergencyTakerScreen extends StatelessWidget {
  const EmergencyTakerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EmergencyTakerController>(
      init: EmergencyTakerController(),
      builder: (controller) {
        final bool isUrdu = !controller.isLanguage;
        return EmergencyScaffold(
          isUrdu: isUrdu,
          onLanguage: () {
            controller.isLanguage = !controller.isLanguage;
            controller.update();
          },
          onCall: controller.callEmergencyNumber,
          english:
              'If a donor behaves badly, harasses you or makes you feel unsafe when you meet, call the emergency services on 15 right away.',
          urdu:
              'اگر آپ کسی ڈونر سے بالمشافہ ملاقات کر رہے ہیں اور کسی بھی قسم کے غیر اخلاقی رویے، ہراسانی یا خطرے کا سامنا کرتے ہیں، تو فوراً ہنگامی سروسز کو "15" پر کال کریں۔',
          extra: controller.isLoading
              ? const SkeletonList(
                  count: 1, itemHeight: 210, padding: EdgeInsets.zero)
              : controller.takerModel?.isEmergencyHelp == true
                  ? _VirtualBloodBank(controller, isUrdu: isUrdu)
                  : null,
        );
      },
    );
  }
}

/// Takers with an open request can reach the virtual blood bank: at once when
/// the request is critical, otherwise six hours after posting it.
class _VirtualBloodBank extends StatelessWidget {
  final EmergencyTakerController controller;
  final bool isUrdu;
  const _VirtualBloodBank(this.controller, {required this.isUrdu});

  static const Duration _wait = Duration(hours: 6);

  @override
  Widget build(BuildContext context) {
    final Duration? remaining = controller.remainingTime;
    final bool ready = controller.showButton ||
        controller.takerModel!.situation == 'critical';
    String two(int value) => value.toString().padLeft(2, '0');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration:
          BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(26)),
      child: Column(children: [
        Text(isUrdu ? 'ورچوئل بلڈ بینک' : 'Virtual blood bank',
            style: AppText.title),
        const SizedBox(height: 10),
        EmergencyText(
          isUrdu: isUrdu,
          english:
              'No donor yet? Call 15 and press 4. The virtual blood bank arranges emergency blood close to you.',
          urdu:
              'اگر آپ کو ایمرجنسی مدد کی ضرورت ہو، تو براہ کرم "15" پر کال کریں۔ کال کے دوران مینو کو غور سے سنیں اور 4 دبائیں۔ آپ کو ورچوئل بلڈ بینک سے منسلک کر دیا جائے گا، جو آپ کے قریبی مقام سے ایمرجنسی خون کا انتظام کرتا ہے۔',
        ),
        const SizedBox(height: 18),
        if (ready)
          AppButton('Call the virtual blood bank',
              icon: Icons.phone_in_talk_rounded,
              onPressed: controller.callEmergencyNumber)
        else if (remaining != null)
          ClipRRect(
            borderRadius: dropRadius(18),
            child: Container(
              width: double.infinity,
              color: AppColors.blushStrong,
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor:
                          (1 - remaining.inSeconds / _wait.inSeconds)
                              .clamp(0, 1)
                              .toDouble(),
                      heightFactor: 1,
                      child: ColoredBox(
                          color: AppColors.red.withValues(alpha: .22)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Available in ${two(remaining.inHours)}:${two(remaining.inMinutes % 60)}:${two(remaining.inSeconds % 60)}',
                    style: AppText.heading.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}
