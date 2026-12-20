import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/menus/data/models/terms_condition_model.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/term_condition_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TermsConditionScreen extends StatelessWidget {
  const TermsConditionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Terms and conditions'),
      body: SafeArea(
        child: GetBuilder<TermConditionController>(
          init: TermConditionController(),
          builder: (controller) {
            final TermsConditionModel? accepted =
                controller.termsConditionModel;
            final String? terms =
                controller.adminTermsconditionModel?.termsCondition;
            if (accepted == null && terms == null) {
              return controller.isLoading
                  ? const SkeletonList(itemHeight: 64)
                  : EmptyView(
                      title: 'The terms could not be loaded',
                      message: 'Check your internet connection and try again.',
                      actionLabel: 'Try again',
                      onAction: controller.load);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (accepted != null) ...[
                  const SectionTitle('What you agreed to'),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final (String label, bool agreed) in [
                      ('Eligibility', accepted.eligibility),
                      ('Privacy policy', accepted.privacyPolicy),
                      ('Donation process', accepted.donationProcess),
                      ('Safety', accepted.safety),
                      ('Hygiene', accepted.hygiene),
                    ])
                      StatusPill(label,
                          filled: agreed,
                          icon: agreed
                              ? Icons.check_rounded
                              : Icons.close_rounded),
                  ]),
                  const SizedBox(height: 28),
                ],
                if (terms != null) ...[
                  const SectionTitle('The full text'),
                  const SizedBox(height: 10),
                  SelectableText(terms,
                      style: AppText.body.copyWith(height: 1.6)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
