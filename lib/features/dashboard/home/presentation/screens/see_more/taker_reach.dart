import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_reach_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Live map for the taker, showing how far away the donor is.
class TakerReachScreen extends StatelessWidget {
  final DonateAcceptModel acceptModel;
  final String donorLocation;
  const TakerReachScreen(
      {super.key, required this.acceptModel, required this.donorLocation});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TakerReachController>(
      init: TakerReachController(
          payload: acceptModel, donorLocation: donorLocation),
      builder: (controller) => MapPage(
        mapShare: .6,
        map: AppMap.way(controller,
            donorName: acceptModel.donorName,
            donorImage: acceptModel.donorImage,
            onRetry: controller.loadMap),
        children: [
          RouteVessel(
            fromLabel: acceptModel.donorName,
            toLabel: acceptModel.hospitalName,
            fromImage: acceptModel.donorImage,
            fromName: acceptModel.donorName,
            eta: formatEta(
                controller.hours, controller.minutes, controller.seconds),
            distanceInKm: controller.kmToGo,
            isLoading: controller.isMapLoading,
          ),
          const SizedBox(height: 16),
          DetailRow('Coming to', acceptModel.location),
        ],
      ),
    );
  }
}
