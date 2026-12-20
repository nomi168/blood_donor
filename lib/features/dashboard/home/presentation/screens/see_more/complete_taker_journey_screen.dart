import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/compete_journey_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompleteTakerJourneyScreen extends StatelessWidget {
  const CompleteTakerJourneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return JourneyEnd(
      heading: 'The blood has arrived',
      message: 'Every step of your request is complete.',
      steps: const [
        ('Blood request', 'You posted what was needed.'),
        ('On the way', 'A donor accepted and set off.'),
        ('Received', 'The donor reached your location.'),
        ('Storage', 'The donation was stored safely.'),
        ('Thank you', 'Your review helps the next patient choose.'),
      ],
      onFinish: () => Get.offAll(() => Dashboard()),
    );
  }
}
