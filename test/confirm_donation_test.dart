import 'dart:async';

import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/taker_anaylsis_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/see_more/taker_analysis_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

class _FakeHomeRepository implements HomeRepository {
  final List<String> confirmedIds = [];

  @override
  Future<bool> updateReceivedStatue(String id) async {
    confirmedIds.add(id);
    return true;
  }

  @override
  Future<bool> checkIsNextProcess(String id) async => false;

  @override
  Future<String?> getCurrentDonorLocation(String id) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(Get.reset);

  // Firebase isn't initialised here, so telling the donor always fails. The
  // donation still has to be confirmed.
  testWidgets('taker can confirm even when the notification fails',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final model = DonateAcceptModel.fromJson(
        {'id': 'req1', 'donor_email': 'donor@test.com', 'donor_name': 'Ali'});
    final repository = _FakeHomeRepository();
    Get.put(UserController()
      ..isUserData = true
      ..userModel =
          UserModel.fromJson({'type': 'taker', 'created_at': Timestamp.now()}));

    await tester.pumpWidget(Sizer(
      builder: (_, __, ___) => GetMaterialApp(
        builder: EasyLoading.init(),
        home: const SizedBox(),
      ),
    ));
    final mapController = Completer<GoogleMapController>();
    final controller = Get.put(TakerAnaylsisController(
        payload: model,
        mapController: mapController,
        homeRepository: repository));
    Get.to(() =>
        TakerAnalysisScreen(donateModel: model, mapController: mapController));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Confirm Donation'), findsOneWidget);
    await tester.tap(find.text('Confirm Donation'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repository.confirmedIds, isEmpty);

    await tester.tap(find.text('Yes, Confirm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(repository.confirmedIds, ['req1']);
    expect(controller.isNextProcess, isTrue);
    expect(find.text('Confirm Donation'), findsNothing);

    // Let the snackbar finish, then leave and stop the button animation
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    navigator!.pop();
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    Get.delete<TakerAnaylsisController>();
  });
}
