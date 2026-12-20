import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_bank_route_screen.dart';
import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/blood_bank_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_donate_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Choose the group once at the top, then a bank from the list.
class BloodBankScreen extends StatelessWidget {
  const BloodBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Blood banks'),
      body: GetBuilder<BloodBankController>(
        init: BloodBankController(),
        builder: (controller) {
          final bool searching =
              controller.searchController.text.trim().isNotEmpty;
          final List<BloodBank> banks = searching
              ? controller.filterList ?? const []
              : controller.bloodBankList;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller.searchController,
                    onChanged: controller.filterUsers,
                    textInputAction: TextInputAction.search,
                    style: AppText.body,
                    decoration: appInputDecoration(
                        hint: 'Search by name', icon: Icons.search_rounded),
                  ),
                  const SizedBox(height: 16),
                  const Text('Which group are you donating?',
                      style: AppText.label),
                  const SizedBox(height: 8),
                  BloodGroupPicker(
                    selected: controller.selectedGroup,
                    onSelected: (group) {
                      controller.selectedGroup = group;
                      controller.update();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: controller.isLoading && controller.bloodBankList.isEmpty
                  ? const SkeletonList(
                      itemHeight: 170, padding: EdgeInsets.all(20))
                  : banks.isEmpty
                      ? EmptyView(
                          title: searching
                              ? 'No bank with this name'
                              : 'No blood banks yet',
                          message: searching
                              ? 'Check the spelling or try a shorter name.'
                              : 'Registered blood banks will be listed here.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                          itemCount: banks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, index) => Reveal(
                            index: index,
                            child: _BankCard(banks[index], controller),
                          ),
                        ),
            ),
          ]);
        },
      ),
    );
  }
}

class _BankCard extends StatelessWidget {
  final BloodBank bank;
  final BloodBankController controller;
  const _BankCard(this.bank, this.controller);

  @override
  Widget build(BuildContext context) {
    final String? group = controller.selectedGroup;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bank.name, style: AppText.heading),
          InfoLine(
              Icons.location_on_outlined, '${bank.address}, ${bank.city}'),
          InfoLine(Icons.phone_outlined, bank.contactNo),
          InfoLine(Icons.mail_outline_rounded, bank.email),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: AppButton('Show route',
                  compact: true,
                  icon: Icons.map_outlined,
                  style: AppButtonStyle.soft,
                  onPressed: () =>
                      openPage(context, BloodBankRouteScreen(bank: bank))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                group == null ? 'Donate here' : 'Donate $group',
                compact: true,
                icon: Icons.water_drop_outlined,
                onPressed: () {
                  if (group == null) {
                    return AppSnack.error('Choose a blood group first.');
                  }
                  openPage(
                    context,
                    BloodDonateScreen(
                        bloodModel: bank, selectedBloodType: group),
                  );
                },
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
