import 'dart:convert';

import 'package:blood_donor/core/utils/alert_settings.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;

/// Notifications from phone to phone.
///
/// A phone gets another token when the app is installed again, its data is
/// cleared or the user logs out. The old one is dead from then on: Google
/// answers UNREGISTERED. So the token of this phone is saved whenever it
/// changes, and a dead one is taken away from its user.
abstract final class Push {
  static Future<http.Client>? _client;

  /// Signs in once; the client renews its own access.
  static Future<http.Client> _connect() async {
    try {
      return await (_client ??= () async {
        final String key = await rootBundle.loadString('images/json/key1.json');
        return auth.clientViaServiceAccount(
            auth.ServiceAccountCredentials.fromJson(key),
            ['https://www.googleapis.com/auth/firebase.messaging']);
      }());
    } catch (_) {
      _client = null;
      rethrow;
    }
  }

  /// Whether the phone of [userId] will get it. Never throws: what the
  /// notification is about has already happened.
  static Future<bool> send(
      {required String userId,
      required String token,
      required String title,
      required String body,
      String type = 'request_notification',
      AlertSettings alerts = const AlertSettings(),
      http.Client? client,
      Future<void> Function(String userId, String token) forget =
          forgetToken}) async {
    if (token.isEmpty) {
      logError('User $userId has no phone to notify');
      return false;
    }
    try {
      final http.Response response = await (client ?? await _connect()).post(
          Uri.parse(
              'https://fcm.googleapis.com/v1/projects/blood-app-8f4c2/messages:send'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(_message(token, title, body, type, alerts)));
      if (response.statusCode == 200) {
        logSuccess('Notification sent to user $userId');
        return true;
      }
      if (isDeadToken(response)) {
        logError('User $userId has removed the app or got a new token');
        await forget(userId, token);
      } else {
        logError(
            'Notification to user $userId failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      logError('Notification to user $userId failed: $e');
    }
    return false;
  }

  /// [body] gets the full name of who reads it.
  static Future<bool> sendToEmail(String email,
      {required String title,
      required String Function(String name) body,
      String type = 'request_notification'}) async {
    try {
      final users = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      for (final doc in users.docs) {
        final Map<String, dynamic> user = doc.data();
        if (await send(
            userId: user['id'] ?? doc.id,
            token: user['deviceToken'] ?? '',
            title: title,
            body: body('${user['firstname']} ${user['lastname']}'),
            type: type,
            alerts: AlertSettings.of(user))) {
          return true;
        }
      }
    } catch (e) {
      logError('The user to notify could not be found: $e');
    }
    return false;
  }

  static bool isDeadToken(http.Response response) =>
      response.statusCode == 404 && response.body.contains('UNREGISTERED');

  // FCM v1 rejects the whole message if it has a field it doesn't know, so
  // sound and priority have to sit exactly where they are here. With the app
  // closed the phone follows this message, so it carries the reader's choice.
  static Map<String, dynamic> _message(String token, String title, String body,
          String type, AlertSettings alerts) =>
      {
        'message': {
          'token': token,
          'notification': {'title': title, 'body': body},
          'android': {
            'priority': 'HIGH',
            'notification': {
              // Android 8 and newer: the channel decides sound and vibration
              'channel_id': alerts.channelId,
              if (alerts.sound) 'sound': 'custom_sound',
              if (alerts.vibrate) 'default_vibrate_timings': true,
              'icon': 'ic_blood_request',
              'color': '#DE0A1E',
            },
          },
          'apns': {
            'payload': {
              'aps': {
                // An iPhone vibrates with the sound, as set on the phone
                if (alerts.sound) 'sound': 'custom_sound.wav',
                'alert': {'title': title, 'body': body},
              }
            }
          },
          'data': {'type': type, 'id': 'Nomi12345'}
        }
      };

  // ---- the token of this phone

  /// Saves the token of this phone with the signed-in user. Without [token]
  /// it asks for the current one.
  static Future<void> keepToken([String? token]) async {
    if (token == null) _hasLeft = false;
    if (_hasLeft) return;
    if (!Get.isRegistered<UserController>()) return;
    final user = UserController.to.userModel;
    if (user == null) return;
    try {
      if (token == null && defaultTargetPlatform == TargetPlatform.iOS) {
        // An iPhone has no token before Apple has registered it
        for (int i = 0; i < 10; i++) {
          if (await FirebaseMessaging.instance.getAPNSToken() != null) break;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      token ??= await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      await (await _userDoc(user.id))?.update({'deviceToken': token});
    } catch (e) {
      logError('The token of this phone could not be saved: $e');
    }
  }

  /// Deleting a token can make a new one, which is not for the user who leaves.
  static bool _hasLeft = false;

  static Future<DocumentReference<Map<String, dynamic>>?> _userDoc(
          String userId) async =>
      (await FirebaseFirestore.instance
              .collection('users')
              .where('id', isEqualTo: userId)
              .limit(1)
              .get())
          .docs
          .firstOrNull
          ?.reference;

  /// This phone no longer belongs to the user. Call it before signing out.
  static Future<void> leavePhone(String userId) async {
    _hasLeft = true;
    final String? token = await FirebaseMessaging.instance.getToken();
    await Future.wait([
      if (token != null) forgetToken(userId, token),
      FirebaseMessaging.instance.deleteToken(),
    ]);
  }

  /// Unless the user has a new token already.
  static Future<void> forgetToken(String userId, String token) async {
    try {
      final user = await _userDoc(userId);
      if (user == null) return;
      await FirebaseFirestore.instance.runTransaction((change) async {
        final doc = await change.get(user);
        if (doc.data()?['deviceToken'] == token) {
          change.update(user, {'deviceToken': ''});
        }
      });
    } catch (e) {
      logError('The old token of user $userId could not be removed: $e');
    }
  }
}
