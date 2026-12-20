import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/feed_taker_model.dart';
import 'package:blood_donor/features/dashboard/feeds/domain/feed_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class FeedController extends GetxController {
  final FeedRepository _feedRepository = FeedRepository();
  TextEditingController searchController = TextEditingController();
  static FeedController get to => Get.find();
  List<FeedTakerModel> takerList = [];
  List<FeedTakerModel> filterList = [];
  bool isLoading = false;
  bool? isAvailability;

  @override
  void onInit() {
    super.onInit();
    getTakerData();
    getavailableDonor(UserController.to.userModel!.email);
    deleteExpiredRequests();
  }

  Future<void> getTakerData() async {
    takerList = [];
    isLoading = true;
    update();

    takerList = await _nearby(await getFeedTakerData());
    // Critical patients first
    final List<FeedTakerModel> critical =
        takerList.where((taker) => taker.situation == 'critical').toList();
    takerList = [
      ...critical,
      ...takerList.where((taker) => taker.situation != 'critical')
    ];

    isLoading = false;
    filterUsers(searchController.text);
  }

  /// The requests within 50 km, or all of them when the phone doesn't know
  /// where it is.
  Future<List<FeedTakerModel>> _nearby(List<FeedTakerModel> takers) async {
    final Position donor;
    try {
      donor = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint("Showing all requests, no location: $e");
      return takers;
    }

    final List<FeedTakerModel> nearby = [];
    for (final taker in takers) {
      if (taker.location == null || taker.location!.isEmpty) continue;
      try {
        final List<Location> found = await locationFromAddress(taker.location!);
        if (found.isNotEmpty &&
            Geolocator.distanceBetween(donor.latitude, donor.longitude,
                    found.first.latitude, found.first.longitude) <=
                50000) {
          nearby.add(taker);
        }
      } catch (e) {
        debugPrint("Error converting taker location: $e");
      }
    }
    return nearby;
  }

  void filterUsers(String? query) {
    if (query == null || query.trim().isEmpty) {
      filterList = List.from(takerList);
    } else {
      final lowerQuery = query.toLowerCase();
      filterList = takerList.where((user) {
        final name = user.name?.toLowerCase() ?? '';
        final blood = user.blood?.toLowerCase() ?? '';
        return name.contains(lowerQuery) || blood.contains(lowerQuery);
      }).toList();
    }
    update();
  }

  Future<List<FeedTakerModel>> getFeedTakerData() async {
    try {
      return await _feedRepository.getFeedTakerData();
    } catch (e) {
      Helper.handleError(e, 'Error while getting taker data!');
      return [];
    }
  }

  Future<bool> sendChatRequest(Map<String, dynamic> payload) async {
    try {
      showLoader('sending request...');
      return await _feedRepository.sendChatRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while send chat request!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> sendNotification(String email,
      {bool wantsToChat = false}) async {
    try {
      return await _feedRepository.sendNotification(email,
          wantsToChat: wantsToChat);
    } catch (e) {
      Helper.handleError(e, 'Error while sending notification!');
    }
  }

  Future<bool?> getavailableDonor(String email) async {
    try {
      isAvailability = await _feedRepository.getavailableDonor(email);
    } catch (e) {
      Helper.handleError(e, 'Error while checking availability!');
      return null;
    }
    return null;
  }

  Future<void> deleteExpiredRequests() async {
    try {
      return await _feedRepository.deleteExpiredRequests();
    } catch (e) {
      Helper.handleError(e, 'Error while deleting exipry request!');
    }
  }

  /// Null when it could not be checked; the reason has already been shown.
  Future<bool?> checkUserCnicVerification(String card) async {
    try {
      showLoader('checking...');
      return await _feedRepository.checkUserCnicVerification(card);
    } catch (e) {
      Helper.handleError(e, 'Error while checking CNIC verification!');
      return null;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<bool> checkChatBox(Map<String, dynamic> payload) async {
    try {
      return await _feedRepository.checkChatBox(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while checking chat box!');
      return false;
    }
  }
}
