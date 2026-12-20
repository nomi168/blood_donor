import 'package:blood_donor/common/ui/ui.dart';
import 'dart:async';
import 'dart:convert';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/domain/repository_post_request.dart';
import 'package:blood_donor/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;
import 'dart:ui' as ui;
import 'dart:typed_data';

class MapRequestController extends GetxController {
  final RepositoryPostRequest _postRequest;
  final Map<String, dynamic> payload;
  final Completer<GoogleMapController> controller;
  final List<UserModel> userList;
  final List<UserLocationModel> locationList;
  final List<Map<String, dynamic>> imageList;
  MapRequestController(
      {required this.payload,
      required this.controller,
      required this.userList,
      required this.locationList,
      required this.imageList,
      RepositoryPostRequest? postRequest})
      : _postRequest = postRequest ?? RepositoryPostRequest();
  Completer<GoogleMapController> controller1 = Completer<GoogleMapController>();
  List<Map<String, double>> receiverLocations = [];
  List<String> nearbyDonors = [];
  Set<Marker> markers = {};
  bool isSearching = true;
  bool _isPosting = false;

  @override
  void onInit() {
    super.onInit();

    // Reset the internal controller if it was completed
    if (controller1.isCompleted) {
      controller1 = Completer<GoogleMapController>();
    }

    // If the external controller is completed, use its valu
    if (controller.isCompleted) {
      controller.future.then((ctrl) {
        if (!controller1.isCompleted) {
          controller1.complete(ctrl);
        }
      });
    }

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
    try {
      showLoader('Please wait...');

      if (locationList.isEmpty) {
        logError('No donors found.');
        return;
      }

      final extraLocation = payload['location'];
      final takerLocation = (await locationFromAddress(extraLocation)).first;

      final Set<Marker> newMarkers = {};
      final List<Map<String, double>> receiverLocs = [];
      final List<String> receiverIds = [];
      final List<String> nearbyDonorLogLines = [];

      final futures = locationList.map((donor) async {
        try {
          final address = donor.userLcoation.toString().trim();
          if (address.isEmpty) {
            logError('❌ Skipping donor with empty location.');
            return;
          }

          final locations = await locationFromAddress(address);
          if (locations.isEmpty) {
            logError('❌ No results for location: $address');
            return;
          }

          final loc = locations.first;
          final distanceInMeters = Geolocator.distanceBetween(
            takerLocation.latitude,
            takerLocation.longitude,
            loc.latitude,
            loc.longitude,
          );
          final distanceInKm = distanceInMeters / 1000;
          newMarkers.add(Marker(
            markerId: MarkerId(address),
            position: LatLng(loc.latitude, loc.longitude),
            infoWindow: InfoWindow(title: address),
          ));
          // final imageUrl = getUserImage(donor.userId);
          // final BitmapDescriptor markerIcon = imageUrl != null
          //     ? await getCircularMarker(imageUrl, size: 120) 
          //     : BitmapDescriptor.defaultMarker;
          // final BitmapDescriptor markerIcon = Lottie.asset(
          //   "assets/lottie/blood_icon_1.json",
          //   width: 80,
          //   height: 80,
          //   repeat: true,
          // );

          // newMarkers.add(Marker(
          //     markerId: MarkerId(donor.userId),
          //     position: LatLng(loc.latitude, loc.longitude),
          //     icon: icon,
          //     infoWindow: InfoWindow(
          //       title: 'Donor',
          //       snippet: address,
          //     )));

          if (distanceInKm <= 5) {
            receiverIds.add(donor.userId);
            receiverLocs
                .add({'latitude': loc.latitude, 'longitude': loc.longitude});
            nearbyDonors.add(address);

            nearbyDonorLogLines.add(
              'Donor ID: ${donor.userId}, Location: $address, Distance: ${distanceInKm.toStringAsFixed(2)} km',
            );
          }
        } catch (e) {
          logError('❌ Error processing ${donor.userId}: $e');
        }
      }).toList();

      await Future.wait(futures);

      final receiverLoc =
          LatLng(takerLocation.latitude, takerLocation.longitude);
      newMarkers.add(Marker(
        markerId: MarkerId(extraLocation),
        position: receiverLoc,
        infoWindow: InfoWindow(title: extraLocation),
      ));
      receiverLocs.add({
        'latitude': receiverLoc.latitude,
        'longitude': receiverLoc.longitude,
      });

      // Move camera
      final GoogleMapController controllers = await controller1.future;
      await controllers
          .animateCamera(CameraUpdate.newLatLngZoom(receiverLoc, 10.0));

      receiverLocations = receiverLocs;
      markers = newMarkers;
      update();

      logSuccess('Nearby donors saved to file.');
    } catch (e) {
      logError('Error in donorOnMap(): $e');
    } finally {
      isSearching = false;
      update();
      await EasyLoading.dismiss();
    }
  }

  Future<BitmapDescriptor> getCircularMarker(String imageUrl,
      {int size = 120}) async {
    // Load network image
    final ByteData imageData =
        await NetworkAssetBundle(Uri.parse(imageUrl)).load(imageUrl);
    final Uint8List bytes = imageData.buffer.asUint8List();

    // Decode image
    final ui.Codec codec =
        await ui.instantiateImageCodec(bytes, targetWidth: size);
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ui.Image image = fi.image;

    // Create canvas to draw circular image
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint();

    final double radius = size / 2;

    // Draw circle
    canvas.drawCircle(
      Offset(radius, radius),
      radius,
      Paint()..color = Colors.white,
    );

    // Clip to circle
    final Path path = Path()
      ..addOval(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()));
    canvas.clipPath(path);

    // Draw image inside circle
    paint.isAntiAlias = true;
    canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        paint);

    // Optional: draw border
    paint
      ..color = AppColors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(Offset(radius, radius), radius - 3, paint);

    final ui.Image finalImage =
        await pictureRecorder.endRecording().toImage(size, size);
    final ByteData? byteData =
        await finalImage.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  String? getUserImage(String userId) {
    try {
      return imageList.firstWhere((e) => e['user_id'] == userId)['image'];
    } catch (e) {
      return null;
    }
  }

  // Future<void> getDonorLocation10KM() async {
  //   try {
  //     showLoader("please wait...");
  //     showLoader("please wait...");

  //     // Fetch all donor locations at once
  //     final donorSnapshot =
  //         await FirebaseFirestore.instance.collection('donor_location').get();

  //     if (donorSnapshot.docs.isEmpty) {
  //       logError('No donors found.');
  //       return;
  //     }

  //     final List<String> nearbyDonors = [];
  //     final List<Map<String, double>> receiverLocs = [];
  //     final List<Future<void>> locationFutures = [];

  //     // Process taker location first
  //     final takerAddress = payload['location'];
  //     final takerLocation = (await locationFromAddress(takerAddress)).first;
  //     final takerLat = takerLocation.latitude;
  //     final takerLng = takerLocation.longitude;

  //     receiverLocs.add({'latitude': takerLat, 'longitude': takerLng});

  //     // Move map camera to taker
  //     final controller1 = await controller.future;
  //     controller1.animateCamera(
  //         CameraUpdate.newLatLngZoom(LatLng(takerLat, takerLng), 10.0));

  //     // Process donor locations in parallel using Futures
  //     for (var doc in donorSnapshot.docs) {
  //       final donorAddress = doc['donor_location'];

  //       locationFutures.add(() async {
  //         try {
  //           final donorLocList = await locationFromAddress(donorAddress);
  //           if (donorLocList.isNotEmpty) {
  //             final donorLoc = donorLocList.first;
  //             final distanceInMeters = Geolocator.distanceBetween(
  //                 takerLat, takerLng, donorLoc.latitude, donorLoc.longitude);

  //             if ((distanceInMeters / 1000) <= 10) {
  //               receiverLocs.add({
  //                 'latitude': donorLoc.latitude,
  //                 'longitude': donorLoc.longitude
  //               });
  //               nearbyDonors.add(donorAddress);
  //             }
  //           }
  //         } catch (e) {
  //           logError("Geocoding failed for: $donorAddress → $e");
  //         }
  //       }());
  //     }

  //     Future.wait(locationFutures); // Wait for all geocoding in parallel

  //     receiverLocations = receiverLocs;
  //     update();

  //     logSuccess('Nearby donors located and ready.');
  //     await EasyLoading.dismiss();
  //     await sendNotificationsToNearbyDonors(nearbyDonors);
  //   } catch (e) {
  //     logError('Error: $e');
  //   } finally {}
  // }
  Future<void> getNearDonoesByLocations(int distance, int number) async {
    final List<String> foundDonors = [];

    try {
      showLoader("please wait...");

      final List<Map<String, double>> receiverLocs = [];
      final Location takerLocation =
          (await locationFromAddress(payload['location'])).first;

      for (var doc in locationList) {
        final String donorLocation = doc.userLcoation.trim();
        if (donorLocation.isEmpty) continue;

        // One address that can't be found must not stop the whole search
        try {
          final List<Location> locations =
              await locationFromAddress(donorLocation);
          if (locations.isEmpty) continue;
          final Location loc = locations.first;

          final double distanceInKm = Geolocator.distanceBetween(
                  takerLocation.latitude,
                  takerLocation.longitude,
                  loc.latitude,
                  loc.longitude) /
              1000;

          if (distanceInKm <= distance) {
            receiverLocs
                .add({'latitude': loc.latitude, 'longitude': loc.longitude});
            foundDonors.add(donorLocation);
          }
        } catch (e) {
          logError('Skipping donor ${doc.userId}: $e');
        }
      }

      receiverLocs.add({
        'latitude': takerLocation.latitude,
        'longitude': takerLocation.longitude
      });

      receiverLocations = receiverLocs;
      nearbyDonors = foundDonors;
      markers = {};
      update();

      if (controller1.isCompleted) {
        final GoogleMapController map = await controller1.future;
        map.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(takerLocation.latitude, takerLocation.longitude),
            10.0, // Adjust zoom level as needed
          ),
        );
      }
    } catch (e) {
      logError('Error: $e');
      AppSnack.error("Could not search for nearby donors. You can still post the request.");
    } finally {
      await EasyLoading.dismiss();
    }

    await sendNotificationsToNearbyDonors(foundDonors);
  }

  Future<void> getDonorLocation10KM() async {
    try {
      showLoader("please wait...");
      showLoader("please wait...");

      if (locationList.isNotEmpty) {
        List<String> receiverIds = [];
        List<Map<String, double>> receiverLocs = [];
        Set<Marker> newMarkers = {};

        // Get taker location from the widget
        List<String> extraLocations = [payload['location']];
        Location takerLocation =
            (await locationFromAddress(payload['location'])).first;

        // Iterate over each donor document
        for (var doc in locationList) {
          String donorLocation = doc.userLcoation;

          // Convert donorLocation to latitude and longitude
          List<Location> locations = await locationFromAddress(donorLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;

            double distanceInMeters = Geolocator.distanceBetween(
                takerLocation.latitude,
                takerLocation.longitude,
                loc.latitude,
                loc.longitude);

            double distanceInKm = distanceInMeters / 1000;

            // Check if the distance is within 5 km
            if (distanceInKm <= 10) {
              receiverIds.add(donorLocation);
              receiverLocs
                  .add({'latitude': loc.latitude, 'longitude': loc.longitude});

              // Add to nearby donors list for notification
              nearbyDonors.add(donorLocation);
            }
          }
        }

        // Process the extra locations (taker location)
        for (String extraLocation in extraLocations) {
          List<Location> locations = await locationFromAddress(extraLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;
            receiverLocs
                .add({'latitude': loc.latitude, 'longitude': loc.longitude});

            // Add marker for taker location
            // newMarkers.add(Marker(
            //   markerId: MarkerId(extraLocation),
            //   position: LatLng(loc.latitude, loc.longitude),
            //   infoWindow: InfoWindow(title: extraLocation),
            // ));

            // Animate camera to the taker location
            final GoogleMapController controller1 = await controller.future;
            controller1.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(loc.latitude, loc.longitude),
                10.0, // Adjust zoom level as needed
              ),
            );
          }
        }

        receiverIds = receiverIds;
        receiverLocations = receiverLocs;
        markers = newMarkers;
        update();

        logSuccess('Nearby donors saved to file.');
        await sendNotificationsToNearbyDonors(nearbyDonors);
      } else {
        logError('No donors found.');
      }
    } catch (e) {
      logError('Error: $e');
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> getDonorLocation15KM() async {
    try {
      showLoader("please wait...");
      showLoader("please wait...");

      if (locationList.isNotEmpty) {
        List<String> receiverIds = [];
        List<Map<String, double>> receiverLocs = [];
        Set<Marker> newMarkers = {};

        // Get taker location from the widget
        List<String> extraLocations = [payload['location']];
        Location takerLocation =
            (await locationFromAddress(payload['location'])).first;

        for (var doc in locationList) {
          String donorLocation = doc.userLcoation;

          // Convert donorLocation to latitude and longitude
          List<Location> locations = await locationFromAddress(donorLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;

            // Add marker for donor location
            newMarkers.add(Marker(
              markerId: MarkerId(donorLocation),
              position: LatLng(loc.latitude, loc.longitude),
              infoWindow: InfoWindow(title: donorLocation),
            ));

            // Calculate distance between taker location and donor location
            double distanceInMeters = Geolocator.distanceBetween(
                takerLocation.latitude,
                takerLocation.longitude,
                loc.latitude,
                loc.longitude);

            double distanceInKm = distanceInMeters / 1000;

            // Check if the distance is within 5 km
            if (distanceInKm <= 15) {
              receiverIds.add(donorLocation);
              receiverLocs
                  .add({'latitude': loc.latitude, 'longitude': loc.longitude});

              // Add to nearby donors list for notification
              nearbyDonors.add(donorLocation);
            }
          }
        }

        // Process the extra locations (taker location)
        for (String extraLocation in extraLocations) {
          List<Location> locations = await locationFromAddress(extraLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;
            receiverLocs
                .add({'latitude': loc.latitude, 'longitude': loc.longitude});

            newMarkers.add(Marker(
              markerId: MarkerId(extraLocation),
              position: LatLng(loc.latitude, loc.longitude),
              infoWindow: InfoWindow(title: extraLocation),
            ));

            // Animate camera to the taker location
            final GoogleMapController controller1 = await controller.future;
            controller1.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(loc.latitude, loc.longitude),
                10.0, // Adjust zoom level as needed
              ),
            );
          }
        }

        receiverIds = receiverIds;
        receiverLocations = receiverLocs;
        markers = newMarkers;
        update();

        logSuccess('Nearby donors saved to file.');
        await sendNotificationsToNearbyDonors(nearbyDonors);
      } else {
        logError('No donors found.');
      }
    } catch (e) {
      logError('Error: $e');
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> getDonorLocation20KM() async {
    try {
      showLoader("Please Wait!");
      showLoader("please wait...");

      if (locationList.isNotEmpty) {
        List<String> receiverIds = [];
        List<Map<String, double>> receiverLocs = [];
        Set<Marker> newMarkers = {};

        // Get taker location from the widget
        List<String> extraLocations = [payload['location']];
        Location takerLocation =
            (await locationFromAddress(payload['location'])).first;

        // Iterate over each donor document
        for (var doc in locationList) {
          String donorLocation = doc.userLcoation;

          // Convert donorLocation to latitude and longitude
          List<Location> locations = await locationFromAddress(donorLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;

            // Add marker for donor location
            newMarkers.add(Marker(
              markerId: MarkerId(donorLocation),
              position: LatLng(loc.latitude, loc.longitude),
              infoWindow: InfoWindow(title: donorLocation),
            ));

            // Calculate distance between taker location and donor location
            double distanceInMeters = Geolocator.distanceBetween(
                takerLocation.latitude,
                takerLocation.longitude,
                loc.latitude,
                loc.longitude);

            double distanceInKm = distanceInMeters / 1000;

            // Check if the distance is within 5 km
            if (distanceInKm <= 20) {
              receiverIds.add(donorLocation);
              receiverLocs
                  .add({'latitude': loc.latitude, 'longitude': loc.longitude});

              // Add to nearby donors list for notification
              nearbyDonors.add(donorLocation);

              // Add donor details to the file
            }
          }
        }

        // Process the extra locations (taker location)
        for (String extraLocation in extraLocations) {
          List<Location> locations = await locationFromAddress(extraLocation);
          if (locations.isNotEmpty) {
            Location loc = locations.first;
            receiverLocs
                .add({'latitude': loc.latitude, 'longitude': loc.longitude});

            // Add marker for taker location
            newMarkers.add(Marker(
              markerId: MarkerId(extraLocation),
              position: LatLng(loc.latitude, loc.longitude),
              infoWindow: InfoWindow(title: extraLocation),
            ));

            // Animate camera to the taker location
            final GoogleMapController controller1 = await controller.future;
            controller1.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(loc.latitude, loc.longitude),
                10.0, // Adjust zoom level as needed
              ),
            );
          }
        }

        receiverIds = receiverIds;
        receiverLocations = receiverLocs;
        markers = newMarkers;
        update();

        logSuccess('Nearby donors saved to file.');
        await sendNotificationsToNearbyDonors(nearbyDonors);
      } else {
        logError('No donors found.');
      }
    } catch (e) {
      logError('Error: $e');
    } finally {
      await EasyLoading.dismiss();
    }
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

    http.Client? client;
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

      const String projectId = 'blood-app-8f4c2';
      final String jsonString =
          await rootBundle.loadString('images/json/key1.json');
      client = await auth.clientViaServiceAccount(
          auth.ServiceAccountCredentials.fromJson(jsonString),
          ['https://www.googleapis.com/auth/firebase.messaging']);

      for (final user in recipients) {
        try {
          final response = await client.post(
            Uri.parse(
                'https://fcm.googleapis.com/v1/projects/$projectId/messages:send'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(_donorMessage(user.deviceToken)),
          );

          if (response.statusCode == 200) {
            logSuccess('Notification sent successfully to user: ${user.id}');
          } else {
            logError(
                'Failed to send notification to user: ${user.id} Status code: ${response.statusCode}');
            logError('Response body: ${response.body}');
          }
        } catch (e) {
          logError('Error sending notification to user ${user.id}: $e');
        }
      }
    } catch (e) {
      logError('Error sending notification: $e');
    } finally {
      client?.close();
    }
  }

  Map<String, dynamic> _donorMessage(String deviceToken) {
    final String body =
        'You have a new blood request from ${payload['name']} for blood ${payload['blood']}.';

    // FCM v1 rejects the whole message if it has a field it doesn't know, so
    // sound and priority have to sit exactly where they are here.
    return {
      'message': {
        'token': deviceToken,
        'notification': {'title': 'Blood Request', 'body': body},
        'android': {
          'priority': 'HIGH',
          'notification': {
            'sound': 'custom_sound',
            'default_vibrate_timings': true,
            'icon': 'ic_blood_request',
            'color': '#DE0A1E',
          },
        },
        'apns': {
          'payload': {
            'aps': {
              'sound': 'custom_sound.wav',
              'alert': {'title': 'Blood Request', 'body': body},
            }
          }
        },
        'data': {'type': 'request_notification', 'id': 'Nomi12345'}
      }
    };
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
