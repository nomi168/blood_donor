import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/blood_bank_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// How to get to a blood bank.
class BloodBankRouteScreen extends StatelessWidget {
  final BloodBank bank;
  const BloodBankRouteScreen({super.key, required this.bank});

  @override
  Widget build(BuildContext context) {
    final user = UserController.to.userModel;
    final String name = '${user?.firstname ?? ''} ${user?.lastname ?? ''}';
    return GetBuilder<BloodBankRouteController>(
      init: BloodBankRouteController(bank: bank),
      builder: (controller) => MapPage(
        mapShare: .6,
        map: AppMap.way(controller,
            hospitalIcon: Icons.bloodtype_rounded,
            donorIsMe: true,
            donorName: name,
            donorImage: user?.image,
            onRetry: () => controller.loadMap(openSettings: true)),
        children: [
          RouteVessel(
            fromLabel: 'You',
            toLabel: bank.name,
            fromImage: user?.image,
            fromName: name,
            eta: formatEta(
                controller.hours, controller.minutes, controller.seconds),
            distanceInKm: controller.kmToGo,
            isLoading: controller.isMapLoading,
          ),
          const SizedBox(height: 16),
          DetailRow('Address', bank.address),
          DetailRow('Phone', bank.contactNo),
        ],
      ),
    );
  }
}
