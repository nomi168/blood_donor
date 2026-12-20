import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/map_donate_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

/// Last look at a request from the feed before accepting it.
class MapOnDonator extends StatelessWidget {
  final Map<String, dynamic> payload;
  final Completer<GoogleMapController> mapController;
  const MapOnDonator(
      {super.key, required this.payload, required this.mapController});

  Future<void> _accept(
      BuildContext context, MapDonateController controller) async {
    if (controller.shortdistance > 20.0) {
      AppSnack.info('You can only accept requests within 20 km of you.',
          title: 'Too far away');
      Get.offAll(() => Dashboard());
      return;
    }
    final DateTime now = DateTime.now();
    payload['accept_date'] = DateFormat('yyyy-MM-dd', 'en_US').format(now);
    payload['accept_time'] = DateFormat('hh:mm a', 'en_US').format(now);

    if (!await controller.aceeptDonationRequest(payload)) {
      AppSnack.info('Another donor has already accepted this request.',
          title: 'Already accepted');
      Get.offAll(() => Dashboard());
      return;
    }
    controller.sendNotification(payload['email']);
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => DonationNoteDialog(
        title: 'Thank you for helping',
        message:
            '${payload['fullname']} has been told. Start your blood journey from the home page.',
        continueLabel: 'Go to home',
        onContinue: () => Get.offAll(() => Dashboard()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String note = payload['note'] ?? '';
    return GetBuilder<MapDonateController>(
      init: MapDonateController(payload: payload, mapController: mapController),
      builder: (controller) => MapPage(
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
              onTap: () => controller.showPathOnMap(payload['location'])),
          MapButton(Icons.my_location_rounded,
              tooltip: 'My location', onTap: controller.goToCurrentLocation),
        ],
        footer: AppButton('Accept request',
            onPressed: () => _accept(context, controller)),
        children: [
          RequestTicket(
            name: payload['fullname'] ?? '',
            image: payload['image'],
            caption: controller.shortdistance > 0
                ? '${controller.shortdistance.toStringAsFixed(1)} km away'
                : null,
            group: payload['blood'] ?? '',
            hospital: payload['hospitalname'] ?? '',
            location: payload['location'] ?? '',
            when: formatWhen(payload['date'], payload['time']),
            situation: payload['situation'],
          ),
          if (note.trim().isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionTitle('Note from the patient'),
            const SizedBox(height: 6),
            Text(note, style: AppText.body),
          ],
        ],
      ),
    );
  }
}
