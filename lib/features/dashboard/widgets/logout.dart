import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/logout_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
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

  // Not waiting for long, logging out has to work without internet too
  const Duration limit = Duration(seconds: 4);
  showLoader('logging out...');
  try {
    await UserController.to.updateAppStatus(false).timeout(limit);
    // Or this phone would still get this user's notifications
    final String? id = UserController.to.userModel?.id;
    if (id != null) await Push.leavePhone(id).timeout(limit);
  } catch (e) {
    logError('Logging out without telling the server: $e');
  } finally {
    await EasyLoading.dismiss();
  }
  await FirebaseAuth.instance.signOut();
  await (await SharedPreferences.getInstance()).clear();
  Get.delete<UserController>(force: true);
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LogoutScreen()), (_) => false);
}
