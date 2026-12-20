import 'dart:async';

import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_reach_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Live map for the taker, showing how far away the donor is.
class TakerReachScreen extends StatelessWidget {
  final DonateAcceptModel acceptModel;
  final Completer<GoogleMapController> mapController;
  final String donorLocation;
  const TakerReachScreen(
      {super.key,
      required this.acceptModel,
      required this.mapController,
      required this.donorLocation});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TakerReachController>(
      init: TakerReachController(
          payload: acceptModel,
          mapController: mapController,
          donorLocation: donorLocation),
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
          MapButton(Icons.route_outlined,
              tooltip: 'Show the route',
              onTap: () => controller.showPath(donorLocation)),
          MapButton(Icons.my_location_rounded,
              tooltip: 'My location', onTap: controller.goToCurrentLocation),
        ],
        children: [
          RouteVessel(
            fromLabel: acceptModel.donorName,
            toLabel: acceptModel.hospitalName,
            fromImage: acceptModel.donorImage,
            fromName: acceptModel.donorName,
            eta: formatEta(
                controller.hours, controller.minutes, controller.seconds),
            distanceInKm: controller.distanceInKm,
          ),
          const SizedBox(height: 16),
          DetailRow('Coming to', acceptModel.location),
        ],
      ),
    );
  }
}
