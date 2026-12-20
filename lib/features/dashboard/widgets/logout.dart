import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/logout_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks first, then signs the user out and forgets them on this phone.
Future<void> confirmLogout(BuildContext context) async {
  final bool yes = await confirmDialog(
    context,
    icon: Icons.logout_rounded,
    title: 'Log out?',
    message: 'You will not hear about blood requests until you sign in again.',
    confirmLabel: 'Log out',
    cancelLabel: 'Stay signed in',
  );
  if (!yes) return;

  UserController.to.updateAppStatus(false);
  await FirebaseAuth.instance.signOut();
  await (await SharedPreferences.getInstance()).clear();
  Get.delete<UserController>(force: true);
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LogoutScreen()), (_) => false);
}
