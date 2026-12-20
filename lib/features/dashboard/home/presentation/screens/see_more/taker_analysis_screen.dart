import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_anaylsis_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/feedback_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/taker_reach.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// The taker's side of an accepted request.
class TakerAnalysisScreen extends StatelessWidget {
  final DonateAcceptModel donateModel;
  final Completer<GoogleMapController> mapController;
  const TakerAnalysisScreen(
      {super.key, required this.donateModel, required this.mapController});

  Future<void> _confirm(
      BuildContext context, TakerAnaylsisController controller) async {
    final bool yes = await confirmDialog(
      context,
      icon: Icons.water_drop_outlined,
      title: 'Has the blood been donated?',
      message:
          'Confirm only after ${donateModel.donorName} has given blood. This cannot be undone.',
      confirmLabel: 'Yes, Confirm',
      cancelLabel: 'Not yet',
    );
    if (yes && await controller.confirmDonation()) {
      AppSnack.success('Tap Continue to review your donor.',
          title: 'Donation confirmed');
    }
  }

  Future<void> _cancel(
      BuildContext context, TakerAnaylsisController controller) async {
    if (!await confirmCancelRequest(context)) return;
    final bool result = await controller.deleteAcceptedRequest({
      'donor_email': donateModel.donorEmail,
      'email': donateModel.email,
      'is_delete': true,
      'received_status': true,
      'taker_received_status': true,
    });
    if (!result) return;
    Get.offAll(() => Dashboard());
    AppSnack.info('The request has been cancelled.', title: 'Cancelled');
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TakerAnaylsisController>(
      init: TakerAnaylsisController(
          payload: donateModel, mapController: mapController),
      builder: (controller) => MapPage(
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
              onTap: () => controller.showPath(controller.donorLocation)),
          MapButton(Icons.my_location_rounded,
              tooltip: 'My location', onTap: controller.goToCurrentLocation),
        ],
        footer: controller.isNextProcess
            ? AppButton(
                'Continue',
                onPressed: () => openPage(
                  context,
                  FeedbackDonorScreen(
                      donateModel: donateModel,
                      mapController: controller.mapController),
                ),
              )
            : AppButton('Confirm Donation',
                icon: Icons.water_drop_outlined,
                onPressed: () => _confirm(context, controller)),
        children: [
          RouteVessel(
            fromLabel: donateModel.donorName,
            toLabel: donateModel.hospitalName,
            fromImage: donateModel.donorImage,
            fromName: donateModel.donorName,
            eta: formatEta(
                controller.hours, controller.minutes, controller.seconds),
            distanceInKm: controller.distanceInKm,
          ),
          const SizedBox(height: 20),
          AppButton(
            'Follow on the map',
            icon: Icons.map_outlined,
            style: AppButtonStyle.soft,
            onPressed: () => Get.to(
              () => TakerReachScreen(
                acceptModel: donateModel,
                mapController: controller.mapController,
                donorLocation: controller.donorLocation,
              ),
            ),
          ),
          const SizedBox(height: 10),
          DetailRow('Donor', donateModel.donorName),
          DetailRow('Blood group', donateModel.donorBlood),
          DetailRow('Hospital', donateModel.hospitalName),
          DetailRow('When', formatWhen(donateModel.date, donateModel.time)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _cancel(context, controller),
            child: const Text('Cancel request'),
          ),
        ],
      ),
    );
  }
}
