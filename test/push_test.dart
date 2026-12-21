import 'dart:convert';

import 'package:blood_donor/core/utils/alert_settings.dart';
import 'package:blood_donor/core/utils/push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<String> forgotten;
  late List<Map<String, dynamic>> sent;
  setUp(() {
    forgotten = [];
    sent = [];
  });

  Future<bool> send(int status, String answer,
          {String token = 'old',
          AlertSettings alerts = const AlertSettings()}) =>
      Push.send(
          alerts: alerts,
          userId: 'u1',
          token: token,
          title: 'Blood Request',
          body: 'A+ is needed',
          client: MockClient((request) async {
            sent.add(jsonDecode(request.body));
            return http.Response(answer, status);
          }),
          forget: (id, token) async => forgotten.add('$id $token'));

  test('a notification arrives', () async {
    expect(await send(200, '{}'), isTrue);
    expect(sent.single['message']['token'], 'old');
    expect(sent.single['message']['notification'],
        {'title': 'Blood Request', 'body': 'A+ is needed'});
    expect(forgotten, isEmpty);
  });

  test('a dead token is taken away from its user', () async {
    expect(
        await send(
            404,
            '{"error":{"code":404,"message":"NotRegistered",'
            '"details":[{"errorCode":"UNREGISTERED"}]}}'),
        isFalse);
    expect(forgotten, ['u1 old']);
  });

  test('another error leaves the token alone', () async {
    expect(await send(503, '{"error":{"status":"UNAVAILABLE"}}'), isFalse);
    expect(await send(404, '{"error":{"status":"NOT_FOUND"}}'), isFalse);
    expect(forgotten, isEmpty);
  });

  test('nothing is sent to a user without a phone', () async {
    expect(await send(200, '{}', token: ''), isFalse);
    expect(sent, isEmpty);
  });

  group("the reader's choice", () {
    Future<(Map, Map)> sentWith(AlertSettings alerts) async {
      await send(200, '{}', alerts: alerts);
      final message = sent.last['message'];
      return (
        message['android']['notification'] as Map,
        message['apns']['payload']['aps'] as Map
      );
    }

    test('sound and vibration', () async {
      final (android, ios) = await sentWith(const AlertSettings());
      expect(android['channel_id'], 'alerts_sound_vibrate');
      expect(android['sound'], 'custom_sound');
      expect(android['default_vibrate_timings'], isTrue);
      expect(ios['sound'], 'custom_sound.wav');
    });

    test('muted, but vibrating', () async {
      final (android, ios) = await sentWith(const AlertSettings(sound: false));
      expect(android['channel_id'], 'alerts_vibrate');
      expect(android.containsKey('sound'), isFalse);
      expect(android['default_vibrate_timings'], isTrue);
      expect(ios.containsKey('sound'), isFalse);
    });

    test('sound without vibration', () async {
      final (android, _) = await sentWith(const AlertSettings(vibrate: false));
      expect(android['channel_id'], 'alerts_sound');
      expect(android.containsKey('default_vibrate_timings'), isFalse);
    });

    test('silent', () async {
      final (android, ios) =
          await sentWith(const AlertSettings(sound: false, vibrate: false));
      expect(android['channel_id'], 'alerts_silent');
      expect(ios.containsKey('sound'), isFalse);
    });
  });

  test('a user who never chose hears and feels everything', () {
    expect(AlertSettings.of({}), const AlertSettings());
    expect(AlertSettings.of({'alert_sound': false, 'alert_vibrate': true}),
        const AlertSettings(sound: false));
  });
}
