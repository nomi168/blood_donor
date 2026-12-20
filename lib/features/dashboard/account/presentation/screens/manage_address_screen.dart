import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/manage_address_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ManageAddressScreen extends StatelessWidget {
  const ManageAddressScreen({super.key});

  Future<void> _save(String type, TextEditingController field,
      Future<bool> Function(dynamic) save) async {
    final String address = field.text.trim();
    if (address.isEmpty) return AppSnack.info('Enter the address first.');
    final bool saved = await save({
      'email': UserController.to.userModel!.email,
      'address': address,
      'type': type,
    });
    if (saved) {
      AppSnack.success('${type.capitalizeFirst} address saved.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Your addresses'),
      body: SafeArea(
        child: GetBuilder<ManageAddressController>(
          init: ManageAddressController(),
          builder: (controller) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text('Add the places you can travel to when you donate blood.',
                  style: AppText.body.copyWith(color: AppColors.inkSoft)),
              const SizedBox(height: 22),
              _AddressCard(
                  icon: Icons.home_outlined,
                  title: 'Home',
                  field: controller.home,
                  onSave: () => _save(
                      'home', controller.home, controller.addHomeAddress)),
              const SizedBox(height: 14),
              _AddressCard(
                  icon: Icons.work_outline_rounded,
                  title: 'Work',
                  field: controller.work,
                  onSave: () => _save(
                      'work', controller.work, controller.addWorkAddress)),
              const SizedBox(height: 14),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: controller.isFormVisible
                    ? AppButton('Add another place',
                        icon: Icons.add_rounded,
                        style: AppButtonStyle.outline, onPressed: () {
                        controller.isFormVisible = false;
                        controller.update();
                      })
                    : _AddressCard(
                        icon: Icons.flight_takeoff_rounded,
                        title: 'Travel',
                        field: controller.travel,
                        onSave: () => _save('travel', controller.travel,
                            controller.addTravelAddress)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final TextEditingController field;
  final VoidCallback onSave;
  const _AddressCard(
      {required this.icon,
      required this.title,
      required this.field,
      required this.onSave});

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(children: [
          AppField(
              label: title,
              hint: 'Street, area and city',
              icon: icon,
              controller: field,
              textCapitalization: TextCapitalization.words),
          const SizedBox(height: 12),
          AppButton('Save ${title.toLowerCase()} address',
              compact: true, onPressed: onSave),
        ]),
      );
}
