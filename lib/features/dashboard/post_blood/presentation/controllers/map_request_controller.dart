import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/features/dashboard/widgets/app_map.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/common/ui/ui.dart';
import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/domain/repository_post_request.dart';
import 'package:blood_donor/main.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/donor_spots.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapRequestController extends GetxController {
  final RepositoryPostRequest _postRequest;
  final Map<String, dynamic> payload;
  final List<UserModel> userList;
  final List<UserLocationModel> locationList;
  final List<Map<String, dynamic>> imageList;
  MapRequestController(
      {required this.payload,
      required this.userList,
      required this.locationList,
      required this.imageList,
      this.otherDonors = const [],
      RepositoryPostRequest? postRequest})
      : _postRequest = postRequest ?? RepositoryPostRequest();
  List<String> nearbyDonors = [];

  LatLng? hospital;
  List<DonorPlace> donorPlaces = [];

  /// Donors with another blood group: on the map, but they are not asked.
  final List<DonorAddress> otherDonors;
  final List<DonorPlace> _others = [];
  int radiusInKm = 5;
  String? mapProblem;
  bool isSearching = true;
  bool _isPosting = false;

  @override
  void onInit() {
    super.onInit();

    // Load donors on the map
    donorOnMap();
  }

  Future<void> justPostRequest() => _submitRequest(const []);

  /// Saves the request first and only then notifies donors, so a notification
  /// problem can never stop the request from being posted.
  Future<void> _submitRequest(List<String> nearbyLocations) async {
    if (_isPosting) return;
    _isPosting = true;

    final bool posted = await postBloodRequest(payload);
    if (!posted) {
      _isPosting = false;
      return;
    }

    _showDonatePopup();
    await _notifyDonors(nearbyLocations);
  }

  // Future<void> donorOnMap() async {
  //   try {
  //     // Fetch all donor locations from Firestore
  //     QuerySnapshot donorSnapshot =
  //         await FirebaseFirestore.instance.collection('donor_location').get();

  //     if (donorSnapshot.docs.isNotEmpty) {
  //       List<String> receiverIds = [];
  //       List<Map<String, double>> receiverLocs = [];
  //       Set<Marker> newMarkers = {};

  //       // Get taker location from the widget
  //       List<String> extraLocations = [payload['location']];
  //       Location takerLocation =
  //           (await locationFromAddress(payload['location'])).first;

  //       // Get the file path for saving the data
  //       Directory directory = await getApplicationDocumentsDirectory();
  //       File donorFile = File('${directory.path}/nearby_donors.txt');

  //       // Ensure file exists
  //       if (!await donorFile.exists()) {
  //         await donorFile.create();
  //       }

  //       // Iterate over each donor document
  //       for (var doc in donorSnapshot.docs) {
  //         String donorLocation = doc['donor_location'];
  //         String donorId =
  //             doc['user_id']; // Assuming you have donor_id or some identifier

  //         // Convert donorLocation to latitude and longitude
  //         List<Location> locations = await locationFromAddress(donorLocation);
  //         if (locations.isNotEmpty) {
  //           Location loc = locations.first;

  //           // Add marker for donor location
  //           newMarkers.add(Marker(
  //             markerId: MarkerId(donorLocation),
  //             position: LatLng(loc.latitude, loc.longitude),
  //             infoWindow: InfoWindow(title: donorLocation),
  //           ));

  //           // Calculate distance between taker location and donor location
  //           double distanceInMeters = Geolocator.distanceBetween(
  //               takerLocation.latitude,
  //               takerLocation.longitude,
  //               loc.latitude,
  //               loc.longitude);

  //           double distanceInKm = distanceInMeters / 1000;

  //           // Check if the distance is within 5 km
  //           if (distanceInKm <= 5) {
  //             receiverIds.add(donorLocation);
  //             receiverLocs
  //                 .add({'latitude': loc.latitude, 'longitude': loc.longitude});

  //             // Add to nearby donors list for notification
  //             nearbyDonors.add(donorLocation);

  //             // Add donor details to the file
  //             await donorFile.writeAsString(
  //               'Donor ID: $donorId, Location: $donorLocation, Distance: ${distanceInKm.toStringAsFixed(2)} km\n',
  //               mode: FileMode.append,
  //             );
  //           }
  //         }
  //       }

  //       for (String extraLocation in extraLocations) {
  //         List<Location> locations = await locationFromAddress(extraLocation);
  //         if (locations.isNotEmpty) {
  //           Location loc = locations.first;
  //           receiverLocs
  //               .add({'latitude': loc.latitude, 'longitude': loc.longitude});

  //           // Add marker for taker location
  //           newMarkers.add(Marker(
  //             markerId: MarkerId(extraLocation),
  //             position: LatLng(loc.latitude, loc.longitude),
  //             infoWindow: InfoWindow(title: extraLocation),
  //           ));

  //           // Animate camera to the taker location
  //           final GoogleMapController controllers = await controller.future;
  //           controllers.animateCamera(
  //             CameraUpdate.newLatLngZoom(
  //               LatLng(loc.latitude, loc.longitude),
  //               10.0, // Adjust zoom level as needed
  //             ),
  //           );
  //         }
  //       }

  //       receiverIds = receiverIds;
  //       receiverLocations = receiverLocs;
  //       markers = newMarkers;
  //       update();

  //       logSuccess('Nearby donors saved to file.');
  //     } else {
  //       logError('No donors found.');
  //     }
  //   } catch (e) {
  //     logError(e.toString());
  //   }
  // }
  // Future<void> donorOnMap() async {
  //   try {
  //     showLoader('please wait...');
  //     final donorSnapshot =
  //         await FirebaseFirestore.instance.collection('donor_location').get();

  //     if (donorSnapshot.docs.isEmpty) {
  //       logError('No donors found.');
  //       return;
  //     }

  //     final extraLocation = payload['location'];
  //     final List<Map<String, double>> receiverLocs = [];
  //     final Set<Marker> newMarkers = {};
  //     final List<String> receiverIds = [];

  //     final takerLocation = (await locationFromAddress(extraLocation)).first;
  //     final directory = await getApplicationDocumentsDirectory();
  //     final donorFile = File('${directory.path}/nearby_donors.txt');

  //     if (!await donorFile.exists()) await donorFile.create();

  //     // Convert all donors to futures and process in parallel
  //     final futures = donorSnapshot.docs.map((doc) async {
  //       final donorLocation = doc['donor_location'];
  //       final donorId = doc['user_id'];

  //       try {
  //         final locations = await locationFromAddress(donorLocation);
  //         if (locations.isEmpty) return;

  //         final loc = locations.first;
  //         final distanceInMeters = Geolocator.distanceBetween(
  //             takerLocation.latitude,
  //             takerLocation.longitude,
  //             loc.latitude,
  //             loc.longitude);
  //         final distanceInKm = distanceInMeters / 1000;

  //         // Add marker regardless of distance
  //         newMarkers.add(Marker(
  //           markerId: MarkerId(donorLocation),
  //           position: LatLng(loc.latitude, loc.longitude),
  //           infoWindow: InfoWindow(title: donorLocation),
  //         ));

  //         if (distanceInKm <= 5) {
  //           receiverIds.add(donorLocation);
  //           receiverLocs
  //               .add({'latitude': loc.latitude, 'longitude': loc.longitude});
  //           nearbyDonors.add(donorLocation);

  //           await donorFile.writeAsString(
  //             'Donor ID: $donorId, Location: $donorLocation, Distance: ${distanceInKm.toStringAsFixed(2)} km\n',
  //             mode: FileMode.append,
  //           );
  //         }
  //       } catch (e) {
  //         logError(
  //             'Failed to process donor location: $donorLocation | Error: $e');
  //       }
  //     });

  //     await Future.wait(futures); // Run all donor processing in parallel

  //     // Process receiver (taker) location
  //     final receiverLoc =
  //         LatLng(takerLocation.latitude, takerLocation.longitude);
  //     receiverLocs.add({
  //       'latitude': receiverLoc.latitude,
  //       'longitude': receiverLoc.longitude
  //     });
  //     newMarkers.add(Marker(
  //       markerId: MarkerId(extraLocation),
  //       position: receiverLoc,
  //       infoWindow: InfoWindow(title: extraLocation),
  //     ));

  //     // Animate map to taker location
  //     final GoogleMapController controllers = await controller.future;
  //     await controllers
  //         .animateCamera(CameraUpdate.newLatLngZoom(receiverLoc, 10.0));

  //     // Update state
  //     receiverLocations = receiverLocs;
  //     markers = newMarkers;
  //     update();

  //     logSuccess('Nearby donors saved to file.');
  //   } catch (e) {
  //     logError('Error in donorOnMap(): $e');
  //   } finally {
  //     await EasyLoading.dismiss();
  //   }
  // }

  Future<void> donorOnMap() async {
    isSearching = true;
    mapProblem = null;
    update();
    nearbyDonors = await _findDonors(radiusInKm);
    isSearching = false;
    if (!isClosed) update();
    if (_others.isEmpty) await _showOthers();
  }

  Future<void> _showOthers() => findSpots(otherDonors, (found) {
        final List<DonorPlace> places = [
          for (final DonorSpot it in found)
            (place: it.place, near: false, group: it.group)
        ];
        _others.addAll(places);
        donorPlaces = [...donorPlaces, ...places];
        update();
      }, isStopped: () => isClosed);

  /// Puts the hospital and the donors on the map, and returns the addresses of
  /// those within [km] of the hospital.
  Future<List<String>> _findDonors(int km) async {
    radiusInKm = km;
    try {
      final LatLng? center =
          hospital ??= await findPlace(payload['location'] ?? '');
      if (center == null) {
        mapProblem = 'This address is not on the map.';
        return [];
      }
      update();

      final List<String> found = [];
      final List<DonorPlace> places = [];
      await Future.wait(locationList.map((donor) async {
        final String address = donor.userLcoation.trim();
        // One address that can't be found must not stop the whole search
        try {
          final LatLng? place = await findPlace(address);
          if (place == null) return;
          final bool near = kmBetween(center, place) <= km;
          places.add((place: place, near: near, group: payload['blood'] ?? ''));
          if (near) found.add(address);
        } catch (e) {
          logError('Skipping donor ${donor.userId}: $e');
        }
      }));
      donorPlaces = [...places, ..._others];
      return found;
    } catch (e) {
      logError('Error looking for donors: $e');
      mapProblem = 'Donors could not be looked for. Check your internet.';
      return [];
    }
  }

  Future<void> getNearDonoesByLocations(int distance, int number) async {
    showLoader("please wait...");
    mapProblem = null;
    final List<String> foundDonors = await _findDonors(distance);
    await EasyLoading.dismiss();
    if (mapProblem != null) {
      AppSnack.error(
          "Could not search for nearby donors. You can still post the request.");
    }
    nearbyDonors = foundDonors;
    update();

    await sendNotificationsToNearbyDonors(foundDonors);
  }

  Future<void> sendNotificationsToNearbyDonors(
      List<String> nearbyLocations) async {
    try {
      // showLoader("please wait...");
      if (nearbyLocations.isEmpty) {
        final int? distance = await showModalBottomSheet<int>(
          context: navigatorKey.currentContext!,
          isScrollControlled: true,
          builder: (_) => const _SearchFurtherSheet(),
        );
        if (distance == null) return;
        if (distance == 0) {
          await justPostRequest();
        } else {
          await getNearDonoesByLocations(distance, distance ~/ 5 - 1);
        }
      } else {
        await _submitRequest(nearbyLocations);
      }
    } catch (e) {
      logError('Error posting request: $e');
    } finally {
      await EasyLoading.dismiss();
    }
  }

  /// Best effort: a failure here is only logged, the request is already saved.
  Future<void> _notifyDonors(List<String> nearbyLocations) async {
    if (nearbyLocations.isEmpty) return;

    try {
      final Set<String> addresses =
          nearbyLocations.map((address) => address.trim()).toSet();
      final Set<String> donorIds = locationList
          .where((donor) => addresses.contains(donor.userLcoation.trim()))
          .map((donor) => donor.userId)
          .toSet();
      final String currentUserId = UserController.to.userModel!.id;
      final recipients = userList.where(
          (user) => donorIds.contains(user.id) && user.id != currentUserId);
      if (recipients.isEmpty) return;

      int told = 0;
      for (final user in recipients) {
        if (await Push.send(
            userId: user.id,
            token: user.deviceToken,
            alerts: user.alerts,
            title: 'Blood Request',
            body:
                'You have a new blood request from ${payload['name']} for blood ${payload['blood']}.')) {
          told++;
        }
      }
      logSuccess('$told of ${recipients.length} donors were told');
    } catch (e) {
      logError('Error sending notification: $e');
    }
  }

  Future<bool> postBloodRequest(Map<String, dynamic> payload) async {
    try {
      showLoader('adding request...');

      return await _postRequest.postBloodRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while post blood requst!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  void _showDonatePopup() {
    showDialog(
      context: navigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (_) => DonationNoteDialog(
        title: 'Blood is Successfully Requested',
        message: 'You will be told as soon as a donor accepts.',
        continueLabel: 'Go to home',
        onContinue: () => Get.offAll(() => Dashboard()),
      ),
    );
  }
}

/// Offered when nobody is close. Pops the distance in km, or 0 to just post.
class _SearchFurtherSheet extends StatelessWidget {
  const _SearchFurtherSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('No donors found nearby', style: AppText.title),
            const SizedBox(height: 6),
            Text('How far should we look?',
                style: AppText.body.copyWith(color: AppColors.inkSoft)),
            const SizedBox(height: 20),
            Row(children: [
              for (final int distance in const [10, 15, 20]) ...[
                if (distance > 10) const SizedBox(width: 10),
                Expanded(
                  child: ChoiceTile('$distance km',
                      height: 64,
                      selected: false,
                      onTap: () => Navigator.pop(context, distance)),
                ),
              ],
            ]),
            const SizedBox(height: 16),
            AppButton('Just post it',
                style: AppButtonStyle.outline,
                onPressed: () => Navigator.pop(context, 0)),
          ],
        ),
      ),
    );
  }
}
