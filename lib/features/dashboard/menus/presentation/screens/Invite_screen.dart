import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/invite_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';

class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Invite by SMS'),
      body: SafeArea(
        child: GetBuilder<InviteController>(
          init: InviteController(),
          builder: (controller) => Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                onChanged: controller.filterContacts,
                textInputAction: TextInputAction.search,
                style: AppText.body,
                decoration: appInputDecoration(
                    hint: 'Search contacts', icon: Icons.search_rounded),
              ),
            ),
            Expanded(
              child: controller.isLoading
                  ? const SkeletonList(itemHeight: 68)
                  : controller.filteredContacts.isEmpty
                      ? const EmptyView(
                          title: 'No contacts to show',
                          message:
                              'Allow the app to see your contacts, or try another name.')
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: controller.filteredContacts.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, indent: 64),
                          itemBuilder: (_, index) {
                            final Contact contact =
                                controller.filteredContacts[index];
                            final String? number =
                                contact.phones.firstOrNull?.number;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: PersonHeader(
                                name: contact.displayName,
                                caption: number ?? 'No phone number',
                                avatarSize: 48,
                                trailing: number == null
                                    ? null
                                    : AppButton('Invite',
                                        compact: true,
                                        expand: false,
                                        style: AppButtonStyle.soft,
                                        onPressed: () =>
                                            controller.sendSMS(number)),
                              ),
                            );
                          },
                        ),
            ),
          ]),
        ),
      ),
    );
  }
}
