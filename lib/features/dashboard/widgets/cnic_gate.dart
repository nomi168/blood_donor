import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/screens/card_scanning_screen.dart';
import 'package:flutter/material.dart';

/// Explains why a CNIC is needed and opens the scanner.
Future<void> showCnicRequired(BuildContext context) async {
  final bool verify = await confirmDialog(
    context,
    icon: Icons.badge_outlined,
    title: 'Verify your CNIC first',
    message:
        'To keep everyone safe, blood can only be requested or donated after your CNIC is verified. It takes about a minute.',
    confirmLabel: 'Verify now',
    cancelLabel: 'Later',
  );
  if (verify && context.mounted) {
    openPage(context, const CardScanningScreen());
  }
}
