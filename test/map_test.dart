import 'dart:convert';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/map_pins.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:geocoding_platform_interface/geocoding_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'ui/fake_maps.dart';

class _Way extends GetxController with WayOnMap {}

class _Geocoding extends GeocodingPlatform {
  @override
  Future<List<Location>> locationFromAddress(String address) async {
    if (address == 'nowhere') throw const NoResultFoundException();
    return [
      Location(
          latitude: fakeHospital.latitude,
          longitude: fakeHospital.longitude,
          timestamp: DateTime(2026))
    ];
  }
}

class _Gps extends GeolocatorPlatform {
  bool isOn = true;
  @override
  Future<bool> isLocationServiceEnabled() async => isOn;
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<Position> getCurrentPosition(
          {LocationSettings? locationSettings}) async =>
      Position(
          latitude: fakeRoad.first.latitude,
          longitude: fakeRoad.first.longitude,
          timestamp: DateTime(2026),
          accuracy: 5,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0);
}

void main() {
  late _Gps gps;
  setUp(() {
    GeocodingPlatform.instance = _Geocoding();
    GeolocatorPlatform.instance = gps = _Gps();
  });

  group('places', () {
    test('coordinates are read, not looked up', () async {
      expect(await findPlace('31.5, 74.25'), const LatLng(31.5, 74.25));
    });
    test('an unknown address is not a crash', () async {
      expect(await findPlace('nowhere'), isNull);
      expect(await findPlace('  '), isNull);
    });
  });

  group('the road', () {
    // The example of Google's own documentation
    const String encoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';

    test('is decoded', () {
      expect(decodePolyline(encoded), const [
        LatLng(38.5, -120.2),
        LatLng(40.7, -120.95),
        LatLng(43.252, -126.453)
      ]);
      expect(decodePolyline(''), isEmpty);
    });

    test('has its shape and travel time', () async {
      final client = MockClient((_) async => http.Response(
          jsonEncode({
            'status': 'OK',
            'routes': [
              {
                'overview_polyline': {'points': encoded},
                'legs': [
                  {
                    'duration': {'value': 3900}
                  }
                ]
              }
            ]
          }),
          200));
      final Road? road =
          await findRoad(fakeRoad.first, fakeHospital, client: client);
      expect(road!.points, hasLength(3));
      expect(road.seconds, 3900);
    });

    test('can be missing', () async {
      final refused = MockClient((_) async =>
          http.Response('{"status":"REQUEST_DENIED","routes":[]}', 200));
      expect(
          await findRoad(fakeHospital, fakeHospital, client: refused), isNull);
      final none = MockClient((_) async =>
          http.Response('{"status":"ZERO_RESULTS","routes":[]}', 200));
      final broken = MockClient((_) async => http.Response('<html>', 500));
      expect(await findRoad(fakeHospital, fakeHospital, client: none), isNull);
      expect(
          await findRoad(fakeHospital, fakeHospital, client: broken), isNull);
    });

    test('gets shorter while the donor drives', () {
      final LatLng third = fakeRoad[3];
      final List<LatLng> rest = restOfRoad(fakeRoad, third)!;
      expect(rest.first, third);
      expect(rest.last, fakeHospital);
      expect(lengthInKm(rest), lessThan(lengthInKm(fakeRoad)));
    });

    test('is another one for a donor who left it', () {
      expect(restOfRoad(fakeRoad, const LatLng(31.60, 74.20)), isNull);
    });
  });

  group('the way', () {
    test('is a straight line when there is no road', () async {
      final way = _Way();
      await way.loadWay('hospital');
      expect(way.route, [fakeRoad.first, fakeHospital]);
      expect(way.isRoad, isFalse);
      expect(way.distanceInKm, closeTo(8.1, .2));
      expect(way.isMapLoading, isFalse);
      expect(way.mapProblem, isNull);
    });

    test('says what is missing and can be tried again', () async {
      final way = _Way();
      gps.isOn = false;
      await way.loadWay('hospital');
      expect(way.mapProblem, contains('Turn on your location'));
      expect(way.hospital, fakeHospital, reason: 'still on the map');

      gps.isOn = true;
      await way.loadWay('hospital');
      expect(way.mapProblem, isNull);
      expect(way.donor, fakeRoad.first);
    });

    test('keeps its direction while the donor stands still', () {
      final way = _Way()..hospital = fakeHospital;
      way.moveDonor(const LatLng(31.5, 74.3));
      way.moveDonor(const LatLng(31.5, 74.301));
      expect(way.heading, closeTo(90, 1), reason: 'to the east');
      way.moveDonor(const LatLng(31.50002, 74.301)); // 2 m to the north
      expect(way.heading, closeTo(90, 1));
    });
  });

  test('the drop takes the short way round', () {
    expect(turnBetween(350, 10, .5), closeTo(0, .001));
    expect(turnBetween(10, 350, 1), 350);
    expect(turnBetween(90, 180, .5), 135);
  });

  group('the camera', () {
    late FakeMaps maps;
    setUp(() => GoogleMapsFlutterPlatform.instance = maps = FakeMaps());

    Future<void> show(WidgetTester t, AppMap map) async {
      await t.pumpWidget(MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(body: SizedBox(width: 390, height: 400, child: map))));
      for (int i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    String last() => maps.moves.last.updateType.name;

    testWidgets('shows both ends, and only the hospital without a donor',
        (t) async {
      await show(t, const AppMap(hospital: fakeHospital));
      expect(last(), 'newLatLngZoom');
      await show(t, AppMap(hospital: fakeHospital, donor: fakeRoad.first));
      expect(last(), 'newLatLngBounds');
    });

    testWidgets('drives along, until the user moves the map', (t) async {
      AppMap at(int i) => AppMap(
          hospital: fakeHospital,
          donor: fakeRoad[i],
          route: fakeRoad.sublist(i),
          isRoad: true,
          donorIsMe: true,
          isTravelling: true,
          followDonor: true);
      await show(t, at(0));
      expect(last(), 'newLatLngBounds');
      await show(t, at(1));
      expect(last(), 'newCameraPosition');

      await t.drag(find.byType(GoogleMap), const Offset(40, 0));
      final int before = maps.moves.length;
      await show(t, at(2));
      expect(maps.moves.length, before);

      await t.tap(find.byIcon(Icons.navigation_outlined));
      await t.pump();
      expect(last(), 'newCameraPosition');
    });

    testWidgets('a problem can be tried again', (t) async {
      int tries = 0;
      await show(
          t, AppMap(problem: 'Turn on your location', onRetry: () => tries++));
      await t.tap(find.text('Try again'));
      expect(tries, 1);
    });
  });
}
