import 'dart:math' as math;

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/screens/signup_screen.dart';
import 'package:blood_donor/features/splashscreens/presentation/controllers/splash_animator_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Three pages around one drop. It fills a little more with every page, and
/// is full when the user is ready to sign up.
class StartWithSplashScreen extends StatelessWidget {
  const StartWithSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GetBuilder<SplashAnimatorController>(
          init: SplashAnimatorController(),
          builder: (controller) {
            final int last = controller.splashData.length - 1;
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(children: [
                  if (controller.currentPage > 0)
                    DropIcon(Icons.arrow_back_rounded,
                        size: 44,
                        tooltip: 'Previous',
                        onTap: controller.onPreviewPressed)
                  else
                    const SizedBox(height: 44),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ),
                    child: const Text('Skip'),
                  ),
                ]),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: FittedBox(
                    child: _OnboardingDrop(
                      page: controller.currentPage,
                      level: (controller.currentPage + 1) / (last + 1),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 168,
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: controller.splashData.length,
                  onPageChanged: (value) {
                    controller.currentPage = value;
                    controller.update();
                  },
                  itemBuilder: (context, index) {
                    final Map<String, String> data =
                        controller.splashData[index];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['title']!, style: AppText.display),
                          const SizedBox(height: 12),
                          Text('${data['subtitle1']} ${data['subtitle2']}',
                              style: AppText.body.copyWith(
                                  fontSize: 16, color: AppColors.inkSoft)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: AppButton(
                  controller.currentPage == last ? 'Create account' : 'Next',
                  onPressed: controller.onNextPressed,
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _OnboardingDrop extends StatelessWidget {
  final int page;
  final double level;
  const _OnboardingDrop({required this.page, required this.level});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      height: 380,
      child: Stack(alignment: Alignment.center, children: [
        ClipPath(
          clipper: const BloodDropClipper(),
          child: Container(
            width: 248,
            height: 320,
            color: AppColors.blushStrong,
            child: LiquidFill(level: level, amplitude: 8),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
                scale: Tween<double>(begin: .86, end: 1).animate(animation),
                child: child),
          ),
          child: KeyedSubtree(
            key: ValueKey(page),
            child: switch (page) {
              0 => const _NearbyDonors(),
              1 => const _DonorOnTheWay(),
              _ => const _AlwaysReady(),
            },
          ),
        ),
      ]),
    );
  }
}

/// White so it stays readable over both the blood and the empty drop.
class _SceneIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  const _SceneIcon(this.icon, {required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: dropRadius(size / 2),
          border: Border.all(color: AppColors.red, width: 2.5),
        ),
        child: Icon(icon, size: size * .46, color: AppColors.red),
      );
}

/// Donors of every group around the patient.
class _NearbyDonors extends StatelessWidget {
  const _NearbyDonors();

  @override
  Widget build(BuildContext context) {
    Widget donor(String group, double angle, double radius, int index) {
      return Transform.translate(
        offset: Offset(math.cos(angle) * radius, 40 + math.sin(angle) * radius),
        child: Reveal(
          index: index * 2,
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: dropRadius(28),
              border: Border.all(color: AppColors.blushStrong, width: 2),
            ),
            child: Text(group,
                style: AppText.heading.copyWith(color: AppColors.red)),
          ),
        ),
      );
    }

    return Stack(alignment: Alignment.center, children: [
      Transform.translate(
        offset: const Offset(0, 40),
        child: const RippleRings(
          spread: 70,
          child: _SceneIcon(Icons.person_rounded, size: 76),
        ),
      ),
      donor('A+', -2.7, 128, 1),
      donor('O-', -.45, 128, 2),
      donor('B+', .62, 134, 3),
      donor('AB+', 2.5, 130, 4),
    ]);
  }
}

/// A route being drawn from the donor to the hospital.
class _DonorOnTheWay extends StatelessWidget {
  const _DonorOnTheWay();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      height: 380,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeInOutCubic,
        builder: (_, value, child) =>
            CustomPaint(painter: _RoutePainter(value), child: child),
        child: const Stack(children: [
          Positioned(
              left: 30,
              top: 268,
              child: _SceneIcon(Icons.directions_bike_rounded, size: 64)),
          Positioned(
              right: 26,
              top: 66,
              child: _SceneIcon(Icons.local_hospital_rounded, size: 72)),
        ]),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final double progress;
  const _RoutePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final Path route = Path()
      ..moveTo(94, 292)
      ..cubicTo(210, 300, 120, 190, 210, 190)
      ..cubicTo(290, 190, 230, 106, 262, 106);
    final metric = route.computeMetrics().first;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        metric.extractPath(0, metric.length * progress),
        paint
          ..strokeWidth = 12
          ..color = AppColors.white);
    canvas.drawPath(
        metric.extractPath(0, metric.length * progress),
        paint
          ..strokeWidth = 5
          ..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// The full drop with a steady heartbeat.
class _AlwaysReady extends StatelessWidget {
  const _AlwaysReady();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, 58),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('24/7',
            style:
                AppText.display.copyWith(fontSize: 60, color: AppColors.white)),
        const SizedBox(height: 10),
        const SizedBox(
          width: 190,
          child: PulseLine(
              color: AppColors.white, height: 60, strokeWidth: 3.5, beats: 1),
        ),
      ]),
    );
  }
}
