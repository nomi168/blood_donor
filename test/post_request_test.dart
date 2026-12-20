import 'dart:async';

import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/domain/repository_post_request.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/map_request_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/post_request_controller.dart';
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

  bool isOffline = false;

  @override
  Future<List<UserModel>> getUserData(String blood) async {
    if (isOffline) throw Exception('offline');
    expect(blood, isEmpty, reason: 'the map shows every blood group');
    return [
      for (final (id, group) in [('1', 'A+'), ('2', 'O-'), ('3', 'A+')])
        UserModel.fromJson({'id': id, 'bloodgroup': group, 'type': 'donor'})
    ];
  }

  @override
  Future<List<UserLocationModel>> getDonorLocations() async => [
        for (final (id, place) in [
          ('1', '31.51, 74.30'),
          ('2', '31.50, 74.31'),
          ('3', '33.68, 73.04'), // another city
          ('4', '31.50, 74.30'), // not a donor
          ('1', 'bad address'),
        ])
          UserLocationModel(userId: id, userName: '', userLcoation: place)
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGeocoding extends GeocodingPlatform {
  @override
  Future<List<Location>> locationFromAddress(String address) async {
    if (address == 'bad address') throw const NoResultFoundException();
    return [
      Location(latitude: 31.5, longitude: 74.3, timestamp: DateTime(2026, 1, 1))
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
      userList: [],
      locationList: [
        UserLocationModel(
            userId: '1', userName: 'x', userLcoation: 'bad address'),
        UserLocationModel(
            userId: '2', userName: 'y', userLcoation: 'good address'),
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

  group('the map in the form', () {
    Future<PostRequestController> open(WidgetTester tester) async {
      await start(tester);
      final form = Get.put(
          PostRequestController(bloodgroup: 'A+', postRequest: repository));
      await settle(tester);
      return form;
    }

    List<String> shown(PostRequestController form, {bool? near}) => [
          for (final it in form.donorPlaces)
            if (near == null || it.near == near) it.group
        ];

    testWidgets('shows donors of every blood group', (tester) async {
      final form = await open(tester);
      expect(shown(form), unorderedEquals(['A+', 'A+', 'O-']));
      expect(form.isFindingDonors, isFalse);
      expect(form.donorsInWords, '3 donors, 2 with A+');

      form.blood.text = 'O-';
      expect(shown(form, near: true), ['O-']);
    });

    testWidgets('finds the hospital while the address is typed',
        (tester) async {
      final form = await open(tester);
      form.location.text = 'bad address';
      await settle(tester);
      expect(form.mapProblem, 'This address is not on the map.');

      form.location.text = 'hospital';
      await settle(tester);
      expect(form.mapProblem, isNull);
      expect(form.hospitalPlace, isNotNull);
      expect(shown(form, near: true), ['A+'], reason: 'one is too far');
      expect(form.donorsInWords, '2 donors within 5 km, 1 with A+');
    });

    testWidgets('only the right blood group is asked', (tester) async {
      final form = await open(tester);
      form.prepareDonors();
      await settle(tester);
      expect(form.userList.map((it) => it.id), ['1', '3']);
      expect(form.filteredList.map((it) => it.userId), ['1', '3', '1']);
      expect(form.otherDonors.map((it) => it.group), ['O-']);
    });

    testWidgets('can be tried again', (tester) async {
      repository.isOffline = true;
      final form = await open(tester);
      expect(form.mapProblem, contains('could not be loaded'));
      repository.isOffline = false;
      form.retryMap();
      await settle(tester);
      expect(form.mapProblem, isNull);
      expect(form.spots, hasLength(3));
    });
  });

  testWidgets('the last map also shows the other blood groups', (tester) async {
    final first = await start(tester);
    final controller = Get.put(MapRequestController(
        payload: first.payload,
        userList: [],
        locationList: first.locationList,
        imageList: [],
        otherDonors: [(address: '31.50, 74.31', group: 'O-')],
        postRequest: repository));
    await settle(tester);
    expect([for (final it in controller.donorPlaces) (it.group, it.near)],
        [('A+', true), ('O-', false)]);
    expect(controller.nearbyDonors, ['good address']);
  });
}
