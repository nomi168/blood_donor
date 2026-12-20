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
        map: AppMap(
          onMapCreated: (map) {
            if (!controller.controllers.isCompleted) {
              controller.controllers.complete(map);
            }
          },
          myLocationEnabled: true,
          polylines: controller.polylines,
          circles: controller.circles,
        ),
        actions: [
          MapButton(Icons.my_location_rounded,
              tooltip: 'Show the route again',
              onTap: controller.getCurrentLocation),
        ],
        children: [
          Obx(
            () => RouteVessel(
              fromLabel: 'You',
              toLabel: model.hospitalName,
              fromImage: model.donorImage,
              fromName: model.donorName,
              eta: formatEta(controller.hours.value, controller.minutes.value,
                  controller.seconds.value),
              distanceInKm: controller.distanceInKm.value,
            ),
          ),
          const SizedBox(height: 16),
          DetailRow('Going to', model.location),
        ],
      ),
    );
  }
}
