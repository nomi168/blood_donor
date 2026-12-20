import 'dart:async';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/blood_bank_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/current_location_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donate_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_feedback_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_location_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/emergency_taker_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/home_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_anaylsis_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_reach_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_bank_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_donate_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/taker_blood_bank_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/compete_journey_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/current_location.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_journey/donor_location_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/donate_blood/donate_bood_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/emergency_help/emergency_donor_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/emergency_help/emergency_taker_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/home_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/complete_taker_journey_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/feedback_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/taker_analysis_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/taker_reach.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/blood_banks_update/blood_bank_route_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fake_maps.dart';
import 'fakes.dart';
import 'harness.dart';

// The controllers below skip Firebase and location, the pages are the real ones.
// ignore_for_file: must_call_super

class _Banks extends BloodBankController {
  @override
  void onInit() {
    selectedGroup = 'AB+';
    bloodBankList = [
      for (final name in ['Sundas Foundation', 'Fatimid Foundation'])
        BloodBank.fromMap({
          'name': name,
          'email': 'bank@test.com',
          'contact_no': '0421234567',
          'address': '72 Shadman Colony',
          'city': 'Lahore',
          'created_at': DateTime(2026),
          'blood_bank_timings': [],
        })
    ];
  }
}

class _Emergency extends EmergencyTakerController {
  @override
  void onInit() {
    takerModel = FeedTakerModel(isEmergencyHelp: true, situation: 'normal');
    remainingTime = const Duration(hours: 2, minutes: 14, seconds: 9);
  }
}

class _Donor extends DonorLocationController {
  _Donor(bool confirmed) : super(payload: fakeAccept()) {
    isNextProcess.value = confirmed;
    putOnFakeRoad(this);
    minutes = 24;
    distanceInKm = 8.4;
  }
  @override
  Future<void> onInit() async {}
}

class _Travel extends CurrentLocationController {
  _Travel() : super(model: fakeAccept());
  @override
  void onInit() {
    putOnFakeRoad(this, from: 4);
    minutes = 24;
    distanceInKm = 8.4;
  }
}

class _Analysis extends TakerAnaylsisController {
  _Analysis() : super(payload: fakeAccept());
  @override
  Future<void> onInit() async {
    hospital = fakeHospital;
    donor = fakeRoad.first;
    route = [fakeRoad.first, fakeHospital];
    distanceInKm = 8.2;
  }
}

class _BankRoute extends BloodBankRouteController {
  _BankRoute() : super(bank: _bankOnMap);
  @override
  void onInit() {
    putOnFakeRoad(this);
    minutes = 18;
  }
}

final BloodBank _bankOnMap = BloodBank.fromMap({
  'name': 'Sundas Foundation Blood Bank',
  'address': longAddress,
  'contact_no': '04235881234',
});

class _Reach extends TakerReachController {
  _Reach() : super(payload: fakeAccept(), donorLocation: '');
  @override
  Future<void> onInit() async {
    putOnFakeRoad(this, from: 2);
    hours = 1;
    minutes = 5;
    distanceInKm = 31;
  }
}

class _Feedback extends DonorFeedbackController {
  _Feedback() : super(payload: fakeAccept());
  @override
  void onInit() {
    hospital = fakeHospital;
    selectedRating = 4;
  }
}

class _Donate extends DonateBloodController {
  _Donate(FeedTakerModel taker) : super(payload: taker);
  @override
  void onInit() {
    putOnFakeRoad(this);
    distanceInKm = 6.2;
  }
}

void main() {
  setUpAll(prepareApp);
  tearDown(Get.reset);

  for (final (String s, Size size) in [
    ('', const Size(390, 844)),
    ('_small', const Size(320, 600)),
  ]) {
    group('home$s', () {
      testWidgets('taker', (t) async {
        signIn('taker');
        final home = Get.put<HomeController>(FakeHomeController());
        home.selectedBloodGroup = 'O-';
        await showPage(t, 'home_taker$s', const HomeScreen(), size: size);
        signIn('taker');
        Get.put<HomeController>(FakeHomeController()).seeList = fakeAccept();
        await showPage(t, 'home_taker_found$s', const HomeScreen(), size: size);
      });
      testWidgets('donor', (t) async {
        signIn('donor');
        final home = Get.put<HomeController>(FakeHomeController());
        home.donorData = fakeAccept();
        home.takerList = [
          fakeTaker('Sana Tariq', 'AB+', 'critical'),
          fakeTaker('Usman Ghani', 'O-', 'normal'),
        ];
        await showPage(t, 'home_donor$s', const HomeScreen(),
            size: size, tearDownPage: false);
        await t.drag(find.byType(ListView).first, const Offset(0, -700));
        await settle(t);
        await saveShot(t, 'home_donor_b$s');
        expect(t.takeException(), isNull);
      });
      testWidgets('donor resting, nothing nearby', (t) async {
        signIn('donor');
        Get.put<HomeController>(FakeHomeController()).isAvailability = true;
        await showPage(t, 'home_donor_rest$s', const HomeScreen(), size: size);
      });
      testWidgets('nav bar', (t) async {
        await showPage(
          t,
          'nav$s',
          Scaffold(
            bottomNavigationBar: DropNavBar(
              selected: 2,
              onSelected: (_) {},
              items: const [
                DropNavItem(0, 'Feed', Icons.water_drop_outlined),
                DropNavItem(2, 'Home', Icons.home_outlined),
                DropNavItem(4, 'Switch', Icons.swap_horiz_rounded),
                DropNavItem(1, 'Chat', Icons.chat_bubble_outline_rounded),
                DropNavItem(3, 'Account', Icons.person_outline_rounded),
              ],
            ),
          ),
          size: size,
        );
      });
      testWidgets('blood banks', (t) async {
        signIn('donor');
        Get.put<BloodBankController>(_Banks());
        await showPage(t, 'banks$s', const BloodBankScreen(), size: size);
        signIn('donor');
        await showPage(
            t,
            'bank_form$s',
            BloodDonateScreen(
                bloodModel: _Banks().let((b) {
                  b.onInit();
                  return b.bloodBankList.first;
                }),
                selectedBloodType: 'AB+'),
            size: size);
        await showPage(t, 'bank_taker$s', const TakerBloodBankScreen(),
            size: size);
      });
      testWidgets('emergency', (t) async {
        await showPage(t, 'emergency_donor$s', const EmergencyDonorScreen(),
            size: size);
        Get.put<EmergencyTakerController>(_Emergency()).isLanguage = true;
        await showPage(t, 'emergency_taker$s', const EmergencyTakerScreen(),
            size: size);
      });
      testWidgets('accept a request', (t) async {
        signIn('donor');
        final taker = fakeTaker('Sana Tariq', 'AB+', 'critical');
        Get.put<DonateBloodController>(_Donate(taker));
        await showPage(t, 'donate$s', DonateBoodScreen(payload: taker),
            size: size);
        await showPage(
          t,
          'donate_done$s',
          Material(
            child: DonationNoteDialog(
                title: 'Thank you for helping',
                message: 'Sana has been told.',
                onContinue: () {}),
          ),
          size: size,
        );
      });
      testWidgets('donor journey', (t) async {
        signIn('donor');
        Get.put<BloodBankRouteController>(_BankRoute());
        await showPage(
            t, 'bank_route$s', BloodBankRouteScreen(bank: _bankOnMap),
            size: size);
        for (final bool confirmed in [false, true]) {
          Get.put<DonorLocationController>(_Donor(confirmed));
          await showPage(t, 'journey_donor_$confirmed$s',
              DonorLocationScreen(donateModel: fakeAccept()),
              size: size);
        }
        Get.put<CurrentLocationController>(_Travel());
        await showPage(
            t, 'travel$s', CurrentLocationScreen(model: fakeAccept()),
            size: size);
        await showPage(
            t, 'journey_end$s', CompeteJourneyScreen(donateModel: fakeAccept()),
            size: size);
      });
      testWidgets('taker journey', (t) async {
        Get.put<TakerAnaylsisController>(_Analysis());
        await showPage(t, 'journey_taker$s',
            TakerAnalysisScreen(donateModel: fakeAccept()),
            size: size);
        Get.put<TakerReachController>(_Reach());
        await showPage(t, 'reach$s',
            TakerReachScreen(acceptModel: fakeAccept(), donorLocation: ''),
            size: size);
        Get.put<DonorFeedbackController>(_Feedback());
        await showPage(
            t, 'feedback$s', FeedbackDonorScreen(donateModel: fakeAccept()),
            size: size);
        await showPage(
            t, 'journey_end_taker$s', const CompleteTakerJourneyScreen(),
            size: size);
      });
    });
  }
}

extension<T> on T {
  R let<R>(R Function(T) use) => use(this);
}
