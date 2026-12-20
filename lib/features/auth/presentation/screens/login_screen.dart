import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/login_controller.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/auth/presentation/screens/forgot_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/signup_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _login(LoginController controller) async {
    if (controller.email.text.trim().isEmpty) {
      return AppSnack.error('Enter your email.');
    }
    if (!controller.email.text.contains('@')) {
      return AppSnack.error('This email address is not complete.');
    }
    if (controller.password.text.isEmpty) {
      return AppSnack.error('Enter your password.');
    }
    controller.userModel = await controller.loginToFirebase(
        controller.email.text.trim(), controller.password.text.trim());
    if (controller.userModel == null) return;

    Get.put(UserController(), permanent: true);
    UserController.to.userModel = controller.userModel;
    UserController.to.isUserData = true;
    controller.update();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('user_email', controller.userModel!.email);
    prefs.setString('user_uid', controller.userModel!.id);

    AppSnack.success('You are logged in.', title: 'Welcome back');
    controller.email.clear();
    controller.password.clear();
    Get.offAll(() => Dashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<LoginController>(
        init: LoginController(),
        builder: (controller) => SingleChildScrollView(
          child: Column(children: [
            const _BloodHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: AutofillGroup(
                child: Column(children: [
                  Reveal(
                    index: 1,
                    child: AppField(
                      controller: controller.email,
                      label: 'Email',
                      hint: 'name@email.com',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Reveal(
                    index: 2,
                    child: AppField(
                      controller: controller.password,
                      label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: !controller.isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      suffix: ObscureToggle(
                        obscured: !controller.isPasswordVisible,
                        onTap: () {
                          controller.isPasswordVisible =
                              !controller.isPasswordVisible;
                          controller.update();
                        },
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OTPForgetScreen()),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Reveal(
                    index: 3,
                    child: AppButton('Log in',
                        onPressed: () => _login(controller)),
                  ),
                  const SizedBox(height: 12),
                  Reveal(
                    index: 4,
                    child: AppButton(
                      'Create an account',
                      style: AppButtonStyle.soft,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Blood hanging from the top of the screen with a moving lower edge.
class _BloodHeader extends StatelessWidget {
  const _BloodHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: Transform.flip(
          flipY: true,
          child: const LiquidFill(level: .93, amplitude: 10),
        ),
      ),
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 36, 24, 64),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back',
                      style: AppText.display.copyWith(color: AppColors.white)),
                  const SizedBox(height: 8),
                  Text('Log in to see who needs blood near you.',
                      style: AppText.body.copyWith(color: AppColors.white)),
                ],
              ),
            ),
            const SizedBox(width: 20),
            const ExcludeSemantics(
                child: BloodDropBadge('e', size: 96, inverted: true)),
          ]),
        ),
      ),
    ]);
  }
}
