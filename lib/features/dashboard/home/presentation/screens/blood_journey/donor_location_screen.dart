import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_location_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/compete_journey_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/current_location.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The donor's side of an accepted request.
class DonorLocationScreen extends StatelessWidget {
  final DonateAcceptModel donateModel;
  final Completer<GoogleMapController> mapController;
  const DonorLocationScreen(
      {super.key, required this.donateModel, required this.mapController});

  Future<void> _tellOnTheWay(DonorLocationController controller) async {
    controller.tapCount++;
    controller.update();
    final bool sent = await controller.sendNotificationToDonor(
        donateModel.email,
        controller.hours,
        controller.minutes,
        controller.seconds);
    if (sent) {
      return AppSnack.success('${donateModel.fullname} knows you are coming.');
    }
    controller.tapCount = 0;
    controller.update();
    AppSnack.error('The message could not be sent. Please try again.');
  }

  Future<void> _tellArrived(DonorLocationController controller) async {
    controller.tapCountReceived++;
    controller.update();
    final bool sent =
        await controller.sendNotificationToDonorReached(donateModel.email);
    if (!sent) {
      controller.tapCountReceived = 0;
      controller.update();
      return AppSnack.error('The message could not be sent. Please try again.');
    }
    AppSnack.success('${donateModel.fullname} knows you have arrived.');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('ID_${donateModel.id}') ?? false) {
      controller.tapCountReceived = 2;
      controller.update();
    } else {
      await prefs.setBool('ID_${donateModel.id}', true);
    }
  }

  Future<void> _cancel(
      BuildContext context, DonorLocationController controller) async {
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
    return GetBuilder<DonorLocationController>(
      init: DonorLocationController(
          payload: donateModel, mapController: mapController),
      builder: (controller) {
        final bool confirmed = controller.isNextProcess.value;
        final bool arrived = controller.isReceived;
        final bool told = arrived
            ? controller.tapCountReceived >= 1
            : controller.tapCount >= 1;
        return MapPage(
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
          footer: confirmed
              ? AppButton('Continue',
                  onPressed: () => openPage(
                      context, CompeteJourneyScreen(donateModel: donateModel)))
              : AppButton('Start travelling',
                  icon: Icons.navigation_outlined,
                  onPressed: () =>
                      Get.to(() => CurrentLocationScreen(model: donateModel))),
          children: [
            if (confirmed)
              const Reveal(
                child: Column(children: [
                  SuccessDrop(size: 72),
                  SizedBox(height: 12),
                  Text('Your donation is confirmed',
                      textAlign: TextAlign.center, style: AppText.title),
                ]),
              )
            else
              RouteVessel(
                fromLabel: 'You',
                toLabel: donateModel.hospitalName,
                fromImage: donateModel.donorImage,
                fromName: donateModel.donorName,
                eta: formatEta(
                    controller.hours, controller.minutes, controller.seconds),
                distanceInKm: controller.distanceInKm,
              ),
            const SizedBox(height: 20),
            if (!confirmed) ...[
              AppButton(
                told
                    ? '${donateModel.fullname} has been told'
                    : arrived
                        ? 'Tell them I have arrived'
                        : 'Tell them I am on my way',
                icon:
                    told ? Icons.check_rounded : Icons.notifications_outlined,
                style: AppButtonStyle.soft,
                onPressed: told
                    ? null
                    : () => arrived
                        ? _tellArrived(controller)
                        : _tellOnTheWay(controller),
              ),
              const SizedBox(height: 10),
            ],
            DetailRow('Patient', donateModel.fullname),
            DetailRow('Blood group', donateModel.blood),
            DetailRow('Hospital', donateModel.hospitalName),
            DetailRow('Address', donateModel.location),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _cancel(context, controller),
              child: const Text('Cancel request'),
            ),
          ],
        );
      },
    );
  }
}
