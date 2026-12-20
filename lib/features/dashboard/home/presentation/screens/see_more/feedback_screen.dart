import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_feedback_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/complete_taker_journey_screen.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class FeedbackDonorScreen extends StatelessWidget {
  final DonateAcceptModel donateModel;
  final Completer<GoogleMapController> mapController;
  const FeedbackDonorScreen(
      {super.key, required this.donateModel, required this.mapController});

  Future<void> _submit(
      BuildContext context, DonorFeedbackController controller) async {
    // Averaged with the donor's earlier rating
    final double earlier = controller.takerRating ?? 0;
    final double rating = controller.selectedRating == -1
        ? earlier
        : (controller.selectedRating + earlier) / 2;

    final bool saved = await controller.updateAcceptDonationData({
      'donor_email': donateModel.donorEmail,
      'rating': rating.toString(),
      'review': controller.review.text.trim(),
    });
    if (!saved) return;
    await controller.updateAcceptanceData(donateModel.id);
    if (context.mounted) {
      openPage(context, const CompleteTakerJourneyScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DonorFeedbackController>(
      init: DonorFeedbackController(
          payload: donateModel, mapController: mapController),
      builder: (controller) => MapPage(
        mapShare: .28,
        map: AppMap(
          initialCameraPosition: controller.kGooglePlex,
          polylines: controller.polylines,
          circles: controller.circles,
          onMapCreated: (map) {
            if (!controller.controllers.isCompleted) {
              controller.controllers.complete(map);
            }
          },
        ),
        actions: [
          MapButton(Icons.route_outlined,
              tooltip: 'Show the route',
              onTap: () => controller.showPathOnMap(donateModel.location)),
          MapButton(Icons.my_location_rounded,
              tooltip: 'My location', onTap: controller.goToCurrentLocation),
        ],
        footer: AppButton('Send review',
            onPressed: () => _submit(context, controller)),
        children: [
          Center(
              child: DropAvatar(
                  url: donateModel.donorImage,
                  name: donateModel.donorName,
                  size: 88)),
          const SizedBox(height: 14),
          Text('How was ${donateModel.donorName}?',
              textAlign: TextAlign.center, style: AppText.title),
          const SizedBox(height: 14),
          DropRating(
            value: controller.selectedRating,
            onChanged: (value) {
              controller.selectedRating = value;
              controller.update();
            },
          ),
          const SizedBox(height: 22),
          AppField(
            controller: controller.review,
            label: 'Your review',
            hint: 'Was the donor on time and helpful?',
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 14),
          DetailRow('Blood group', donateModel.donorBlood),
          DetailRow('Phone', donateModel.donorNumber),
          DetailRow('When', formatWhen(donateModel.date, donateModel.time)),
          DetailRow('Distance',
              '${controller.distanceInKm.toStringAsFixed(2)} km'),
          if (formatEta(
                  controller.hours, controller.minutes, controller.seconds)
              .isNotEmpty)
            DetailRow(
                'Travel time',
                formatEta(controller.hours, controller.minutes,
                    controller.seconds)),
        ],
      ),
    );
  }
}

/// Five drops instead of stars; tapping one fills it and all before it.
class DropRating extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const DropRating({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (int i = 1; i <= 5; i++)
        Pressable(
          semanticLabel: '$i out of 5',
          onTap: () => onChanged(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: ClipPath(
              clipper: const BloodDropClipper(),
              child: Container(
                width: 38,
                height: 48,
                color: AppColors.blushStrong,
                child: LiquidFill(level: value >= i ? 1 : 0, amplitude: 2),
              ),
            ),
          ),
        ),
    ]);
  }
}
