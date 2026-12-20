import 'dart:async';

import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/domain/repository_post_request.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/map_request_controller.dart';
import 'package:blood_donor/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:geocoding_platform_interface/geocoding_platform_interface.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class _FakeRepository implements RepositoryPostRequest {
  int posts = 0;
  bool fail = false;

  @override
  Future<bool> postBloodRequest(Map<String, dynamic> payload) async {
    posts++;
    if (fail) throw Exception('offline');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGeocoding extends GeocodingPlatform {
  @override
  Future<List<Location>> locationFromAddress(String address) async {
    if (address == 'bad address') throw const NoResultFoundException();
    return [
      Location(
          latitude: 31.5, longitude: 74.3, timestamp: DateTime(2026, 1, 1))
    ];
  }
}

void main() {
  late _FakeRepository repository;

  setUp(() => repository = _FakeRepository());
  tearDown(Get.reset);

  Future<MapRequestController> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    GeocodingPlatform.instance = _FakeGeocoding();

    await tester.pumpWidget(Sizer(
      builder: (_, __, ___) => GetMaterialApp(
        navigatorKey: navigatorKey,
        builder: EasyLoading.init(),
        home: const Scaffold(),
      ),
    ));
    return MapRequestController(
      payload: {'location': 'hospital', 'name': 'Sara', 'blood': 'A+'},
      controller: Completer(),
      userList: [],
      locationList: [
        UserLocationModel(userId: '1', userName: 'x', userLcoation: 'bad address'),
        UserLocationModel(userId: '2', userName: 'y', userLcoation: 'good address'),
      ],
      imageList: [],
      postRequest: repository,
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  // UserController isn't registered, so notifying donors always fails here.
  testWidgets('a bad donor address or failed notification still posts',
      (tester) async {
    final controller = Get.put(await start(tester));
    await settle(tester);

    controller.getNearDonoesByLocations(10, 1);
    await settle(tester);

    expect(controller.nearbyDonors, ['good address']);
    expect(repository.posts, 1);
    expect(find.text('Blood is Successfully Requested'), findsOneWidget);

    // Posting again must not create a duplicate
    controller.justPostRequest();
    await settle(tester);
    expect(repository.posts, 1);
  });

  testWidgets('a failed post can be retried', (tester) async {
    final controller = Get.put(await start(tester));
    await settle(tester);

    repository.fail = true;
    controller.justPostRequest();
    await settle(tester);
    expect(find.text('Blood is Successfully Requested'), findsNothing);

    repository.fail = false;
    controller.justPostRequest();
    await settle(tester);
    expect(repository.posts, 2);
    expect(find.text('Blood is Successfully Requested'), findsOneWidget);
  });
}
