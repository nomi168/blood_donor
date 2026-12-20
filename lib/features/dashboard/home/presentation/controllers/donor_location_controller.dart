import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/common/ui/feedback.dart';
import 'dart:async';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Closer to the hospital than this counts as arrived.
const double arrivalDistanceInKm = 0.1;

/// Preference that is set once the patient has been told the donor is there.
String toldArrivedKey(String id) => 'TOLD_ARRIVED_$id';

/// ' and will arrive in 1 hour and 5 minutes', or nothing when the route could
/// not be worked out.
String arrivalText(int hours, int minutes) {
  if (hours <= 0 && minutes <= 0) return '';
  return ' and will arrive in ${[
    if (hours > 0) hours == 1 ? '1 hour' : '$hours hours',
    if (minutes > 0) minutes == 1 ? '1 minute' : '$minutes minutes',
  ].join(' and ')}';
}

class DonorLocationController extends GetxController with WayOnMap {
  final DonateAcceptModel payload;
  DonorLocationController({required this.payload});
  static DonorLocationController get to => Get.find();
  final HomeRepository _homeRepository = HomeRepository();

  bool isReceived = false;
  StreamSubscription<Position>? positionStream;
  int tapCount = 0;
  int tapCountReceived = 0;
  var isNextProcess = false.obs;
  StreamSubscription? nextProcessSub;
  @override
  Future<void> onInit() async {
    super.onInit();
    startListeningToNextProcess(payload.id);
    checkIsNextProcessData();
    await loadMap();
  }

  @override
  void onClose() {
    positionStream?.cancel();
    nextProcessSub?.cancel();
    super.onClose();
  }

  Future<void> checkIsNextProcessData() async {
    bool response = await checkIsNextProcess(payload.id);
    if (response) {
      isNextProcess.value = true;
      update();
    }
  }

  /// Called when the donor gets to the hospital, also by the live map.
  Future<void> markArrived() async {
    if (isReceived) return;
    isReceived = true;
    positionStream?.cancel();
    update();
    AppSnack.success("You have reached the hospital!", title: "Arrived");
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(toldArrivedKey(payload.id)) ?? false) {
      tapCountReceived = 1;
      update();
    }
  }

  void startListeningToNextProcess(String id) {
    nextProcessSub = checkIsNextProcessRealTime(id).listen((value) {
      isNextProcess.value = value;
      update();
    }, onError: (e) => logError('Error listening to donation status: $e'));
  }

  Future<void> loadMap({bool openSettings = false}) async {
    await loadWay(payload.location, openSettings: openSettings);
    if (!isClosed && !isReceived && donor != null) _followMe();
  }

  void _followMe() {
    positionStream?.cancel();
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((position) {
      // Some phones send 0,0 first
      if (position.latitude == 0 && position.longitude == 0) return;
      moveDonor(LatLng(position.latitude, position.longitude));
    }, onError: (e) => logError('Error following the donor: $e'));
  }

  /// Also notices the arrival.
  @override
  void moveDonor(LatLng place) {
    super.moveDonor(place);
    if (hospital != null && distanceInKm < arrivalDistanceInKm) markArrived();
  }

  Future<bool> sendNotificationToDonor(
      String email, int hours, int minutes, int seconds) async {
    showLoader('please wait...');
    try {
      return await Push.sendToEmail(email,
          title: 'Blood Request',
          body: (name) =>
              'Hello $name I am on my way${arrivalText(hours, minutes)}.');
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<bool> sendNotificationToDonorReached(String email) async {
    showLoader('please wait...');
    try {
      return await Push.sendToEmail(email,
          title: 'Blood Request',
          body: (name) => 'Hello $name I am reached on your location.');
    } finally {
      await EasyLoading.dismiss();
    }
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

  Future<bool> deleteAcceptedRequest(Map<String, dynamic> payload) async {
    try {
      showLoader('deleted request...');
      return await _homeRepository.deleteAcceptedRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while deleting request!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<bool> checkIsNextProcess(String id) async {
    try {
      return await _homeRepository.checkIsNextProcess(id);
    } catch (e) {
      Helper.handleError(e, 'Error while checking data!');
      return false;
    }
  }

  Stream<bool> checkIsNextProcessRealTime(String id) {
    try {
      return _homeRepository.checkIsNextProcessRealTime(id);
    } catch (e) {
      Helper.handleError(e, 'Error while checking data!');
      return Stream.value(false);
    }
  }
}
