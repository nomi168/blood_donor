import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/privacy_policy_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Privacy policy'),
      body: SafeArea(
        child: GetBuilder<PrivacyPolicyController>(
          init: PrivacyPolicyController(),
          builder: (controller) => controller.privacy_policy.isNotEmpty
              ? SfPdfViewer.network(controller.privacy_policy)
              : controller.isLoading
                  ? const Center(child: DropLoader('Loading the policy'))
                  : EmptyView(
                      title: 'The policy could not be loaded',
                      message: 'Check your internet connection and try again.',
                      actionLabel: 'Try again',
                      onAction: controller.getPrivacyPolicyData),
        ),
      ),
    );
  }
}
