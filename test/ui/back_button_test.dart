import 'package:blood_donor/features/dashboard/account/presentation/controllers/user_swticher_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/home_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';
import 'harness.dart';

// ignore_for_file: must_call_super

class _Switcher extends UserSwticherController {
  @override
  void onInit() {}
}

void main() {
  setUpAll(prepareApp);
  tearDown(Get.reset);

  testWidgets('back goes to Home, then asks before closing', (t) async {
    final List<String> system = [];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/geolocator'),
        (call) async => call.method == 'checkPermission' ? 3 : null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      system.add(call.method == 'SystemNavigator.setFrameworkHandlesBack'
          ? '${call.method} ${call.arguments}'
          : call.method);
      return null;
    });

    signIn('taker');
    Get.put<HomeController>(FakeHomeController());
    Get.put<UserSwticherController>(_Switcher());
    await showPage(t, 'dashboard', const Dashboard(), tearDownPage: false);

    await t.tap(find.text('Switch'));
    await settle(t);
    expect(find.text('Give or receive?'), findsOneWidget);

    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.text('Give or receive?'), findsNothing);
    expect(find.text('Close eBlood?'), findsNothing);

    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.text('Close eBlood?'), findsOneWidget);
    await t.tap(find.text('Stay'));
    await settle(t);
    expect(system, isNot(contains('SystemNavigator.pop')));

    await t.binding.handlePopRoute();
    await settle(t);
    await t.tap(find.text('Close app'));
    await settle(t);
    expect(system, contains('SystemNavigator.pop'));
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
