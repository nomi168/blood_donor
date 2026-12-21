import 'package:blood_donor/core/utils/push.dart';
// ignore_for_file: use_key_in_widget_constructors, unused_local_variable

import 'dart:developer';

import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/services/notification_storage.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/data/model/notificationModel.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/constroller/notification_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/enum/notification_enum.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/screens/notification_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/notification.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/splash_screen.dart';
import 'package:blood_donor/firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/splashscreens/presentation/screens/main_splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

bool isFromNotification = false;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? userUid = prefs.getString('user_uid');
  if (userUid != null && userUid.isNotEmpty) {
    final userController = Get.put(UserController(), permanent: true);

    await userController.getUserData();

    if (userController.userModel != null) {
      logSuccess("✅ User found: ${userController.userModel!.email}");
    } else {
      logError("⚠️ User model is null — navigating to login screen.");
      // The dashboard can't work without a user
      userUid = null;
    }
  } else {
    logError("⚠️ No saved UID found — first-time user or logged out.");
  }
  await NotificationStorage.initializeNotificationsStorage1();
  Get.put(NotificationsProvider(), permanent: true);
  NotificationServices.requestNotificationPermission();
  NotificationServices.createChannels();
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  FirebaseMessaging.instance.onTokenRefresh.listen(Push.keepToken);

  FirebaseMessaging.instance.getInitialMessage().then((val) async {
    if (val != null) {
      isFromNotification = true;
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((val) async {
    log("on Message opened.............................");

    handleMessage();
  });
  FirebaseMessaging.onMessage.listen((event) async {
    log("on Message.............................");
    log("Foreground notification");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await NotificationStorage.initializeNotificationsStorage1();
    await NotificationServices().showNotification(event);
    await _keepNotification(event);

    await NotificationsProvider.to.loadNotifications();
  });
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // Set the status bar color
    // statusBarBrightness: Brightness.light, // For iOS
    statusBarIconBrightness: Brightness.dark, // For Android
    // systemNavigationBarColor: Colors.blue, // Set the navigation bar color
    systemNavigationBarIconBrightness: Brightness.dark, // For Android
  ));

  runApp(MyApp(userUid: userUid));
}

@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  log("on Bankground handler.............................");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationStorage.initializeNotificationsStorage1();

  await _keepNotification(message);
}

/// Adds [message] to the notifications page. Chat messages are not kept.
Future<void> _keepNotification(RemoteMessage message) async {
  final RemoteNotification? notification = message.notification;
  final String? type = message.data['type'];
  if (notification == null || type == 'chat') return;

  await NotificationStorage.pushNewNotification(NotificationModel(
      id: 12,
      notificationType: switch (type) {
        'accept_notification' ||
        'blood_accept_notification' =>
          NotificationType.promotion,
        _ => NotificationType.order,
      },
      title: notification.title ?? "",
      content: notification.body ?? ""));
}

bool isBottomSheetOpen = false;
Future<void> handleMessage() async {
  if (!isBottomSheetOpen) {
    BuildContext? context = navigatorKey.currentContext;

    if (context != null) {
      isBottomSheetOpen = true;
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      showBarModalBottomSheet(
        animationCurve: Curves.easeInBack,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        context: context,
        builder: (context) {
          return const NotificationScreen(); // Your Notifications widget
        },
      ).whenComplete(() {
        isBottomSheetOpen = false;
      });
    } else {
      debugPrint("⚠️ navigatorKey.currentContext is null");
    }
  }
}

class MyApp extends StatelessWidget {
  final String? userUid;
  // ignore: prefer_const_constructors_in_immutables
  MyApp({required this.userUid});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      child: userUid != null ? const MainSplash() : SplashScreen(),
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,

      // Use builder only if you need to use library outside ScreenUtilInit context
      builder: (_, child) {
        // configEasyLoading();
        return GetMaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            defaultTransition: Transition.native,
            home: child,
            // home: userUid != null ? const MainSplash() : SplashScreen(),
            builder: EasyLoading.init());
      },
    );
  }
}

// void configEasyLoading() {
//   EasyLoading.instance
//     ..backgroundColor = Colors.transparent // remove black box behind indicator
//     ..indicatorColor = Colors.red
//     ..textColor = Colors.white
//     ..maskColor = Colors.transparent // remove dark overlay
//     ..userInteractions = false
//     ..dismissOnTap = false;
// }
