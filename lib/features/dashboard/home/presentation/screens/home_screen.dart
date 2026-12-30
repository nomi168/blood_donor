import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/assistant/presentation/assistant_screen.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/home_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_bank_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/taker_blood_bank_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/donor_location_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/donate_blood/donate_bood_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/emergency_help/emergency_donor_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/emergency_help/emergency_taker_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/taker_analysis_screen.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/constroller/notification_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/screens/notification_screen.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/screens/post_request_screen.dart';
import 'package:blood_donor/features/dashboard/widgets/cnic_gate.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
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
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      UserController.to.updateAppStatus(false);
    } else if (state == AppLifecycleState.resumed) {
      UserController.to.updateAppStatus(true);
      await NotificationsProvider.to.loadNotifications();
    }
  }

  /// Runs [action] only for users with a verified CNIC.
  Future<void> _verified(HomeController home, VoidCallback action) async {
    final bool? verified = await home.checkUserCnicVerification();
    if (!mounted) return;
    if (verified == null) {
      return AppSnack.error(
          'Your CNIC could not be checked. Check your internet and try again.');
    }
    verified ? action() : showCnicRequired(context);
  }

  void _requestBlood(HomeController home, UserModel user) {
    _verified(home, () async {
      final bool? free =
          await home.checkTakerBloodRequest({'email': user.email});
      if (!mounted || free == null) return;
      if (!free) {
        return AppSnack.info(
            'You already have an open blood request. Finish it before posting another one.');
      }
      openPage(context, PostRequestScreen(blood: home.selectedBloodGroup));
    });
  }

  void _accept(HomeController home, UserModel user, FeedTakerModel taker) {
    if (user.bloodgroup != taker.blood) {
      return AppSnack.info(
          'This patient needs ${taker.blood}. Your blood group is ${user.bloodgroup}.');
    }
    if (home.isAvailability == true) {
      return AppSnack.info(
          'You donated recently. Wait 90 days after a donation before giving blood again.');
    }
    openPage(context, DonateBoodScreen(payload: taker));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UserController>(
      builder: (users) => GetBuilder<HomeController>(
        init: HomeController(),
        builder: (home) {
          final UserModel? user = users.userModel;
          return Scaffold(
            floatingActionButton: const AskButton(),
            body: SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: AppColors.red,
                onRefresh: home.refreshData,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 92),
                  children: [
                    _Header(user: user),
                    const SizedBox(height: 20),
                    if (user != null)
                      ...(user.type == 'donor'
                          ? _donor(home, user)
                          : _taker(home, user)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _taker(HomeController home, UserModel user) {
    final DonateAcceptModel? accepted = home.seeList;
    return [
      if (accepted != null) ...[
        Reveal(
          child: RequestTicket(
            name: accepted.donorName,
            image: accepted.donorImage,
            caption: 'accepted your request',
            group: accepted.blood,
            tabCaption: 'donor found',
            hospital: accepted.hospitalName,
            location: accepted.location,
            when: formatWhen(accepted.date, accepted.time),
            actions: [
              AppButton(
                'Follow this donation',
                compact: true,
                onPressed: () => openPage(
                  context,
                  TakerAnalysisScreen(donateModel: accepted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
      Reveal(
        index: 1,
        child: _RequestPanel(
          selected: home.selectedBloodGroup,
          onSelected: (group) {
            home.selectedBloodGroup = group;
            home.update();
          },
          onRequest: () => _requestBlood(home, user),
        ),
      ),
      const SizedBox(height: 18),
      Reveal(
        index: 2,
        child: _Shortcuts(
          onBloodBank: () => openPage(context, const TakerBloodBankScreen()),
          onEmergency: () => _verified(
              home, () => openPage(context, const EmergencyTakerScreen())),
        ),
      ),
      _Banners(home),
    ];
  }

  List<Widget> _donor(HomeController home, UserModel user) {
    final DonateAcceptModel? journey = home.donorData;
    return [
      Reveal(
        child: _DonorPanel(
          group: user.bloodgroup,
          resting: home.isAvailability == true,
          onFeed: () => context
              .findAncestorStateOfType<DashboardState>()
              ?.navigateToFeedTab(),
        ),
      ),
      const SizedBox(height: 18),
      if (journey == null && home.isBloodJourney)
        const SkeletonList(count: 1, padding: EdgeInsets.only(bottom: 18))
      else if (journey != null) ...[
        const SectionTitle('Your blood journey'),
        const SizedBox(height: 12),
        Reveal(
          index: 1,
          child: RequestTicket(
            name: journey.fullname,
            image: journey.image,
            caption: 'is waiting for you',
            group: journey.blood,
            hospital: journey.hospitalName,
            location: journey.location,
            when: formatWhen(journey.date, journey.time),
            situation: journey.situation,
            actions: [
              AppButton(
                'Start journey',
                icon: Icons.navigation_outlined,
                compact: true,
                onPressed: () => _verified(
                  home,
                  () => openPage(
                    context,
                    DonorLocationScreen(donateModel: journey),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
      ],
      Reveal(
        index: 2,
        child: _Shortcuts(
          onBloodBank: () =>
              _verified(home, () => openPage(context, const BloodBankScreen())),
          onEmergency: () => _verified(
              home, () => openPage(context, const EmergencyDonorScreen())),
        ),
      ),
      _Banners(home),
      const SizedBox(height: 26),
      const SectionTitle('Needed within 50 km'),
      const SizedBox(height: 12),
      if (home.isLoading && home.takerList.isEmpty)
        const SkeletonList(count: 2, itemHeight: 190, padding: EdgeInsets.zero)
      else if (home.takerList.isEmpty)
        const EmptyView(
          title: 'Nobody is waiting nearby',
          message:
              'New requests show up here as soon as someone close to you needs blood.',
        )
      else
        for (final (int index, FeedTakerModel taker) in home.takerList.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Reveal(
              index: index,
              child: RequestTicket(
                name: taker.name ?? '',
                image: taker.image,
                group: taker.blood ?? '',
                hospital: taker.hospitalName ?? '',
                location: taker.location ?? '',
                when: formatWhen(taker.date, taker.time),
                situation: taker.situation,
                actions: [
                  AppButton(
                    taker.blood == user.bloodgroup
                        ? 'Accept request'
                        : 'Needs ${taker.blood} donor',
                    compact: true,
                    style: taker.blood == user.bloodgroup
                        ? AppButtonStyle.filled
                        : AppButtonStyle.soft,
                    onPressed: () => _accept(home, user, taker),
                  ),
                ],
              ),
            ),
          ),
    ];
  }
}

class _Header extends StatelessWidget {
  final UserModel? user;
  const _Header({required this.user});

  @override
  Widget build(BuildContext context) {
    final String name = '${user?.firstname ?? ''} ${user?.lastname ?? ''}';
    return Row(children: [
      DropAvatar(url: user?.image, name: name, size: 50),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hello', style: AppText.caption),
            Text(name.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.title),
          ],
        ),
      ),
      const SizedBox(width: 12),
      GetBuilder<NotificationsProvider>(builder: (provider) {
        final int unread =
            provider.notifications.where((item) => item.read == false).length;
        return Stack(clipBehavior: Clip.none, children: [
          DropIcon(Icons.notifications_none_rounded,
              size: 48,
              tooltip: unread == 0
                  ? 'Notifications'
                  : 'Notifications, $unread unread',
              onTap: () => openPage(context, const NotificationScreen())),
          if (unread > 0)
            Positioned(
              right: -4,
              top: -5,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.white, width: 2)),
                  child: Text(unread > 99 ? '99+' : '$unread',
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: AppText.label
                          .copyWith(fontSize: 11, color: AppColors.white)),
                ),
              ),
            ),
        ]);
      }),
    ]);
  }
}

/// The main thing a taker comes for, so it starts right on the home page.
class _RequestPanel extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;
  final VoidCallback onRequest;
  const _RequestPanel(
      {required this.selected,
      required this.onSelected,
      required this.onRequest});

  @override
  Widget build(BuildContext context) {
    Widget tile(String group) {
      final bool active = group == selected;
      return Expanded(
        child: Semantics(
          selected: active,
          child: Pressable(
            onTap: () => onSelected(group),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.white
                    : AppColors.ink.withValues(alpha: .26),
                borderRadius: dropRadius(18),
              ),
              child: Text(group,
                  style: AppText.heading.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: active ? AppColors.red : AppColors.white)),
            ),
          ),
        ),
      );
    }

    Widget row(List<String> groups) => Row(children: [
          for (final String group in groups) ...[
            if (group != groups.first) const SizedBox(width: 8),
            tile(group),
          ],
        ]);

    return BloodSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Which blood group\ndo you need?',
              style: AppText.display
                  .copyWith(fontSize: 27, color: AppColors.white)),
          const SizedBox(height: 18),
          row(bloodGroups.sublist(0, 4)),
          const SizedBox(height: 8),
          row(bloodGroups.sublist(4)),
          const SizedBox(height: 18),
          AppButton(
              selected.isEmpty ? 'Request blood' : 'Request $selected blood',
              style: AppButtonStyle.onRed,
              onPressed: onRequest),
        ],
      ),
    );
  }
}

/// The donor's own blood bag: full when they can give, low while they rest.
class _DonorPanel extends StatelessWidget {
  final String group;
  final bool resting;
  final VoidCallback onFeed;
  const _DonorPanel(
      {required this.group, required this.resting, required this.onFeed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration:
          BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(30)),
      child: Row(children: [
        _BloodBag(group: group, level: resting ? .3 : .86),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resting ? 'Time to rest' : 'You can give blood today',
                  style: AppText.title.copyWith(fontSize: 23)),
              const SizedBox(height: 7),
              Text(
                  resting
                      ? 'Thank you for your last donation. You can give again 90 days after it.'
                      : 'People near you may be waiting for exactly your group.',
                  style: AppText.caption.copyWith(fontSize: 14)),
              const SizedBox(height: 16),
              AppButton('See who needs blood',
                  compact: true, onPressed: onFeed),
            ],
          ),
        ),
      ]),
    );
  }
}

class _BloodBag extends StatelessWidget {
  final String group;
  final double level;
  const _BloodBag({required this.group, required this.level});

  @override
  Widget build(BuildContext context) {
    Widget label(Color color) => Center(
          child: Text(group,
              textScaler: TextScaler.noScaling,
              style: AppText.display.copyWith(fontSize: 34, color: color)),
        );
    return Semantics(
      label: 'Your blood group is $group',
      excludeSemantics: true,
      child: SizedBox(
        width: 104,
        height: 164,
        child: Column(children: [
          Container(
            width: 34,
            height: 14,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.red, width: 3),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(9)),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.red, width: 3),
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18), bottom: Radius.circular(34)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15), bottom: Radius.circular(31)),
                child: Stack(fit: StackFit.expand, children: [
                  LiquidFill(level: level),
                  Center(
                    child: Container(
                      width: 78,
                      height: 52,
                      decoration: BoxDecoration(
                          color: AppColors.white, borderRadius: dropRadius(12)),
                      child: label(AppColors.red),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          Container(width: 5, height: 16, color: AppColors.red),
        ]),
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  final VoidCallback onBloodBank;
  final VoidCallback onEmergency;
  const _Shortcuts({required this.onBloodBank, required this.onEmergency});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: AppCard(
            tip: Alignment.bottomRight,
            onTap: onBloodBank,
            padding: const EdgeInsets.all(16),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 34,
                  child: Icon(Icons.local_hospital_outlined,
                      color: AppColors.red, size: 30),
                ),
                SizedBox(height: 12),
                Text('Blood banks', style: AppText.heading),
                Text('Near you', style: AppText.caption),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppCard(
            tip: Alignment.bottomLeft,
            onTap: onEmergency,
            padding: const EdgeInsets.all(16),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PulseLine(height: 34, beats: 1, strokeWidth: 2.4),
                SizedBox(height: 12),
                Text('Emergency', style: AppText.heading),
                Text('Get help now', style: AppText.caption),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _Banners extends StatelessWidget {
  final HomeController home;
  const _Banners(this.home);

  @override
  Widget build(BuildContext context) {
    if (home.bannerList.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(children: [
        CarouselSlider(
          items: [
            for (final banner in home.bannerList)
              ClipRRect(
                borderRadius: dropRadius(22),
                child: CachedNetworkImage(
                  imageUrl: banner.path,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      const ColoredBox(color: AppColors.blush),
                  errorWidget: (_, __, ___) =>
                      const ColoredBox(color: AppColors.blush),
                ),
              ),
          ],
          options: CarouselOptions(
            autoPlay: home.bannerList.length > 1,
            autoPlayInterval: const Duration(seconds: 5),
            viewportFraction: 1,
            aspectRatio: 2,
            onPageChanged: (index, _) {
              home.currentIndex = index;
              home.update();
            },
          ),
        ),
        if (home.bannerList.length > 1) ...[
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 0; i < home.bannerList.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == home.currentIndex ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                    color: i == home.currentIndex
                        ? AppColors.red
                        : AppColors.blushStrong,
                    borderRadius: BorderRadius.circular(4)),
              ),
          ]),
        ],
      ]),
    );
  }
}
