import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/data/models/history_model.dart';
import 'package:blood_donor/features/dashboard/account/data/models/voucher_model.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/account_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/history_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/user_swticher_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/voucher_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/account_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/edit_profile_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/history_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/manage_address_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/refferral_screen.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/user_swticher.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/voucher_screen.dart';
import 'package:blood_donor/features/dashboard/chat/data/models/chat_accept_model.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/controllers/chat_controller.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/controllers/message_controller.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/screens/chat_screen.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/screens/message_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/chat_request_model.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/feed_taker_model.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/blood_request_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/chat_request_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/feed_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/feed_tab_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/map_donate_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/feed_tab_screen.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/map_on_screen.dart';
import 'package:blood_donor/features/dashboard/menus/data/models/admin_terms_condition_model.dart';
import 'package:blood_donor/features/dashboard/menus/data/models/faqs_model.dart';
import 'package:blood_donor/features/dashboard/menus/data/models/terms_condition_model.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/invite_controller.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/controllers/term_condition_controller.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/Invite_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/faqs_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/help_center_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/logout_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/menu_setting_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/setting_screen.dart';
import 'package:blood_donor/features/dashboard/menus/presentation/screens/terms_conditions_screen.dart';
import 'package:blood_donor/features/dashboard/notifications/data/model/notificationModel.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/constroller/notification_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/enum/notification_enum.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/screens/notification_screen.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/map_request_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/post_request_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/screens/map_request_screen.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/screens/post_request_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

import 'fake_maps.dart';
import 'fakes.dart';
import 'harness.dart';

// The controllers below skip Firebase and location, the pages are the real ones.
// ignore_for_file: must_call_super

FeedTakerModel _taker(String name, String blood, String situation,
        {bool over = false}) =>
    FeedTakerModel.fromJson({
      'taker_id': name,
      'name': name,
      'email': 'taker@test.com',
      'image': '',
      'hospitalname': 'Shaukat Khanum Memorial Hospital',
      'date': '2026-12-22',
      'time': '04:30 PM',
      'location': longAddress,
      'blood': blood,
      'note': 'Please bring your CNIC. The ward is on the second floor.',
      'situation': situation,
      'status': over,
    });

class _Feed extends FeedController {
  @override
  void onInit() => takerList = [
        _taker('Sana Tariq', 'AB+', 'critical'),
        _taker('Muhammad Usman Ghani Khan', 'O-', 'normal'),
      ];

  @override
  Future<bool> checkChatBox(Map<String, dynamic> payload) async =>
      payload['senderEmail'] == 'nobody';
}

class _Requests extends BloodRequestController {
  @override
  void onInit() => takerList = [
        _taker('Sana Tariq', 'AB+', 'critical'),
        _taker('Sana Tariq', 'O-', 'normal', over: true),
      ];
}

class _ChatRequests extends ChatRequestController {
  @override
  void onInit() => chatRequestList = [
        for (final String name in ['Bilal Ahmed Chaudhry', 'Hamza Ali'])
          ChatRequestModel.fromJson({'senderName': name, 'image': ''})
      ];
}

class _MapDonate extends MapDonateController {
  _MapDonate(Map<String, dynamic> payload) : super(payload: payload);
  @override
  void onInit() {
    hospital = fakeHospital;
    mapProblem = 'Turn on your location to see the way.';
  }
}

class _PostRequest extends PostRequestController {
  _PostRequest() : super(bloodgroup: 'AB+');
  @override
  void onInit() {
    blood.text = 'AB+';
    selectedBlood = 'Platelets';
    selectedValue = 'critical';
    hospital.text = 'Shaukat Khanum Memorial Hospital';
    location.text = longAddress;
    selectedDate = DateTime(2026, 12, 22);
    selectedTime = const TimeOfDay(hour: 16, minute: 30);
    hospitalPlace = fakeHospital;
    spots = [
      for (final it in _MapRequest(6).donorPlaces)
        (place: it.place, group: it.group)
    ];
  }
}

class _MapRequest extends MapRequestController {
  _MapRequest(int found)
      : super(
            payload: _payload, userList: [], locationList: [], imageList: []) {
    nearbyDonors = List.filled(found, 'x');
    hospital = fakeHospital;
    donorPlaces = [
      for (int i = 0; i < found + 4; i++)
        (
          place: LatLng(
              fakeHospital.latitude + .012 * (i % 5 - 2) + .003 * i % .01,
              fakeHospital.longitude + .011 * ((i * 3) % 7 - 3)),
          near: i < found,
          group: i < found ? 'AB+' : const ['A+', 'O-', 'B+', 'O+'][i % 4]
        )
    ];
    isSearching = false;
  }
  @override
  void onInit() {}
}

class _Chats extends ChatController {
  @override
  void onInit() => chatList = [_chat, _chat, _chat];
}

class _Messages extends MessageController {
  _Messages() : super(payload: _chat);
  @override
  void onInit() {}
  @override
  Stream<QuerySnapshot> getMessagesList(String a, String b) =>
      const Stream.empty();
  @override
  Stream<bool> getOnlineOffline(String a, String b) => Stream.value(true);
}

class _Account extends AccountController {
  _Account(Duration left) {
    remainingTime = left;
    availablility = left > Duration.zero;
  }
  @override
  void onInit() {}
}

class _Switcher extends UserSwticherController {
  @override
  void onInit() => checkExistDonor = true;
}

class _History extends HistoryController {
  @override
  void onInit() => historyList = [
        for (final (String name, String blood) in [
          ('Ayesha Siddiqui', 'AB+'),
          ('Muhammad Usman Ghani Khan', 'O-'),
          ('Sana Tariq', 'B+')
        ])
          BloodHistoryModel.fromMap({
            'takernaem': name,
            'takeremail': 'someone.with.long.name@test.com',
            'takerblood': blood
          })
      ];
}

class _Vouchers extends VoucherController {
  @override
  void onInit() => voucherList = [
        for (final int year in [2030, 2025])
          VoucherModel(
              id: '1',
              name: 'Bilal Ahmed Chaudhry',
              email: 'donor@test.com',
              number: '03001234567',
              image: '',
              blood: 'AB+',
              title: '20% off at Cafe Zouk',
              description: 'Show this voucher before you pay. One per visit.',
              startDate: DateTime(year, 1, 5),
              endDate: DateTime(year, 3, 5),
              designName: 'Cafe Zouk',
              designPath: 'https://test.com/a.pdf',
              isUsed: false)
      ];
}

class _Terms extends TermConditionController {
  @override
  void onInit() {
    termsConditionModel = TermsConditionModel(
        eligibility: true,
        privacyPolicy: true,
        donationProcess: true,
        safety: true,
        hygiene: false,
        userId: '');
    adminTermsconditionModel = AdminTermsconditionModel.fromJson({
      'id': 1,
      'terms_condition': 'Donors must be between 18 and 60 years old. ' * 12
    });
  }
}

class _Invite extends InviteController {
  @override
  void onInit() => filteredContacts = [
        Contact(displayName: 'Hamza Ali', phones: [Phone('0300 1234567')]),
        Contact(displayName: 'Muhammad Usman Ghani Khan'),
      ];
}

class _Notifications extends NotificationsProvider {
  @override
  final List<NotificationModel> notifications = [
    for (final bool read in [false, true])
      NotificationModel(
          notificationType: NotificationType.news,
          id: 1,
          title: 'New blood request',
          content:
              'Ayesha Siddiqui needs AB+ blood at Shaukat Khanum Memorial Hospital.',
          timeSpan: DateTime(2026, 12, 18, 16, 30))
        ..read = read
  ];
  @override
  Future<void> loadNotifications() async {}
}

final ChatAcceptModel _chat = ChatAcceptModel.fromJson({
  'taker_name': 'Ayesha Siddiqui',
  'taker_email': 'taker@test.com',
  'donor_name': 'Bilal Ahmed Chaudhry',
  'donor_email': 'donor@test.com',
  'time': '4:30 PM',
});

final Map<String, dynamic> _payload = {
  'fullname': 'Sana Tariq',
  'name': 'Sana Tariq',
  'image': '',
  'email': 'taker@test.com',
  'hospitalname': 'Shaukat Khanum Memorial Hospital',
  'date': '2026-12-22',
  'time': '04:30 PM',
  'location': longAddress,
  'note': 'Please bring your CNIC. The ward is on the second floor.',
  'blood': 'AB+',
  'blood_type': 'Platelets',
  'situation': 'critical',
};

void main() {
  setUpAll(prepareApp);
  tearDown(Get.reset);

  for (final (String s, Size size) in [
    ('', const Size(390, 844)),
    ('_small', const Size(320, 600))
  ]) {
    group('pages$s', () {
      testWidgets('feed', (t) async {
        signIn('donor');
        Get.put<FeedController>(_Feed());
        await showPage(t, 'feed$s', const FeedScreen(id: ''), size: size);
        signIn('donor');
        Get.put<ChatRequestController>(_ChatRequests());
        Get.put(FeedTabController()..index = 2);
        await showPage(t, 'chat_requests$s', const FeedScreen(id: ''),
            size: size);
        signIn('donor');
        Get.put<MapDonateController>(_MapDonate(_payload));
        await showPage(t, 'feed_map$s', MapOnDonator(payload: _payload),
            size: size);
      });
      testWidgets('own requests', (t) async {
        signIn('taker');
        Get.put<BloodRequestController>(_Requests());
        await showPage(t, 'requests$s', const FeedScreen(id: ''), size: size);
      });
      testWidgets('post a request', (t) async {
        signIn('taker');
        for (final int step in [0, 1, 2]) {
          signIn('taker');
          Get.put<PostRequestController>(_PostRequest());
          await showPage(
              t, 'post_$step$s', PostRequestScreen(blood: 'AB+', step: step),
              size: size);
        }
        for (final int found in [0, 7]) {
          signIn('taker');
          signIn('taker');
          Get.delete<MapRequestController>();
          Get.put<MapRequestController>(_MapRequest(found));
          await showPage(
              t,
              'post_map_$found$s',
              MapRequestScreen(
                  payload: _payload,
                  userList: const [],
                  userLocationList: const [],
                  imageList: const []),
              size: size);
        }
      });
      testWidgets('chat', (t) async {
        signIn('donor');
        Get.put<ChatController>(_Chats());
        await showPage(t, 'chats$s', const ChatScreen(), size: size);
        signIn('donor');
        Get.put<MessageController>(_Messages());
        await showPage(t, 'chat_empty$s', MessageScreen(chatModel: _chat),
            size: size);
        signIn('donor');
        await showPage(
            t,
            'messages$s',
            Scaffold(
              body: MessageList(myEmail: 'me', messages: [
                for (final (int i, String text, bool me, String day) in [
                  (4, 'On my way now', true, '19'),
                  (
                    3,
                    'Thank you so much. Gate 2 is the closest to the ward.',
                    false,
                    '19'
                  ),
                  (2, 'Yes, I can be there at 4:30', true, '18'),
                  (1, 'Assalam o alaikum, can you come today?', false, '18'),
                ])
                  {
                    'index': i,
                    'content': text,
                    'receiver_email': me ? 'me' : 'them',
                    'time': '$day-12-2026 4.${10 + i} PM'
                  }
              ]),
            ),
            size: size);
      });
      testWidgets('account', (t) async {
        signIn('donor');
        Get.put<AccountController>(_Account(const Duration(days: 34)));
        await showPage(t, 'account$s', const AccountScreen(), size: size);
        signIn('donor');
        Get.put<HistoryController>(_History());
        await showPage(t, 'history$s', const HistoryScreen(), size: size);
        signIn('donor');
        Get.put<VoucherController>(_Vouchers());
        await showPage(t, 'vouchers$s', const VoucherScreen(), size: size);
        signIn('donor');
        await showPage(
            t, 'edit$s', EditProfileScreen(model: UserController.to.userModel!),
            size: size);
        signIn('donor');
        await showPage(t, 'address$s', const ManageAddressScreen(), size: size);
        signIn('donor');
        await showPage(t, 'referral$s', const RefferalInvitationScreen(),
            size: size);
        signIn('donor');
        Get.put<UserSwticherController>(_Switcher());
        await showPage(t, 'switch$s', const UserSwitcherScreen(), size: size,
            then: () async {
          await t.ensureVisible(find.text('Taker'));
          await t.tap(find.text('Taker'));
        });
      });
      testWidgets('menus', (t) async {
        signIn('taker');
        await showPage(t, 'menu$s', const MenuSettingScreen(), size: size);
        signIn('taker');
        await showPage(t, 'settings$s', const SettingsScreen(), size: size);
        signIn('taker');
        await showPage(t, 'help$s', const HelpCenterScreen(), size: size);
        signIn('taker');
        Get.put<TermConditionController>(_Terms());
        await showPage(t, 'terms$s', const TermsConditionScreen(), size: size);
        signIn('taker');
        Get.put<InviteController>(_Invite());
        await showPage(t, 'invite$s', const InviteScreen(), size: size);
        signIn('taker');
        await showPage(t, 'logout$s', const LogoutScreen(), size: size);
        signIn('taker');
        await showPage(
            t,
            'faqs$s',
            FAQsScreen(faqs: [
              FaqModel(
                  question: 'Who can donate blood?',
                  answer:
                      'Healthy people between 18 and 60 who weigh more than 50 kg.'),
              FaqModel(
                  question: 'How long do I wait between two donations?',
                  answer: '90 days.'),
            ]),
            size: size,
            then: () => t.tap(find.text('Who can donate blood?')));
      });
      testWidgets('notifications', (t) async {
        signIn('donor');
        await Get.delete<NotificationsProvider>();
        Get.put<NotificationsProvider>(_Notifications());
        await showPage(t, 'notifications$s', const NotificationScreen(),
            size: size);
      });
      testWidgets('dialogs', (t) async {
        await showPage(
            t,
            'confirm$s',
            Builder(
                builder: (context) => Scaffold(
                    body: AppButton('open',
                        onPressed: () => confirmDialog(context,
                            icon: Icons.logout_rounded,
                            title: 'Log out?',
                            message:
                                'You will not hear about blood requests until you sign in again.',
                            confirmLabel: 'Log out')))),
            size: size,
            then: () => t.tap(find.text('open')));
      });
    });
  }
}
