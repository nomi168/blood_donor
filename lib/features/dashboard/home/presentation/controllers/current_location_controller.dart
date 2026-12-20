import 'package:blood_donor/core/utils/map_route.dart';
import 'dart:async';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_location_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class CurrentLocationController extends GetxController with WayOnMap {
  final DonateAcceptModel model;
  CurrentLocationController({required this.model});
  final HomeRepository _homeRepository = HomeRepository();
  StreamSubscription<Position>? positionStream;
  DateTime? _sentAt;

  @override
  void onInit() {
    super.onInit();
    loadMap();
  }

  Future<void> loadMap({bool openSettings = false}) async {
    await loadWay(model.location, openSettings: openSettings);
    if (isClosed || donor == null) return;
    _followMe();
    _onMoved(donor!);
  }

  void _followMe() {
    positionStream?.cancel();
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best, distanceFilter: 3),
    ).listen((position) {
      // Some phones send 0,0 first
      if (position.latitude == 0 && position.longitude == 0) return;
      _onMoved(LatLng(position.latitude, position.longitude));
    }, onError: (e) => debugPrint("Error following the donor: $e"));
  }

  /// The patient follows this position too.
  void _onMoved(LatLng place) {
    moveDonor(place);
    final bool arrived = hospital != null && distanceInKm < arrivalDistanceInKm;
    if (arrived) {
      positionStream?.cancel();
      // The page behind this one offers to tell the patient
      if (Get.isRegistered<DonorLocationController>()) {
        DonorLocationController.to.markArrived();
      }
    }

    final DateTime now = DateTime.now();
    if (!arrived &&
        _sentAt != null &&
        now.difference(_sentAt!).inSeconds < 10) {
      return;
    }
    _sentAt = now;
    sendLocationToApi({
      'taker_email': model.email,
      'donor_email': model.donorEmail,
      'id': model.id,
      'latitude': place.latitude,
      'longitude': place.longitude
    });
  }

  Future<void> sendLocationToApi(Map<String, dynamic> paylod) async {
    try {
      return await _homeRepository.sendLocationToApi(paylod);
    } catch (e) {
      Helper.handleError(e, 'Error while adding location!');
      return null;
    }
  }

  @override
  void onClose() {
    positionStream?.cancel();
    super.onClose();
  }
}
