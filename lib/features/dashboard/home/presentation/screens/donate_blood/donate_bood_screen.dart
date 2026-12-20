import 'package:blood_donor/core/utils/accept_request.dart';
import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donate_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DonateBoodScreen extends StatelessWidget {
  final FeedTakerModel payload;
  const DonateBoodScreen(
      {super.key, required this.payload});

  Future<void> _accept(
      BuildContext context, DonateBloodController controller) async {
    if (controller.distanceInKm > 20.0) {
      AppSnack.info('You can only accept requests within 20 km of you.',
          title: 'Too far away');
      Get.offAll(() => Dashboard());
      return;
    }
    final UserModel user = UserController.to.userModel!;
    final DateTime now = DateTime.now();
    final AcceptResult result = await controller.aceeptDonationRequest({
      'id': '',
      'takerid': payload.takerId,
      'fullname': payload.name,
      'image': payload.image,
      'email': payload.email,
      'hospitalname': payload.hospitalName,
      'date': payload.date,
      'time': payload.time,
      'location': payload.location,
      'note': payload.note,
      'blood': payload.blood,
      'unit': payload.unit,
      'phone_number': payload.number,
      'situation': payload.situation,
      'bloodtype': payload.bloodType,
      'donor_name': '${user.firstname} ${user.lastname}',
      'donor_email': user.email,
      'donor_number': user.phonenumber,
      'donor_image': user.image,
      'donor_blood': user.bloodgroup,
      'accept_date': DateFormat('yyyy-MM-dd', 'en_US').format(now),
      'accept_time': DateFormat('hh:mm a', 'en_US').format(now),
      'status': false,
      'received_status': false,
      'taker_received_status': false,
      'is_delete': false
    });
    if (result == AcceptResult.failed) return;
    if (result != AcceptResult.accepted) {
      Get.offAll(() => Dashboard());
      showNotAccepted(result);
      return;
    }
    controller.sendNotification(payload.email ?? '');
    if (context.mounted) _showAccepted(context);
  }

  void _showAccepted(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => DonationNoteDialog(
        title: 'Thank you for helping',
        message:
            '${payload.name} has been told. Start your blood journey from the home page.',
        continueLabel: 'Go to home',
        onContinue: () => Get.offAll(() => Dashboard()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String note = payload.note ?? '';
    final UserModel user = UserController.to.userModel!;
    return GetBuilder<DonateBloodController>(
      init:
          DonateBloodController(payload: payload),
      builder: (controller) => MapPage(
        map: AppMap.way(controller,
            donorIsMe: true,
            donorName: '${user.firstname} ${user.lastname}',
            donorImage: user.image,
            onRetry: () => controller.loadMap(openSettings: true)),
        footer: AppButton('Accept request',
            onPressed: () => _accept(context, controller)),
        children: [
          RequestTicket(
            name: payload.name ?? '',
            image: payload.image,
            caption: controller.distanceInKm > 0
                ? '${controller.distanceInKm.toStringAsFixed(1)} km away'
                : null,
            group: payload.blood ?? '',
            hospital: payload.hospitalName ?? '',
            location: payload.location ?? '',
            when: formatWhen(payload.date, payload.time),
            situation: payload.situation,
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
