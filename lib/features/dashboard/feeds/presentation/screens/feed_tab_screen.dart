import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/feed_tab_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/blood_request_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/chat_request_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/feed_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeedScreen extends StatefulWidget {
  final String id;
  const FeedScreen({super.key, required this.id});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      UserController.to.updateAppStatus(false);
    } else if (state == AppLifecycleState.resumed) {
      UserController.to.updateAppStatus(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTaker = UserController.to.userModel!.type == 'taker';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GetBuilder<FeedTabController>(
          init: FeedTabController(),
          builder: (controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Text(isTaker ? 'Your requests' : 'Who needs blood',
                    style: AppText.display.copyWith(fontSize: 28)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SegmentedDrops(
                  options: [isTaker ? 'Blood' : 'Nearby', 'Chat requests'],
                  selected: controller.index - 1,
                  onSelected: (index) {
                    controller.index = index + 1;
                    controller.update();
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: controller.index == 2
                    ? const ChatRequestScreen()
                    : isTaker
                        ? const BloodRequestScreen()
                        : const FeedsScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
