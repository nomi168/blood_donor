import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/splashscreens/presentation/controllers/main_splahscreen_controller.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class MainSplash extends StatelessWidget {
  const MainSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return Scaffold(
        body: SafeArea(
          child: GetBuilder<MainSplahscreenController>(
            init: MainSplahscreenController(),
            builder: (controller) {
              return Column(children: [
                const Expanded(
                  child: Center(
                    child: FittedBox(
                        fit: BoxFit.scaleDown, child: FillingLogo(height: 300)),
                  ),
                ),
                const SizedBox(
                    width: 220, child: PulseLine(height: 44, beats: 2)),
                const SizedBox(height: 26),
                Text(
                    controller.appVersion.isEmpty
                        ? ''
                        : 'Version ${controller.appVersion}',
                    style: AppText.caption),
                const SizedBox(height: 24),
              ]);
            },
          ),
        ),
      );
    });
  }
}
