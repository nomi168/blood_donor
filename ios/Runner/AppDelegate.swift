import Flutter
import GoogleMaps
import UIKit
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The same key as in AndroidManifest.xml. In Google Cloud it needs
    // "Maps SDK for iOS" as well as "Maps SDK for Android".
    GMSServices.provideAPIKey("AIzaSyC0t7rU7N_NM5EJDsRAVpVYZrYWmUWwmPY")

    // Notifications shown by the app itself, also while it runs in the background
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
