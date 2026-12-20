import 'package:blood_donor/core/theme/app_theme.dart';
import 'dart:async';
import 'dart:convert';

import 'package:blood_donor/core/temp_data/custom_map_design.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class DonorFeedbackController extends GetxController {
  final DonateAcceptModel payload;
  final Completer<GoogleMapController> mapController;
  DonorFeedbackController({required this.payload, required this.mapController});
  final HomeRepository _homeRepository = HomeRepository();
  Completer<GoogleMapController> controllers = Completer<GoogleMapController>();

  CameraPosition kGooglePlex = CameraPosition(
    target: LatLng(0, 0),
    zoom: 10.0,
  );

  Set<Circle> circles = {};
  Set<Polyline> polylines = {};
  TextEditingController fromController = TextEditingController();
  TextEditingController toController = TextEditingController();
  TextEditingController review = TextEditingController();

  bool isLightMode = false;
  int selectedRating = -1;
  double? takerRating;

  int hours = 0;
  int minutes = 0;
  int seconds = 0;
  double distanceInKm = 0.0;

  @override
  void onInit() {
    super.onInit();
    if (!mapController.isCompleted) {
      controllers = mapController;
    } else {
      controllers = Completer<GoogleMapController>();
    }

    toController.text = payload.location;
    _getCurrentLocation();
    getRating();
  }

  Future<void> getRating() async {
    takerRating = 0.0;
    takerRating = await getDonorRating(payload.donorEmail);
    if (takerRating == null) {
      takerRating = 0.0;
    }
    update();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final GoogleMapController controller = await controllers.future;

      circles.clear();
      circles.add(Circle(
        circleId: const CircleId('CurrentLocationCircle'),
        center: LatLng(position.latitude, position.longitude),
        radius: 120.0,
        fillColor: AppColors.ink.withValues(alpha: 0.3),
        strokeColor: AppColors.ink,
        strokeWidth: 10,
      ));

      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          9.6,
        ),
      );

      fromController.text =
          "${position.latitude.toString()}, ${position.longitude.toString()}";
      update();
      await showPathOnMap(payload.location);
    } catch (e) {
      // ignore: avoid_print
      logError("Error: $e");
    }
  }

  Future<void> goToCurrentLocation() async {
    _getCurrentLocation();
  }

  Future<void> showPathOnMap(String location) async {
    try {
      String from = fromController.text;
      String to = location;

      // Fetch locations for 'from' and 'to'
      List<Location> fromLocations = await locationFromAddress(from);
      List<Location> toLocations = await locationFromAddress(to);

      if (fromLocations.isNotEmpty && toLocations.isNotEmpty) {
        Location fromLocation = fromLocations.first;

        // Allow user to choose the correct destination from multiple results
        Location? toLocation = await _chooseLocation(toLocations);

        if (toLocation != null) {
          final GoogleMapController controller = await controllers.future;

          LatLng fromLatLng =
              LatLng(fromLocation.latitude, fromLocation.longitude);
          LatLng toLatLng = LatLng(toLocation.latitude, toLocation.longitude);

          // Fetch the directions from Google Directions API
          String url =
              "https://maps.googleapis.com/maps/api/directions/json?origin=${fromLocation.latitude},${fromLocation.longitude}&destination=${toLocation.latitude},${toLocation.longitude}&key=AIzaSyAn6fh8krl1H-wflk6gHJ2aWoFEGAuaseI";

          var response = await http.get(Uri.parse(url));
          Map<String, dynamic> data = jsonDecode(response.body);

          if (data['routes'] != null && data['routes'].isNotEmpty) {
            var route = data['routes'][0];
            var points = route['overview_polyline']['points'];
            var durationInSeconds =
                route['legs'][0]['duration']['value']; // in seconds
            // String durationText =
            //     route['legs'][0]['duration']['text']; // Readable format

            // Convert duration into hours, minutes, and seconds
            hours = 0;
            minutes = 0;
            seconds = 0;
            hours = durationInSeconds ~/ 3600;
            minutes = (durationInSeconds % 3600) ~/ 60;
            seconds = durationInSeconds % 60;

            List<LatLng> polylineCoordinates = _decodePolyline(points);

            polylines.clear();
            circles.clear();

            // Add polyline following the road
            polylines.add(Polyline(
              polylineId: const PolylineId('Path'),
              color: AppColors.red,
              width: 5,
              points: polylineCoordinates,
            ));

            // Add circles for the start and end points
            circles.add(Circle(
              circleId: const CircleId('CurrentLocationCircle'),
              center: fromLatLng,
              radius: 120.0,
              fillColor: AppColors.ink.withValues(alpha: 0.3),
              strokeColor: AppColors.ink,
              strokeWidth: 10,
            ));
            circles.add(Circle(
              circleId: const CircleId('DestinationCircle'),
              center: toLatLng,
              radius: 120.0,
              fillColor: AppColors.red.withValues(alpha: 0.3),
              strokeColor: AppColors.red,
              strokeWidth: 10,
            ));
            update();

            // Animate the camera to fit both points
            LatLngBounds bounds = LatLngBounds(
              southwest: LatLng(
                fromLocation.latitude < toLocation.latitude
                    ? fromLocation.latitude
                    : toLocation.latitude,
                fromLocation.longitude < toLocation.longitude
                    ? fromLocation.longitude
                    : toLocation.longitude,
              ),
              northeast: LatLng(
                fromLocation.latitude > toLocation.latitude
                    ? fromLocation.latitude
                    : toLocation.latitude,
                fromLocation.longitude > toLocation.longitude
                    ? fromLocation.longitude
                    : toLocation.longitude,
              ),
            );
            controller
                .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50.0));

            double distance = await Geolocator.distanceBetween(
              fromLocation.latitude,
              fromLocation.longitude,
              toLocation.latitude,
              toLocation.longitude,
            );
            distanceInKm = 0.0;

            distanceInKm = distance / 1000;

            // Show distance and travel time in Snackbar
            // ScaffoldMessenger.of(context).showSnackBar(
            //   SnackBar(
            //     content: Text(
            //         'Distance: ${distanceInKm.toStringAsFixed(2)} km\nTime: ${hours}h ${minutes}m ${seconds}s'),
            //   ),
            // );
          } else {
            logError('No route found');
          }
        }
      }
    } catch (e) {
      logError("Error: $e");
    }
  }

  List<LatLng> _decodePolyline(String polyline) {
    List<LatLng> polylineCoordinates = [];
    int index = 0;
    int len = polyline.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int shift = 0;
      int result = 0;
      int b;
      do {
        b = polyline.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = polyline.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      LatLng point = LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble());
      polylineCoordinates.add(point);
    }
    return polylineCoordinates;
  }

  Future<Location?> _chooseLocation(List<Location> locations) async {
    // You can implement a UI to let the user choose the correct location
    // For simplicity, here we choose the first location from the list
    return locations.first;
  }

  Future<void> toggleMapMode() async {
    final GoogleMapController controller = await controllers.future;
    controller.setMapStyle(isLightMode ? null : darkMapStyle);
  }

  Future<double?> getDonorRating(String email) async {
    try {
      return await _homeRepository.getDonorRating(email);
    } catch (e) {
      Helper.handleError(e, 'Error while geting rating!');
      return null;
    }
  }

  Future<void> addOrUpdateAvailableDonor() async {
    try {
      return await _homeRepository.addOrUpdateAvailableDonor();
    } catch (e) {
      Helper.handleError(e, 'Error while updating donor!');
    }
  }

  Future<bool> addDonorHistory(dynamic payload) async {
    try {
      showLoader('updating...');
      return await _homeRepository.addDonorHistory(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while adding donor history!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> updateDonorStatus(String id) async {
    try {
      return await _homeRepository.updateDonorStatus(id);
    } catch (e) {
      Helper.handleError(e, 'Error while updating status!');
    }
  }

  Future<bool> updateAcceptDonationData(Map<String, dynamic> payload) async {
    try {
      showLoader('updating...');
      return await _homeRepository.updateAcceptDonationData(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while updating status!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> updateAcceptanceData(String id) async {
    try {
      return await _homeRepository.updateAcceptanceData(id);
    } catch (e) {
      Helper.handleError(e, 'Error while updating status!');
    }
  }
}
