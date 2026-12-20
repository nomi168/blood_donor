import 'dart:async';

import 'package:blood_donor/core/utils/accept_request.dart';
import 'package:blood_donor/core/utils/app_version.dart';
import 'package:blood_donor/core/utils/request_expiry.dart';
import 'package:blood_donor/core/utils/services/notification_storage.dart';
import 'package:blood_donor/features/auth/presentation/controllers/card_scanning_controller.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/data/models/voucher_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/active_user_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/banner_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_location_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/home_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/data/model/notificationModel.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/enum/notification_enum.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 20, 15);
  Timestamp ago(Duration time) => Timestamp.fromDate(now.subtract(time));

  group('a blood request', () {
    bool expired(Duration age, String? date) =>
        isRequestExpired({'createdAt': ago(age), 'date': date}, now: now);

    test('closes after a day when the date has passed', () {
      expect(expired(const Duration(hours: 25), '2026-12-19'), isTrue);
      expect(expired(const Duration(hours: 25), null), isTrue);
    });
    test('stays open on the first day and until its date is over', () {
      expect(expired(const Duration(hours: 23), '2026-12-19'), isFalse);
      expect(expired(const Duration(days: 3), '2026-12-20'), isFalse);
      expect(expired(const Duration(days: 3), '2026-12-24'), isFalse);
    });
    test('stays open while the server time is still missing', () {
      expect(isRequestExpired({'date': '2026-12-01'}, now: now), isFalse);
    });
  });

  group('accepting', () {
    test('works for a free donor and a free request', () {
      expect(
          checkAcceptance(ofDonor: [], ofRequest: []), AcceptResult.accepted);
    });
    test('says it when the donor is the one who is busy', () {
      expect(
          checkAcceptance(ofDonor: [
            {'taker_received_status': false}
          ], ofRequest: []),
          AcceptResult.donorBusy);
    });
    test('is free again once the donor has finished the last journey', () {
      expect(
          checkAcceptance(ofDonor: [
            {'taker_received_status': true}
          ], ofRequest: []),
          AcceptResult.accepted);
    });
    test('allows one donor for a request', () {
      expect(checkAcceptance(ofDonor: [], ofRequest: [{}]),
          AcceptResult.alreadyTaken);
    });
  });

  test('the update page only opens for a really newer version', () {
    expect(isUpdateNeeded('1.0.9', '1.0.10'), isTrue);
    expect(isUpdateNeeded('1.0.9', '1.1'), isTrue);
    expect(isUpdateNeeded('1.0.9', '1.0.9'), isFalse);
    expect(isUpdateNeeded('1.0.10', '1.0.9'), isFalse);
    expect(isUpdateNeeded('1.0.9', null), isFalse, reason: 'no internet');
  });

  test('the user counts as active once a day', () {
    ActiveUserModel visit(Duration age) =>
        ActiveUserModel(email: 'a@test.com', today: ago(age));
    final old = visit(const Duration(days: 4));
    // The record of today doesn't have to be the first one
    expect(
        HomeController.wasActiveOn(now, [old, visit(Duration.zero)]), isTrue);
    expect(HomeController.wasActiveOn(now, [old]), isFalse);
    expect(HomeController.wasActiveOn(now, []), isFalse);
  });

  test('the age counts today, not when the card was issued', () {
    final controller = CardScanningController();
    expect(controller.isEligible(dob: '20/12/2008', today: now), isTrue);
    expect(controller.isEligible(dob: '21/12/2008', today: now), isFalse);
  });

  test('the arrival time is left out when it is not known', () {
    expect(arrivalText(0, 0), '');
    expect(arrivalText(1, 5), ' and will arrive in 1 hour and 5 minutes');
    expect(arrivalText(0, 1), ' and will arrive in 1 minute');
  });

  test('missing fields do not break the models', () {
    expect(BloodBank.fromMap({'name': 'City'}).bloodBankTimings, isEmpty);
    expect(BannerModel.fromJson({}).id, 0);
    expect(ActiveUserModel.fromJson({}).today, isNull);
    final end = Timestamp.fromDate(DateTime(2030, 3, 5));
    expect(
        VoucherModel.fromMap({'end_date': end}).endDate, DateTime(2030, 3, 5));
    final note = NotificationModel.fromJson({'title': 'Hi'});
    expect(note.notificationType, NotificationType.order);
    expect(note.read, isFalse);
  });

  test('notifications are kept while the app is closed', () async {
    SharedPreferences.setMockInitialValues({'user_email': 'a@test.com'});
    await NotificationStorage.initializeNotificationsStorage1();
    expect(Get.isRegistered<UserController>(), isFalse);

    for (final title in ['first', 'second']) {
      expect(
          await NotificationStorage.pushNewNotification(NotificationModel(
              id: 1,
              notificationType: NotificationType.order,
              title: title,
              content: '')),
          isTrue);
    }
    expect(
        (await NotificationStorage.loadNotifications()).first.title, 'second');
  });

  group('a travelling donor', () {
    const LatLng hospital = LatLng(31.5200, 74.3500);
    const LatLng near = LatLng(31.5204, 74.3500); // 45 m
    const LatLng far = LatLng(31.5700, 74.3500); // 5.5 km

    Future<DonorLocationController> travel(WidgetTester t,
        {bool told = false}) async {
      SharedPreferences.setMockInitialValues(
          {if (told) toldArrivedKey('7'): true});
      await t.pumpWidget(
          GetMaterialApp(builder: EasyLoading.init(), home: const Scaffold()));
      await t.pumpAndSettle();
      return DonorLocationController(
          payload: DonateAcceptModel.fromJson({'id': '7'}))
        ..hospital = hospital;
    }

    Future<void> settle(WidgetTester t) async {
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 10));
      await t.pumpAndSettle();
    }

    testWidgets('has not arrived on the way', (t) async {
      final controller = await travel(t);
      controller.moveDonor(far);
      await settle(t);
      expect(controller.distanceInKm, closeTo(5.56, .05));
      expect(controller.isReceived, isFalse);
    });
    testWidgets('can tell the patient after arriving', (t) async {
      final controller = await travel(t);
      controller.moveDonor(far);
      controller.moveDonor(near);
      await settle(t);
      expect(controller.isReceived, isTrue);
      expect(controller.tapCountReceived, 0);
    });
    testWidgets('does not have to tell the patient twice', (t) async {
      final controller = await travel(t, told: true);
      controller.moveDonor(near);
      await settle(t);
      expect(controller.tapCountReceived, 1);
    });
  });
}
