import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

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
          iOS: DarwinInitializationSettings()),
    );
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
    await _flutterLocalNotificationsPlugin.show(
      // Its own id, or it would replace the one before
      message.hashCode & 0x7fffffff,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
            // The default channel in AndroidManifest.xml
            'high_importance_channel',
            'High Importance Notification',
            channelDescription: 'Blood requests and messages',
            importance: Importance.max,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound('custom_sound'),
            icon: '@mipmap/ic_launcher'),
        iOS: DarwinNotificationDetails(
            presentAlert: true, presentBadge: true, presentSound: true),
      ),
    );
  }
}
