import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/current_location_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Live map while the donor is travelling.
class CurrentLocationScreen extends StatelessWidget {
  final DonateAcceptModel model;
  const CurrentLocationScreen({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CurrentLocationController>(
      init: CurrentLocationController(model: model),
      builder: (controller) => MapPage(
        mapShare: .6,
        map: AppMap.way(controller,
            donorIsMe: true,
            isTravelling: true,
            followDonor: true,
            onRetry: () => controller.loadMap(openSettings: true)),
        children: [
          RouteVessel(
            fromLabel: 'You',
            toLabel: model.hospitalName,
            fromImage: model.donorImage,
            fromName: model.donorName,
            eta: formatEta(
                controller.hours, controller.minutes, controller.seconds),
            distanceInKm: controller.kmToGo,
            isLoading: controller.isMapLoading,
          ),
          const SizedBox(height: 16),
          DetailRow('Going to', model.location),
        ],
      ),
    );
  }
}
