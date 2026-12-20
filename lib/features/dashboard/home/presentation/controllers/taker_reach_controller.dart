import 'package:blood_donor/core/utils/map_route.dart';
import 'dart:async';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_update_location_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TakerReachController extends GetxController with WayOnMap {
  final DonateAcceptModel payload;
  final String donorLocation;
  TakerReachController({required this.payload, required this.donorLocation});
  final HomeRepository _homeRepository = HomeRepository();

  Stream<LocationUpdateModel?>? locationUpdateStream;
  StreamSubscription<LocationUpdateModel?>? locationUpdateSubscription;
  LocationUpdateModel? locationUpdateModel;
  @override
  Future<void> onInit() async {
    super.onInit();
    streamDonorUpdateLocationModel(payload.id);
    await loadMap();
  }

  /// The donor's address is used until their phone has sent its position.
  Future<void> loadMap() => loadWay(payload.location, donorPlace: () async {
        final LatLng? home =
            donor == null ? await findPlace(donorLocation) : null;
        return donor ?? home;
      });

  @override
  void onClose() {
    locationUpdateSubscription?.cancel();
    super.onClose();
  }

  /// Follows the donor. Their phone sends its position while they travel.
  void streamDonorUpdateLocationModel(String id) {
    locationUpdateStream = streamDonorUpdateLocation(id);

    locationUpdateSubscription?.cancel();
    locationUpdateSubscription = locationUpdateStream?.listen((data) {
      locationUpdateModel = data;
      if (data == null || (data.latitude == 0 && data.longitude == 0)) return;
      mapProblem = null;
      moveDonor(LatLng(data.latitude, data.longitude));
    }, onError: (e) => debugPrint("Error following the donor: $e"));
  }

  Future<String?> getDonorCurrentLocation(String donorEmail) async {
    try {
      return await _homeRepository.getDonorCurrentLocation(donorEmail);
    } catch (e) {
      Helper.handleError(e, 'Error while getting location!');
      return null;
    }
  }

  Future<bool> getTakerReceivedStatus(String email, String donorEmall) async {
    try {
      showLoader('checking status...');
      return await _homeRepository.getTakerReceivedStatus(email, donorEmall);
    } catch (e) {
      Helper.handleError(e, 'Error while checking status!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Stream<LocationUpdateModel?>? streamDonorUpdateLocation(String id) {
    try {
      return _homeRepository.streamDonorUpdateLocation(id);
    } catch (e) {
      Helper.handleError(e, 'Error while updating status!');
      return null;
    }
  }
}
