import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/emergency_donor_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmergencyDonorScreen extends StatelessWidget {
  const EmergencyDonorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EmergencyDonorController>(
      init: EmergencyDonorController(),
      builder: (controller) => EmergencyScaffold(
        isUrdu: !controller.isLanguage,
        onLanguage: () {
          controller.isLanguage = !controller.isLanguage;
          controller.update();
        },
        onCall: controller.callEmergencyNumber,
        english:
            'If anyone behaves badly, harasses you or makes you feel unsafe when you meet, call the emergency services on 15 right away.',
        urdu:
            'اگر خون دینے والے اور لینے والے کے درمیان ملاقات کے دوران کسی بھی فریق کو غیر اخلاقی رویے، ہراسانی یا خطرے کا سامنا ہو، تو فوراً ہنگامی سروسز کو "15" پر کال کریں۔',
      ),
    );
  }
}

/// One thing to do on this page, so one button fills it.
class EmergencyScaffold extends StatelessWidget {
  final bool isUrdu;
  final VoidCallback onLanguage;
  final VoidCallback onCall;
  final String english;
  final String urdu;
  final Widget? extra;
  const EmergencyScaffold(
      {super.key,
      required this.isUrdu,
      required this.onLanguage,
      required this.onCall,
      required this.english,
      required this.urdu,
      this.extra});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar('Emergency', actions: [
        LanguageToggle(isUrdu: isUrdu, onTap: onLanguage),
      ]),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (extra != null) ...[extra!, const SizedBox(height: 56)],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 44),
                    child: RippleRings(
                      spread: 52,
                      child: Pressable(
                        semanticLabel: 'Call 15',
                        onTap: onCall,
                        child: Container(
                          width: 196,
                          height: 196,
                          decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: dropRadius(98)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.phone_in_talk_rounded,
                                  color: AppColors.white, size: 34),
                              Text('15',
                                  style: AppText.display.copyWith(
                                      fontSize: 64, color: AppColors.white)),
                              Text(isUrdu ? 'کال کریں' : 'Tap to call',
                                  style: AppText.label
                                      .copyWith(color: AppColors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  EmergencyText(
                      isUrdu: isUrdu, english: english, urdu: urdu),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EmergencyText extends StatelessWidget {
  final bool isUrdu;
  final String english;
  final String urdu;
  const EmergencyText(
      {super.key,
      required this.isUrdu,
      required this.english,
      required this.urdu});

  @override
  Widget build(BuildContext context) => Text(
        isUrdu ? urdu : english,
        textAlign: TextAlign.center,
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        style: AppText.body.copyWith(fontSize: 16, height: isUrdu ? 2 : 1.5),
      );
}
