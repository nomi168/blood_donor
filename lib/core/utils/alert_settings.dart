import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How notifications reach a user: with the app's beep or muted, and with or
/// without vibration.
///
/// A notification that arrives while the app is closed is shown by the phone
/// itself, the way the sender asked for it. So the choice is also kept with
/// the user in Firestore, where senders read it.
class AlertSettings {
  final bool sound;
  final bool vibrate;
  const AlertSettings({this.sound = true, this.vibrate = true});

  bool get isMuted => !sound;

  /// Users who never chose get the beep and vibration, as before.
  factory AlertSettings.of(Map<String, dynamic> user) => AlertSettings(
      sound: user['alert_sound'] != false,
      vibrate: user['alert_vibrate'] != false);

  /// Android fixes the sound and vibration of a channel when it is made, so
  /// there is one channel for each choice.
  String get channelId => switch ((sound, vibrate)) {
        (true, true) => 'alerts_sound_vibrate',
        (true, false) => 'alerts_sound',
        (false, true) => 'alerts_vibrate',
        (false, false) => 'alerts_silent',
      };

  /// What Android shows in the phone's settings.
  String get channelName => switch ((sound, vibrate)) {
        (true, true) => 'Sound and vibration',
        (true, false) => 'Sound only',
        (false, true) => 'Vibration only',
        (false, false) => 'Silent',
      };

  static const List<AlertSettings> all = [
    AlertSettings(),
    AlertSettings(vibrate: false),
    AlertSettings(sound: false),
    AlertSettings(sound: false, vibrate: false),
  ];

  static const String _soundKey = 'alert_sound';
  static const String _vibrateKey = 'alert_vibrate';

  /// This phone's choice. Also works while the app is in the background.
  static Future<AlertSettings> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return AlertSettings(
        sound: prefs.getBool(_soundKey) ?? true,
        vibrate: prefs.getBool(_vibrateKey) ?? true);
  }

  /// Keeps it on this phone.
  Future<void> remember() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, sound);
    await prefs.setBool(_vibrateKey, vibrate);
  }

  /// Keeps it on this phone and with the user, for those who notify them.
  Future<void> save(String userId) async {
    await remember();
    try {
      final users = await FirebaseFirestore.instance
          .collection('users')
          .where('id', isEqualTo: userId)
          .limit(1)
          .get();
      await users.docs.firstOrNull?.reference
          .update({_soundKey: sound, _vibrateKey: vibrate});
    } catch (e) {
      logError('The notification choice could not be saved online: $e');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AlertSettings &&
      other.sound == sound &&
      other.vibrate == vibrate;

  @override
  int get hashCode => Object.hash(sound, vibrate);
}
