import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/forgot_password_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two steps: find the account, then set a new password. The drop behind the
/// key fills from half to full between them.
class OTPForgetScreen extends StatelessWidget {
  const OTPForgetScreen({super.key});

  Future<void> _findAccount(ForgotPasswordController controller) async {
    if (controller.email.text.trim().isEmpty) {
      return AppSnack.error('Enter your email.');
    }
    final bool? unused =
        await controller.checkEmail(controller.email.text.trim());
    if (unused == null) return;
    if (unused) return AppSnack.error('No account uses this email.');
    controller.isCheck = true;
    controller.update();
  }

  Future<void> _savePassword(ForgotPasswordController controller) async {
    if (controller.pass.text.isEmpty) {
      return AppSnack.error('Enter a new password.');
    }
    if (controller.cpass.text.isEmpty) {
      return AppSnack.error('Enter the new password again.');
    }
    if (controller.pass.text.trim() != controller.cpass.text.trim()) {
      return AppSnack.error('The two passwords are not the same.');
    }
    final UserModel? result = await controller.forgotPassword({
      'email': controller.email.text.trim(),
      'password': controller.pass.text.trim(),
    });
    if (result == null) return;
    AppSnack.success('Your password has been changed.');
    Get.offAll(() => Dashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Reset password'),
      body: GetBuilder<ForgotPasswordController>(
        init: ForgotPasswordController(),
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(children: [
            Center(child: _KeyDrop(level: controller.isCheck ? 1 : .5)),
            const SizedBox(height: 28),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: controller.isCheck
                  ? _NewPassword(controller,
                      onSave: () => _savePassword(controller))
                  : _Email(controller, onNext: () => _findAccount(controller)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _KeyDrop extends StatelessWidget {
  final double level;
  const _KeyDrop({required this.level});

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: const BloodDropClipper(),
        child: Container(
          width: 124,
          height: 158,
          color: AppColors.blushStrong,
          child: LiquidFill(
            level: level,
            child: Align(
              alignment: const Alignment(0, .5),
              child: Icon(
                  level >= 1 ? Icons.lock_open_rounded : Icons.key_rounded,
                  size: 46,
                  color: AppColors.white),
            ),
          ),
        ),
      );
}

class _Email extends StatelessWidget {
  final ForgotPasswordController controller;
  final VoidCallback onNext;
  const _Email(this.controller, {required this.onNext});

  @override
  Widget build(BuildContext context) => Column(
        key: const ValueKey('email'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Which account is yours?', style: AppText.title),
          const SizedBox(height: 6),
          Text('Enter the email you signed up with.',
              style: AppText.body.copyWith(color: AppColors.inkSoft)),
          const SizedBox(height: 22),
          AppField(
            controller: controller.email,
            label: 'Email',
            hint: 'name@email.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 24),
          AppButton('Find my account', onPressed: onNext),
        ],
      );
}

class _NewPassword extends StatelessWidget {
  final ForgotPasswordController controller;
  final VoidCallback onSave;
  const _NewPassword(this.controller, {required this.onSave});

  @override
  Widget build(BuildContext context) => Column(
        key: const ValueKey('password'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Set a new password', style: AppText.title),
          const SizedBox(height: 22),
          AppField(
            controller: controller.pass,
            label: 'New password',
            icon: Icons.lock_outline_rounded,
            obscure: controller.obscureText,
            autofillHints: const [AutofillHints.newPassword],
            suffix: ObscureToggle(
              obscured: controller.obscureText,
              onTap: () {
                controller.obscureText = !controller.obscureText;
                controller.update();
              },
            ),
          ),
          const SizedBox(height: 16),
          AppField(
            controller: controller.cpass,
            label: 'New password again',
            icon: Icons.lock_outline_rounded,
            obscure: controller.obscureText1,
            textInputAction: TextInputAction.done,
            suffix: ObscureToggle(
              obscured: controller.obscureText1,
              onTap: () {
                controller.obscureText1 = !controller.obscureText1;
                controller.update();
              },
            ),
          ),
          const SizedBox(height: 24),
          AppButton('Save password', onPressed: onSave),
        ],
      );
}
