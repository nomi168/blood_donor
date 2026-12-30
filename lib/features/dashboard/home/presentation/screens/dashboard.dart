import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/account_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/user_swticher.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/screens/chat_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/feed_tab_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => DashboardState();
}

class DashboardState extends State<Dashboard> {
  static const int _home = 2;
  static const int _switcher = 4;

  final PageController _pageController = PageController(initialPage: _home);
  int _selectedIndex = _home;

  final List<Widget> _pages = [
    const FeedScreen(id: '12456'),
    const ChatScreen(),
    const HomeScreen(),
    const AccountScreen(),
    const UserSwitcherScreen()
  ];

  @override
  void initState() {
    super.initState();
    getLocationPermission();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> getLocationPermission() async {
    final LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
  }

  /// Back goes to Home first, and from Home it asks before closing the app.
  Future<void> _goBack() async {
    if (_selectedIndex != _home) return _select(_home);
    final bool close = await confirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: 'Close eBlood?',
      message: 'You will still get a notification when someone needs you.',
      confirmLabel: 'Close app',
      cancelLabel: 'Stay',
    );
    if (close) await SystemNavigator.pop();
  }

  void _select(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    _pageController.jumpToPage(index);
  }

  void navigateToChatTab() => _select(1);

  void navigateToFeedTab() => _select(0);

  @override
  Widget build(BuildContext context) {
    // Android 16 no longer asks WillPopScope, so back is always handled here
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _goBack();
      },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: _pages,
        ),
        bottomNavigationBar: DropNavBar(
          selected: _selectedIndex,
          onSelected: _select,
          items: const [
            DropNavItem(0, 'Feed', Icons.water_drop_outlined),
            DropNavItem(_home, 'Home', Icons.home_outlined),
            DropNavItem(_switcher, 'Switch', Icons.swap_horiz_rounded),
            DropNavItem(1, 'Chat', Icons.chat_bubble_outline_rounded),
            DropNavItem(3, 'Account', Icons.person_outline_rounded),
          ],
        ),
      ),
    );
  }
}

class DropNavItem {
  final int page;
  final String label;
  final IconData icon;
  const DropNavItem(this.page, this.label, this.icon);
}

/// Bottom navigation with one drop that runs to whichever tab is selected.
class DropNavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;
  final List<DropNavItem> items;
  const DropNavBar(
      {super.key,
      required this.selected,
      required this.onSelected,
      required this.items});

  static const double _drop = 48;

  @override
  Widget build(BuildContext context) {
    final int index = items.indexWhere((item) => item.page == selected);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line, width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: LayoutBuilder(builder: (context, box) {
            final double slot = box.maxWidth / items.length;
            return Stack(children: [
              if (index >= 0)
                AnimatedPositioned(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubic,
                  left: slot * index + (slot - _drop) / 2,
                  top: 6,
                  child: Container(
                    width: _drop,
                    height: _drop,
                    decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: dropRadius(_drop / 2)),
                  ),
                ),
              Row(children: [
                for (final DropNavItem item in items)
                  Expanded(
                    child: Semantics(
                      selected: item.page == selected,
                      child: Pressable(
                        semanticLabel: item.label,
                        onTap: () => onSelected(item.page),
                        child: ExcludeSemantics(
                          child: Column(children: [
                            SizedBox(
                              height: _drop + 8,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: TweenAnimationBuilder<Color?>(
                                  duration: const Duration(milliseconds: 320),
                                  tween: ColorTween(
                                      end: item.page == selected
                                          ? AppColors.white
                                          : AppColors.inkSoft),
                                  builder: (_, color, __) =>
                                      Icon(item.icon, size: 24, color: color),
                                ),
                              ),
                            ),
                            Text(
                              item.label,
                              maxLines: 1,
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.2),
                              style: AppText.label.copyWith(
                                fontSize: 12,
                                height: 1.3,
                                color: item.page == selected
                                    ? AppColors.red
                                    : AppColors.inkSoft,
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ]);
          }),
        ),
      ),
    );
  }
}
