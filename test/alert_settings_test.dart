import 'package:blood_donor/core/utils/alert_settings.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/setting_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // The vibration when Vibrate is turned on
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });
  tearDown(Get.reset);

  Future<SettingController> open() async {
    final settings = Get.put(SettingController());
    await Future<void>.delayed(Duration.zero);
    return settings;
  }

  test('sound and vibration are on at first', () async {
    final settings = await open();
    expect([settings.isSound, settings.isMuted, settings.isVibrate],
        [true, false, true]);
  });

  test('Sound and Muted turn each other off', () async {
    final settings = await open();
    settings.setMuted(true);
    expect([settings.isSound, settings.isMuted], [false, true]);
    settings.setSound(true);
    expect([settings.isSound, settings.isMuted], [true, false]);
    settings.setSound(false);
    expect(settings.isMuted, isTrue);
    settings.setMuted(false);
    expect(settings.isSound, isTrue);
  });

  test('Vibrate stays as it is', () async {
    final settings = await open();
    settings.setVibrate(false);
    settings.setMuted(true);
    settings.setSound(true);
    expect(settings.isVibrate, isFalse);
    settings.setVibrate(true);
    settings.setMuted(true);
    expect(settings.isVibrate, isTrue);
  });

  test('the choice is kept for the notifications', () async {
    final settings = await open();
    settings
      ..setMuted(true)
      ..setVibrate(false);
    await Future<void>.delayed(Duration.zero);
    expect(await AlertSettings.load(),
        const AlertSettings(sound: false, vibrate: false));
    expect((await open()).isMuted, isTrue, reason: 'after opening it again');
  });
}
