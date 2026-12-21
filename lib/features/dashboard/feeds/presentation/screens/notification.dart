import 'package:blood_donor/core/utils/alert_settings.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static void requestNotificationPermission() async {
    NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission(
            alert: true,
            announcement: true,
            badge: true,
            carPlay: true,
            criticalAlert: true,
            provisional: true,
            sound: true);
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('user granted provissional permission');
    } else {
      print('user declined permission');
    }
  }

  static Future<void>? _ready;

  static Future<void> _initialize() async {
    await _flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Asked for together with Firebase, at the start
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false)),
    );
  }

  /// Android: one channel per choice of sound and vibration. They have to
  /// exist before a notification arrives with the app closed.
  static Future<void> createChannels() async {
    final android =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    try {
      for (final AlertSettings alerts in AlertSettings.all) {
        await android.createNotificationChannel(AndroidNotificationChannel(
          alerts.channelId,
          alerts.channelName,
          description: 'Blood requests and messages',
          importance: Importance.max,
          playSound: alerts.sound,
          sound: alerts.sound
              ? const RawResourceAndroidNotificationSound('custom_sound')
              : null,
          enableVibration: alerts.vibrate,
        ));
      }
    } catch (e) {
      logError('The notification channels could not be made: $e');
    }
  }

  /// Null when the phone has no token, for example without internet.
  Future<String?> getDeviceToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      logError('No device token: $e');
      return null;
    }
  }

  //  static void showLocalNotification(RemoteMessage message) {
  //   RemoteNotification? notification = message.notification;
  //   AndroidNotification? android = message.notification?.android;

  //   if (notification != null && android != null) {
  //     _flutterLocalNotificationsPlugin.show(
  //       notification.hashCode,
  //       notification.title,
  //       notification.body,
  //       const NotificationDetails(
  //         android: AndroidNotificationDetails(
  //           'default_channel', // channel id
  //           'General Notifications', // channel name
  //           channelDescription: 'This channel is used for general notifications.',
  //           importance: Importance.max,
  //           priority: Priority.high,
  //         ),
  //       ),
  //     );
  //   }
  // }

  Future<void> showNotification(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    if (notification == null) return;

    await (_ready ??= _initialize());
    final AlertSettings alerts = await AlertSettings.load();
    await _flutterLocalNotificationsPlugin.show(
      // Its own id, or it would replace the one before
      message.hashCode & 0x7fffffff,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
            alerts.channelId, alerts.channelName,
            channelDescription: 'Blood requests and messages',
            importance: Importance.max,
            priority: Priority.high,
            playSound: alerts.sound,
            sound: alerts.sound
                ? const RawResourceAndroidNotificationSound('custom_sound')
                : null,
            enableVibration: alerts.vibrate,
            icon: '@mipmap/ic_launcher'),
        iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: alerts.sound,
            sound: alerts.sound ? 'custom_sound.wav' : null),
      ),
    );
    // An iPhone only vibrates together with a sound
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        alerts.isMuted &&
        alerts.vibrate) {
      await HapticFeedback.vibrate();
    }
  }
}
