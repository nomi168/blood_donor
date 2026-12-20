import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/manage_address_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/setting_controller.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/help_center_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Settings'),
      body: SafeArea(
        child: GetBuilder<SettingController>(
          init: SettingController(),
          builder: (controller) {
            Widget toggle(IconData icon, String title, bool value,
                    ValueChanged<bool> set) =>
                MenuRow(
                  icon: icon,
                  title: title,
                  onTap: () {
                    set(!value);
                    controller.update();
                  },
                  trailing: DropSwitch(
                      label: title,
                      value: value,
                      onChanged: (on) {
                        set(on);
                        controller.update();
                      }),
                );
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                const SectionTitle('Notifications'),
                const SizedBox(height: 6),
                toggle(Icons.volume_up_outlined, 'Sound',
                    controller.isSwitched, (on) => controller.isSwitched = on),
                toggle(Icons.vibration_rounded, 'Vibrate',
                    controller.isSwitched1, (on) => controller.isSwitched1 = on),
                toggle(Icons.notifications_off_outlined, 'Muted',
                    controller.isSwitched2, (on) => controller.isSwitched2 = on),
                const SizedBox(height: 22),
                const SectionTitle('More'),
                const SizedBox(height: 6),
                MenuRow(
                    icon: Icons.location_on_outlined,
                    title: 'Your addresses',
                    subtitle: 'Where you can travel to donate',
                    onTap: () =>
                        openPage(context, const ManageAddressScreen())),
                MenuRow(
                    icon: Icons.support_agent_rounded,
                    title: 'Help center',
                    onTap: () => openPage(context, const HelpCenterScreen())),
              ],
            );
          },
        ),
      ),
    );
  }
}
