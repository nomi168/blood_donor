import 'package:blood_donor/features/auth/presentation/controllers/card_scanning_controller.dart';
import 'package:blood_donor/features/auth/presentation/controllers/questions_controller.dart';
import 'package:blood_donor/features/auth/presentation/controllers/signup_controller.dart';
import 'package:blood_donor/features/auth/presentation/screens/card_scanning_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/forgot_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/login_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/questions_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/signup_screen.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/splash_screen.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/start_with_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'harness.dart';

class _Questions extends QuestionsController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

const Size small = Size(320, 600);

void main() {
  setUpAll(prepareApp);
  tearDown(Get.reset);

  for (final (String suffix, Size size) in [
    ('', const Size(390, 844)),
    ('_small', small),
  ]) {
    group('auth$suffix', () {
      testWidgets('splash', (t) async {
        await showPage(t, 'splash$suffix', const SplashScreen(), size: size);
      });
      testWidgets('onboarding', (t) async {
        await showPage(t, 'onboard1$suffix', const StartWithSplashScreen(),
            size: size, tearDownPage: false);
        await t.tap(find.text('Next'));
        await settle(t);
        await saveShot(t, 'onboard2$suffix');
        await t.tap(find.text('Next'));
        await settle(t);
        await saveShot(t, 'onboard3$suffix');
        expect(find.text('Create account'), findsOneWidget);
      });
      testWidgets('login', (t) async {
        await showPage(t, 'login$suffix', const LoginScreen(), size: size);
      });
      testWidgets('signup', (t) async {
        final c = Get.put(SignupController());
        c.fname.text = 'Ayesha';
        c.lname.text = 'Khan';
        c.selectedIndex = 'Female';
        c.selectedIndex1 = 'O+';
        await showPage(t, 'signup$suffix', const SignUpScreen(),
            size: size, tearDownPage: false);
        await t.drag(
            find.byType(SingleChildScrollView).last, const Offset(0, -700));
        await settle(t);
        await saveShot(t, 'signup_b$suffix');
        expect(t.takeException(), isNull);
      });
      testWidgets('forgot', (t) async {
        await showPage(t, 'forgot$suffix', const OTPForgetScreen(), size: size);
      });
      testWidgets('questions', (t) async {
        Get.put<QuestionsController>(_Questions());
        await showPage(
            t, 'questions$suffix', const QuestionsScreen(payload: {}),
            size: size, tearDownPage: false);
        for (int i = 0; i < 6; i++) {
          await t.tap(find.text('No').last);
          await settle(t);
          if (i == 1) await saveShot(t, 'questions_mid$suffix');
        }
        await saveShot(t, 'questions_review$suffix');
        expect(find.text('Create account'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
      testWidgets('cnic', (t) async {
        await showPage(t, 'cnic$suffix', const CardScanningScreen(),
            size: size);
        final c = Get.put(CardScanningController());
        c.nameTEController.text = 'Ayesha Khan';
        c.cnicTEController.text = '00000-0000000-0';
        c.dobTEController.text = '01/01/1998';
        c.doiTEController.text = '01/01/2020';
        c.doeTEController.text = '01/01/2030';
        await showPage(t, 'cnic_done$suffix', const CardScanningScreen(),
            size: size);
      });
    });
  }
}
