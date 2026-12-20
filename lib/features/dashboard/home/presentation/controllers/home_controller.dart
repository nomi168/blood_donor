import 'package:blood_donor/core/utils/push.dart';
import 'dart:async';
import 'dart:convert';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/cnic_gate.dart';
import 'package:blood_donor/features/dashboard/home/data/models/active_user_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/banner_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:blood_donor/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class HomeController extends GetxController {
  final HomeRepository _homeRepository = HomeRepository();
  ScrollController scrollController = ScrollController();

  Set<Circle> circles = {};
  List<FeedTakerModel> takerList = [];
  DonateAcceptModel? donorData;
  DonateAcceptModel? seeList;
  List<ActiveUserModel> activeUserModel = [];
  List<BannerModel> bannerList = [];

  List<String> bloodGroups = [
    'A+',
    'B+',
    'O+',
    'AB+',
    'A-',
    'B-',
    'O-',
    'AB-',
  ];

  String selectedBloodGroup = '';
  int currentIndex = 0;
  bool isLoading = false;
  bool? isAvailability;
  bool isUrdu = false;
  bool isBloodJourney = false;
  bool isRefreshHome = false;

  @override
  Future<void> onInit() async {
    super.onInit();

    getBannersList();
    // First of all: without it nobody can reach this phone, and what follows can
    // wait for the GPS
    Push.keepToken();
    await checkCNICVerification();

    final updatedUser = UserController.to.userModel;

    if (updatedUser != null) {
      if (updatedUser.type == 'donor') {
        await getInitDonorData(updatedUser.email);
      } else {
        await getInitTakerData();
      }

      await deleteExpiredRequests();
      // await expiredAcceptedRequests();
      await getTodayActiveUsersList();
    }
  }

  @override
  void onClose() {
    // animationController.dispose();

    super.onClose();
  }

  Future<void> refreshData() async {
    final user = UserController.to.userModel;
    if (user == null) return;

    isRefreshHome = true;
    update();
    if (user.type == 'donor') {
      await getAcceptanceDonorList();
      await getavailableDonor(user.email);
      await getTakerListByBlood();
    } else {
      await seeTakerAcceptanceList();
    }

    isRefreshHome = false;
    update(); // refresh UI
  }

  Future<void> waitForUser() async {
    while (UserController.to.userModel == null) {
      await Future.delayed(Duration(milliseconds: 100));
    }
  }

  Future<void> checkCNICVerification() async {
    final bool? verified = await checkUserCnicVerification();
    final BuildContext? context = navigatorKey.currentContext;
    if (verified == false && context != null && context.mounted) {
      showCnicRequired(context);
    }
  }

  Future<void> getBannersList() async {
  try {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    String? cachedData = prefs.getString('banners');

    if (cachedData != null) {
      List<dynamic> cachedList = jsonDecode(cachedData);

      bannerList = cachedList
          .map((e) => BannerModel.fromJson(e))
          .toList();

      update();
    }

    List<BannerModel> freshList = await getBanners();

    bannerList = freshList;

    await prefs.setString(
      'banners',
      jsonEncode(
        bannerList.map((e) => e.toJson()).toList(),
      ),
    );

    update();
  } catch (e) {
    debugPrint("Get banners error: $e");
  }
}
  /// Counts the user as active today, once a day.
  Future<void> getTodayActiveUsersList() async {
    final String? email = UserController.to.userModel?.email;
    if (email == null) return;

    final List<ActiveUserModel>? visits = await getTodayActiveUsers();
    if (visits == null) return;
    activeUserModel = visits;

    final DateTime now = DateTime.now();
    if (!wasActiveOn(now, visits)) {
      await addActiveTodayUser(
          {'email': email, 'today': Timestamp.fromDate(now)});
    }
    update();
  }

  static bool wasActiveOn(DateTime day, List<ActiveUserModel> visits) =>
      visits.any((visit) => DateUtils.isSameDay(visit.today?.toDate(), day));

  Future<void> getTakerListByBlood() async {
    takerList.clear();
    isLoading = true;

    // Everybody else's requests
    final allTakers = (await getTakersList())
        .where((taker) => taker.email != UserController.to.userModel?.email)
        .toList();

    final userBloodGroup = UserController.to.userModel?.bloodgroup;

    final matchingBlood =
        allTakers.where((taker) => taker.blood == userBloodGroup).toList();

    final otherBlood =
        allTakers.where((taker) => taker.blood != userBloodGroup).toList();

    takerList = [...matchingBlood, ...otherBlood];

     try {

      Position donorPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<FeedTakerModel> nearbyTakers = [];

      for (var taker in takerList) {
        if (taker.location == null || taker.location!.isEmpty) continue;

        try {

          List<Location> takerLocations =
              await locationFromAddress(taker.location!);

          if (takerLocations.isNotEmpty) {
            double distanceInMeters = Geolocator.distanceBetween(
              donorPosition.latitude,
              donorPosition.longitude,
              takerLocations.first.latitude,
              takerLocations.first.longitude,
            );

            // ✅ Only add if within 50km
            if (distanceInMeters <= 50000) {
              nearbyTakers.add(taker);
            }
          }
        } catch (e) {
          debugPrint("Error converting taker location: $e");
        }
      }
      takerList.clear();
      takerList = nearbyTakers;
    } catch (e) {
      debugPrint("Error in getTakerData: $e");
    }

    isLoading = false;
    update();
  }

  Future<void> getAcceptanceDonorList() async {
    isBloodJourney = true;
    donorData = await getAcceptanceDonor();
    isBloodJourney = false;
    update();
  }

  Future<void> seeTakerAcceptanceList() async {
    seeList = null;
    seeList = await seeTakerAcceptanceData();
    update();
  }

  Future<void> getInitDonorData(String email) async {
    await getAcceptanceDonorList();
    await getavailableDonor(email);
    await getTakerListByBlood();
    await getCurrentLocation();

    await checkAvailabilityDonor();
  }

  Future<void> getInitTakerData() async {
    await seeTakerAcceptanceList();
  }

  Future<bool> onWillPop(BuildContext context) => confirmDialog(
        context,
        icon: Icons.logout_rounded,
        title: 'Close eBlood?',
        message: 'You will still get a notification when someone needs you.',
        confirmLabel: 'Close app',
        cancelLabel: 'Stay',
      );


  Future<void> getCurrentLocation() async {
    try {
      String location = "";
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      const apiKey = "AIzaSyC0t7rU7N_NM5EJDsRAVpVYZrYWmUWwmPY";
      final url =
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=$apiKey";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        location = data['results'][0]['formatted_address'];
      }
      if (location.isNotEmpty) {
        await updateDonorLocation(location, UserController.to.userModel!.id);
      }

      update();
    } catch (e) {
      logError("Error: $e");
    }
  }

  Future<List<FeedTakerModel>> getTakersList() async {
    try {
      return await _homeRepository.getTakersList();
    } catch (e) {
      Helper.handleError(e, 'Error while getting taker list!');
      return [];
    }
  }

  Future<void> updateDonorLocation(String location, String userID) async {
    try {
      return await _homeRepository.updateDonorLocation(location, userID);
    } catch (e) {
      Helper.handleError(e, 'Error while updating location!');
    }
  }


  Future<void> checkAvailabilityDonor() async {
    try {
      return await _homeRepository.checkAvailabilityDonor();
    } catch (e) {
      Helper.handleError(e, 'Error while checking donor availability!');
    }
  }

  Future<DonateAcceptModel?> getAcceptanceDonor() async {
    try {
      return await _homeRepository.getAcceptanceDonor();
    } catch (e) {
      Helper.handleError(e, 'Error while getting acceptance donor!');
      return null;
    }
  }

  Future<void> updateStatus(bool status) async {
    try {
      return await _homeRepository.updateStatus(status);
    } catch (e) {
      Helper.handleError(e, 'Error while updating app status!');
    }
  }

  Future<bool?> getavailableDonor(String email) async {
    try {
      isAvailability = await _homeRepository.getavailableDonor(email);
    } catch (e) {
      Helper.handleError(e, 'Error while checking availability!');
      return null;
    }
    return null;
  }

  Future<DonateAcceptModel?> seeTakerAcceptanceData() async {
    try {
      return await _homeRepository.seeTakerAcceptanceData();
    } catch (e) {
      Helper.handleError(e, 'Error while see taker acceptance data!');
      return null;
    }
  }

  Future<void> deleteExpiredRequests() async {
    try {
      return await _homeRepository.deleteExpiredRequests();
    } catch (e) {
      Helper.handleError(e, 'Error while deleting exipry request!');
    }
  }

  Future<void> expiredAcceptedRequests() async {
    try {
      return await _homeRepository.expiredAcceptedRequests();
    } catch (e) {
      Helper.handleError(e, 'Error while deleting exipry accepted request!');
    }
  }

  Future<List<ActiveUserModel>?> getTodayActiveUsers() async {
    try {
      return await _homeRepository.getTodayActiveUsers();
    } catch (e) {
      Helper.handleError(e, 'Error while getting user data!');
      return null;
    }
  }

  Future<void> addActiveTodayUser(dynamic payload) async {
    try {
      return await _homeRepository.addTodateActiveUser(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while getting user data!');
    }
  }

  /// Null when it could not be checked; the reason has already been shown.
  Future<bool?> checkTakerBloodRequest(Map<String, dynamic> payload) async {
    try {
      showLoader('checking request');
      return await _homeRepository.checkTakerBloodRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while checking taler blood request!');
      return null;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<List<BannerModel>> getBanners() async {
    try {
      return await _homeRepository.getBanners();
    } catch (e) {
      Helper.handleError(e, 'Error while getting banners data!');
      return [];
    }
  }

  /// Null when it could not be checked, for example without internet.
  Future<bool?> checkUserCnicVerification() async {
    try {
      return await _homeRepository.checkUserCnicVerification();
    } catch (e) {
      logError('CNIC verification could not be checked: $e');
      return null;
    }
  }
}
