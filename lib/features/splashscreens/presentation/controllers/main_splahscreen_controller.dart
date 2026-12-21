import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/app_version.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/splashscreens/domain/splashscreen_repository.dart';
import 'package:blood_donor/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class MainSplahscreenController extends GetxController {
  final SplashscreenRepository _repository = SplashscreenRepository();
  String? newAppVersion;
  String appVersion = "";
  PackageInfo? packageInfo;

  @override
  void onInit() {
    super.onInit();
    getAppVersion();
  }

  Future<void> getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    appVersion = "${packageInfo.version}";
    update();
    await getNewAppVersion();

    final BuildContext? context = navigatorKey.currentContext;
    if (_storeUrl != null &&
        isUpdateNeeded(appVersion, newAppVersion) &&
        context != null &&
        context.mounted) {
      showUpdateDialog(context);
    } else {
      navigateAfterDelay();
    }
  }

  Future<void> getNewAppVersion() async {
    newAppVersion = null;
    newAppVersion = await getCurrentAppVersion();
    update();
  }

  /// Fill in the App Store link once the app is there. Until then iPhones are
  /// not asked to update.
  static const String appStoreUrl = '';

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  String? get _storeUrl => _isIos
      ? (appStoreUrl.isEmpty ? null : appStoreUrl)
      : 'https://play.google.com/store/apps/details?id=com.pakistan.Ebloodpakistan';

  void openPlayStore() async {
    final uri = Uri.parse(_storeUrl!);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AppDialog(
          icon: Icons.system_update_rounded,
          title: 'Update needed',
          message:
              'A new version of eBlood is ready. Update the app to keep requesting and donating blood.',
          actions: [
            AppButton('Update', onPressed: openPlayStore),
            // iOS doesn't let an app close itself
            if (!_isIos)
              AppButton('Close app',
                  style: AppButtonStyle.soft,
                  onPressed: () => SystemNavigator.pop()),
          ],
        ),
      ),
    );
  }

  void navigateAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      navigatorKey.currentState?.pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return const Dashboard();
          },
          transitionDuration: const Duration(microseconds: 100),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(10.0, 0.0); // slide in from the right
            const end = Offset.zero;
            const curve = Curves.easeInOutQuart;

            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        ),
      );
    });
  }

  Future<String?> getCurrentAppVersion() async {
    try {
      return await _repository.getCurrentAppVersion();
    } catch (e) {
      Helper.handleError(e, 'Error while getting app version!');
      return null;
    }
  }
}
