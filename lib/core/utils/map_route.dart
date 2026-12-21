import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

/// The map itself uses the key in AndroidManifest.xml, which also needs "Maps
/// SDK for Android" in Google Cloud.
const String _directionsKey = 'AIzaSyC0t7rU7N_NM5EJDsRAVpVYZrYWmUWwmPY';

/// Something the user can read and solve.
class MapProblem implements Exception {
  final String message;
  const MapProblem(this.message);
}

double kmBetween(LatLng a, LatLng b) =>
    Geolocator.distanceBetween(
        a.latitude, a.longitude, b.latitude, b.longitude) /
    1000;

double lengthInKm(List<LatLng> route) {
  double km = 0;
  for (int i = 1; i < route.length; i++) {
    km += kmBetween(route[i - 1], route[i]);
  }
  return km;
}

final Map<String, LatLng> _places = {};

/// Finds an address, or reads one that is written as "31.5, 74.3". Null when
/// there is no such place.
Future<LatLng?> findPlace(String address) async {
  final String text = address.trim();
  if (text.isEmpty) return null;

  final Match? numbers =
      RegExp(r'^(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)$').firstMatch(text);
  if (numbers != null) {
    return LatLng(
        double.parse(numbers.group(1)!), double.parse(numbers.group(2)!));
  }
  if (_places[text] case final LatLng known) return known;
  try {
    final List<Location> found = await _lookUp(text);
    if (found.isEmpty) return null;
    return _places[text] = LatLng(found.first.latitude, found.first.longitude);
  } on NoResultFoundException {
    return null;
  }
}

Future<void> _geocoderIsFree = Future.value();

/// iOS looks up one address at a time and refuses the rest.
Future<List<Location>> _lookUp(String text) {
  Future<List<Location>> ask() =>
      locationFromAddress(text).timeout(const Duration(seconds: 12));
  if (defaultTargetPlatform != TargetPlatform.iOS) return ask();
  final Future<List<Location>> found = _geocoderIsFree.then((_) => ask());
  _geocoderIsFree = found.then((_) {}, onError: (_) {});
  return found;
}

/// Where this phone is. Throws a [MapProblem] when it may not know. With
/// [openSettings] the phone's settings are opened when that is the only way.
Future<LatLng> findMe({bool openSettings = false}) async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    if (openSettings) await Geolocator.openLocationSettings();
    throw const MapProblem('Turn on your location to see the way.');
  }
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever && openSettings) {
    await Geolocator.openAppSettings();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const MapProblem('Allow the location to see the way.');
  }
  try {
    final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)));
    return LatLng(position.latitude, position.longitude);
  } on TimeoutException {
    // Indoors it can take long
    final Position? last = await Geolocator.getLastKnownPosition();
    if (last == null) {
      throw const MapProblem('Your location could not be found.');
    }
    return LatLng(last.latitude, last.longitude);
  }
}

class Road {
  final List<LatLng> points;
  final int seconds;
  final double km;
  Road(this.points, this.seconds) : km = lengthInKm(points);
}

/// The way by road, or null when Google has none.
Future<Road?> findRoad(LatLng from, LatLng to, {http.Client? client}) async {
  final http.Client web = client ?? http.Client();
  try {
    final http.Response response = await web
        .get(Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
          'origin': '${from.latitude},${from.longitude}',
          'destination': '${to.latitude},${to.longitude}',
          'key': _directionsKey,
        }))
        .timeout(const Duration(seconds: 12));
    final dynamic data = jsonDecode(response.body);
    final List<dynamic> routes = data['routes'] ?? const [];
    if (routes.isNotEmpty) {
      final List<dynamic> legs = routes.first['legs'] ?? const [];
      return Road(decodePolyline(routes.first['overview_polyline']['points']),
          legs.isEmpty ? 0 : legs.first['duration']['value']);
    }
    logError('No road: ${data['status']} ${data['error_message'] ?? ''}');
  } catch (e) {
    // Not the whole error, the address in it has the key
    logError('The road could not be loaded: ${e.runtimeType}');
  } finally {
    if (client == null) web.close();
  }
  return null;
}

/// Google sends a road as text, see "Encoded Polyline Algorithm Format".
List<LatLng> decodePolyline(String encoded) {
  final List<LatLng> points = [];
  int index = 0, lat = 0, lng = 0;

  int next() {
    int shift = 0, result = 0, b;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1F) << shift;
      shift += 5;
    } while (b >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
  }

  while (index < encoded.length) {
    lat += next();
    lng += next();
    points.add(LatLng(lat / 1E5, lng / 1E5));
  }
  return points;
}

/// What is left of [road] for somebody who is at [place], or null when they
/// are more than [offRoadInKm] away from it.
List<LatLng>? restOfRoad(List<LatLng> road, LatLng place,
    {double offRoadInKm = .08}) {
  if (road.length < 2) return null;
  int best = 0;
  double bestKm = double.infinity;
  for (int i = 0; i < road.length - 1; i++) {
    final double km = kmBetween(place, _nearestOn(road[i], road[i + 1], place));
    if (km < bestKm) {
      bestKm = km;
      best = i;
    }
  }
  if (bestKm > offRoadInKm) return null;
  return [place, ...road.skip(best + 1)];
}

/// The point between [a] and [b] that is closest to [place].
LatLng _nearestOn(LatLng a, LatLng b, LatLng place) {
  // Degrees of longitude are shorter than those of latitude
  final double k = math.cos(place.latitude * math.pi / 180);
  final double dx = (b.longitude - a.longitude) * k;
  final double dy = b.latitude - a.latitude;
  final double square = dx * dx + dy * dy;
  if (square == 0) return a;
  final double t = (((place.longitude - a.longitude) * k * dx +
              (place.latitude - a.latitude) * dy) /
          square)
      .clamp(0.0, 1.0);
  return LatLng(
      a.latitude + dy * t, a.longitude + (b.longitude - a.longitude) * t);
}

/// A donor, a hospital and the way between them. `AppMap.way` draws it.
mixin WayOnMap on GetxController {
  LatLng? donor;
  LatLng? hospital;

  /// What is left of the way. A straight line as long as no road is known.
  List<LatLng> route = const [];
  bool isRoad = false;

  /// Where the donor is going, in degrees from the north.
  double heading = 0;

  bool isMapLoading = false;
  String? mapProblem;

  /// As the crow flies: for the 20 km limit and for arriving.
  double distanceInKm = 0;
  int hours = 0;
  int minutes = 0;
  int seconds = 0;

  Road? _road;
  Future<void>? _loading;
  DateTime? _loadedAt;
  LatLng? _turnedAt;

  /// By road when it is known.
  double get kmToGo => isRoad ? lengthInKm(route) : distanceInKm;

  /// Finds both ends and the road. The donor is the user of this phone, unless
  /// [donorPlace] says otherwise.
  Future<void> loadWay(String hospitalAddress,
      {Future<LatLng?> Function()? donorPlace,
      bool openSettings = false}) async {
    if (isMapLoading) return;
    isMapLoading = true;
    mapProblem = null;
    update();
    try {
      hospital ??= await findPlace(hospitalAddress);
      if (isClosed) return;
      if (hospital == null) {
        mapProblem = 'This address is not on the map.';
      }
      update();

      final LatLng? start = donorPlace == null
          ? await findMe(openSettings: openSettings)
          : await donorPlace();
      if (isClosed) return;
      if (start == null) {
        mapProblem ??= 'The donor has not shared a location yet.';
      } else {
        moveDonor(start);
        await _loadRoad();
      }
    } on MapProblem catch (problem) {
      mapProblem = problem.message;
    } catch (e) {
      logError('The map could not be loaded: $e');
      mapProblem = 'The way could not be loaded. Check your internet.';
    } finally {
      isMapLoading = false;
      if (!isClosed) update();
    }
  }

  /// Puts the donor at [place] and works out what is left of the way.
  void moveDonor(LatLng place) {
    // Standing still the GPS jumps a few metres, that is not a direction
    final LatLng turnedAt = _turnedAt ??= place;
    if (kmBetween(turnedAt, place) >= .006) {
      heading = (Geolocator.bearingBetween(turnedAt.latitude,
                  turnedAt.longitude, place.latitude, place.longitude) +
              360) %
          360;
      _turnedAt = place;
    }

    donor = place;
    final LatLng? end = hospital;
    if (end != null) {
      distanceInKm = kmBetween(place, end);
      final bool onRoad = _drawWay();
      final DateTime? loadedAt = _loadedAt;
      // Google counts every request, so only when the way may be another one
      if (loadedAt == null ||
          DateTime.now().difference(loadedAt).inSeconds >=
              (onRoad ? 120 : 15)) {
        _loadRoad();
      }
    }
    update();
  }

  Future<void> _loadRoad() =>
      _loading ??= _fetchRoad().whenComplete(() => _loading = null);

  Future<void> _fetchRoad() async {
    final LatLng? from = donor;
    final LatLng? to = hospital;
    if (from == null || to == null) return;
    _loadedAt = DateTime.now();
    final Road? road = await findRoad(from, to);
    if (road == null || road.points.length < 2 || isClosed) return;
    _road = road;
    // The donor may be further by now
    if (!_drawWay()) {
      route = road.points;
      isRoad = true;
      _setTime(road.seconds);
    }
    update();
  }

  /// False when the donor is not on a known road.
  bool _drawWay() {
    final Road? road = _road;
    final List<LatLng>? rest =
        road == null ? null : restOfRoad(road.points, donor!);
    if (road == null || rest == null) {
      // The old road stays until the new one is there
      if (!isRoad) route = [donor!, hospital!];
      return false;
    }
    route = rest;
    isRoad = true;
    _setTime(road.km == 0
        ? 0
        : (road.seconds * (lengthInKm(rest) / road.km).clamp(0, 1)).round());
    return true;
  }

  void _setTime(int total) {
    hours = total ~/ 3600;
    minutes = (total % 3600) ~/ 60;
    seconds = total % 60;
  }
}
