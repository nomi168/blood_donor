import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/blood_donate_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BloodDonateScreen extends StatelessWidget {
  final BloodBank bloodModel;
  final String selectedBloodType;
  const BloodDonateScreen(
      {super.key, required this.bloodModel, required this.selectedBloodType});

  Future<void> _submit(BuildContext context, BloodDonateController c) async {
    final List<(TextEditingController, String)> required = [
      (c.donorName, 'Enter your name.'),
      (c.donorEmail, 'Your account has no email.'),
      (c.donorNumber, 'Enter your phone number.'),
      (c.donorAddress, 'Enter your address.'),
      (c.donorbloodGroup, 'Your account has no blood group.'),
      (c.bankName, 'This bank has no name.'),
      (c.bankEmail, 'This bank has no email, so it cannot be contacted.'),
      (c.bankAddress, 'This bank has no address.'),
      (c.selectedBlood, 'Choose a blood group.'),
    ];
    for (final (TextEditingController field, String message) in required) {
      if (field.text.isEmpty) return AppSnack.error(message);
    }

    final Map<String, dynamic> payload = {
      'donor_name': c.donorName.text.trim(),
      'donor_email': c.donorEmail.text.trim(),
      'donor_number': c.donorNumber.text.trim(),
      'donor_address': c.donorAddress.text.trim(),
      'donor_blood': c.donorbloodGroup.text.trim(),
      'bank_name': c.bankName.text.trim(),
      'bank_email': c.bankEmail.text.trim(),
      'bank_address': c.bankAddress.text.trim(),
      'selected_blood': c.selectedBlood.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
      'status': ''
    };
    if (!await c.sendEmail(payload)) {
      return AppSnack.error(
          'The blood bank could not be contacted. Please try again.');
    }
    if (!await c.addBloodBankDonor(payload)) {
      return AppSnack.error(
          'Your donation could not be saved. Please try again.');
    }
    AppSnack.success('The blood bank has received your details.');
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Donate to a bank'),
      body: GetBuilder<BloodDonateController>(
        init: BloodDonateController(
            bankModel: bloodModel, selectedBloodType: selectedBloodType),
        builder: (controller) => SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                children: [
                  Reveal(
                    child: BloodTicket(
                      group: controller.selectedBlood.text,
                      tabCaption: 'donation',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Going to', style: AppText.caption),
                          Text(controller.bankName.text,
                              style: AppText.heading),
                          InfoLine(Icons.location_on_outlined,
                              controller.bankAddress.text),
                          InfoLine(Icons.mail_outline_rounded,
                              controller.bankEmail.text),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SectionTitle('Your details'),
                  const SizedBox(height: 4),
                  Text(
                      'Sent to the blood bank together with your blood group (${controller.donorbloodGroup.text}) and email (${controller.donorEmail.text}).',
                      style: AppText.caption),
                  const SizedBox(height: 18),
                  AppField(
                    controller: controller.donorName,
                    label: 'Name',
                    icon: Icons.person_outline_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  AppField(
                    controller: controller.donorNumber,
                    label: 'Phone number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  AppField(
                    controller: controller.donorAddress,
                    label: 'Address',
                    icon: Icons.home_outlined,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: AppButton('Send to blood bank',
                  onPressed: () => _submit(context, controller)),
            ),
          ]),
        ),
      ),
    );
  }
}
