import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/auth/presentation/screens/questions_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/user_swticher_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two bags joined by a tube. The blood sits in the role that is chosen.
class UserSwitcherScreen extends StatelessWidget {
  const UserSwitcherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String current = UserController.to.userModel!.type;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GetBuilder<UserSwticherController>(
          init: UserSwticherController(),
          builder: (controller) {
            if (controller.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            // Takers who were never a donor may have an illness that makes
            // their blood unsafe, so they answer the health questions first
            final bool needsCheck =
                current == 'taker' && !controller.checkExistDonor;
            final String selected = controller.selectedOption.isEmpty
                ? current
                : controller.selectedOption;
            void choose(String role) {
              controller.selectedOption = role;
              controller.update();
            }

            Future<void> change(String role) async {
              if (needsCheck) {
                final bool? safe = await openPage<bool>(
                    context, const QuestionsScreen.beforeSwitching());
                if (safe != true) return;
              }
              await controller.switchTo(role);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    children: [
                      Text('Give or receive?',
                          style: AppText.display.copyWith(fontSize: 28)),
                      const SizedBox(height: 8),
                      Text(
                          'You are using the app as a $current. You can change that at any time.',
                          style:
                              AppText.body.copyWith(color: AppColors.inkSoft)),
                      const SizedBox(height: 34),
                      Row(children: [
                        Expanded(
                          child: _RoleDrop(
                              title: 'Donor',
                              caption: 'Give blood',
                              selected: selected == 'donor',
                              onTap: () => choose('donor')),
                        ),
                        Container(
                            width: 26, height: 8, color: AppColors.blushStrong),
                        Expanded(
                          child: _RoleDrop(
                              title: 'Taker',
                              caption: 'Request blood',
                              selected: selected == 'taker',
                              onTap: () => choose('taker')),
                        ),
                      ]),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(children: [
                    if (selected != current) ...[
                      Text(
                          needsCheck
                              ? 'First answer 6 short health questions. Then the app restarts.'
                              : 'The app restarts when you switch.',
                          textAlign: TextAlign.center,
                          style: AppText.caption),
                      const SizedBox(height: 10),
                    ],
                    AppButton(
                      selected == current
                          ? 'You are a $current'
                          : 'Switch to $selected',
                      onPressed: selected == current
                          ? null
                          : () => change(selected),
                    ),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RoleDrop extends StatelessWidget {
  final String title;
  final String caption;
  final bool selected;
  final VoidCallback onTap;
  const _RoleDrop(
      {required this.title,
      required this.caption,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Pressable(
        semanticLabel: '$title, $caption',
        onTap: onTap,
        child: Column(children: [
          AspectRatio(
            aspectRatio: .8,
            child: ClipPath(
              clipper: const BloodDropClipper(),
              child: ColoredBox(
                color: AppColors.blushStrong,
                child: Stack(fit: StackFit.expand, children: [
                  LiquidFill(level: selected ? .9 : .08, amplitude: 4),
                  Align(
                    alignment: const Alignment(0, .34),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        title == 'Donor'
                            ? Icons.volunteer_activism_rounded
                            : Icons.bloodtype_outlined,
                        key: ValueKey(selected),
                        size: 42,
                        color: selected ? AppColors.white : AppColors.red,
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(title, style: AppText.heading),
          Text(caption, style: AppText.caption, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}
