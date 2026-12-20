import 'dart:math' as math;

import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

typedef DonorAddress = ({String address, String group});
typedef DonorSpot = ({LatLng place, String group});

/// Finds the donors on the map, a few at a time: the phone refuses hundreds of
/// addresses at once. [onFound] gets every group of donors as soon as it is
/// known, until [isStopped].
Future<void> findSpots(
    List<DonorAddress> donors, void Function(List<DonorSpot>) onFound,
    {required bool Function() isStopped}) async {
  const int atOnce = 8;
  for (int i = 0; i < donors.length; i += atOnce) {
    if (isStopped()) return;
    final List<DonorSpot?> found = await Future.wait(donors
        .sublist(i, math.min(i + atOnce, donors.length))
        .map((donor) async {
      try {
        final LatLng? place = await findPlace(donor.address);
        return place == null ? null : (place: place, group: donor.group);
      } catch (e) {
        logError('Skipping the address of a donor: ${e.runtimeType}');
        return null;
      }
    }));
    if (isStopped()) return;
    onFound(found.nonNulls.toList());
  }
}
