import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/screens/login_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/signup_screen.dart';
import 'package:flutter/material.dart';

class LogoutScreen extends StatefulWidget {
  const LogoutScreen({super.key});

  @override
  State<LogoutScreen> createState() => _LogoutScreenState();
}

class _LogoutScreenState extends State<LogoutScreen> {
  double _level = .95;

  @override
  void initState() {
    super.initState();
    // The drop runs low once the page is open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _level = .3);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(children: [
                    ClipPath(
                      clipper: const BloodDropClipper(),
                      child: SizedBox(
                        width: 150,
                        height: 190,
                        child: ColoredBox(
                          color: AppColors.blushStrong,
                          child: LiquidFill(level: _level, amplitude: 6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text('You are logged out',
                        textAlign: TextAlign.center,
                        style: AppText.display.copyWith(fontSize: 30)),
                    const SizedBox(height: 10),
                    Text(
                        'Come back soon. Someone near you may need your blood group.',
                        textAlign: TextAlign.center,
                        style:
                            AppText.body.copyWith(color: AppColors.inkSoft)),
                  ]),
                ),
              ),
            ),
            AppButton('Sign in',
                onPressed: () => openPage(context, const LoginScreen())),
            const SizedBox(height: 10),
            AppButton('Create a new account',
                style: AppButtonStyle.outline,
                onPressed: () => openPage(context, const SignUpScreen())),
          ]),
        ),
      ),
    );
  }
}
