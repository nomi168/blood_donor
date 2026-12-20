import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/complete_journey_controller..dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompeteJourneyScreen extends StatelessWidget {
  final DonateAcceptModel donateModel;
  const CompeteJourneyScreen({super.key, required this.donateModel});

  Future<void> _finish(CompleteJourneyController controller) async {
    final bool saved = await controller.addDonorHistory({
      'takernaem': donateModel.fullname,
      'takerimage': donateModel.image,
      'takeremail': donateModel.email,
      'takerblood': donateModel.blood,
      'donorname': donateModel.donorName,
      'donoremail': donateModel.donorEmail,
      'donorblood': donateModel.donorBlood,
      'donorimage': donateModel.donorImage
    });
    if (!saved) return;
    final int? count = await controller.getDonorBloodCount();
    // Going on without the count, or the donation would be saved again
    if (count != null) await controller.updateDonorBloodCount(count + 1);
    await controller.updateDonorStatus(donateModel.id);
    await controller.addOrUpdateAvailableDonor();
    controller.updateTakerStatus(donateModel.takerId);
    Get.offAll(() => Dashboard());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CompleteJourneyController>(
      init: CompleteJourneyController(),
      builder: (controller) => JourneyEnd(
        heading: 'Thank you, ${donateModel.donorName}',
        message: 'This is the journey your blood goes on.',
        steps: const [
          ('Donation', 'You gave blood.'),
          ('Processing', 'Your donation is prepared.'),
          ('Testing', 'The lab checks that it is safe.'),
          ('Storage', 'It is kept ready for use.'),
          ('A life helped', 'Your blood reaches someone who needs it.'),
        ],
        onFinish: () => _finish(controller),
      ),
    );
  }
}

/// Last page of a journey, for donors and takers.
class JourneyEnd extends StatelessWidget {
  final String heading;
  final String message;
  final List<(String, String)> steps;
  final VoidCallback onFinish;
  const JourneyEnd(
      {super.key,
      required this.heading,
      required this.message,
      required this.steps,
      required this.onFinish});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Blood journey'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                Reveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(heading, style: AppText.display),
                      const SizedBox(height: 8),
                      Text(message,
                          style:
                              AppText.body.copyWith(color: AppColors.inkSoft)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                JourneyVessel(steps),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: AppButton('Finish', onPressed: onFinish),
          ),
        ]),
      ),
    );
  }
}
