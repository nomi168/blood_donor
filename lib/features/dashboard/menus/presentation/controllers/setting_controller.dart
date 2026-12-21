import 'package:blood_donor/core/utils/alert_settings.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Sound and Muted are two sides of one choice: turning one on turns the
/// other off. Vibrate stands on its own.
class SettingController extends GetxController {
  AlertSettings alerts = const AlertSettings();

  bool get isSound => alerts.sound;
  bool get isMuted => alerts.isMuted;
  bool get isVibrate => alerts.vibrate;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    alerts = await AlertSettings.load();
    if (!isClosed) update();
  }

  void setSound(bool on) =>
      _change(AlertSettings(sound: on, vibrate: alerts.vibrate));

  void setMuted(bool on) => setSound(!on);

  void setVibrate(bool on) {
    _change(AlertSettings(sound: alerts.sound, vibrate: on));
    // So the user feels what they chose
    if (on) HapticFeedback.vibrate();
  }

  void _change(AlertSettings next) {
    if (next == alerts) return;
    alerts = next;
    update();
    final String? userId = Get.isRegistered<UserController>()
        ? UserController.to.userModel?.id
        : null;
    userId == null ? next.remember() : next.save(userId);
  }
}
