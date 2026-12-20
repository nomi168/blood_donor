import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/core/utils/accept_request.dart';
import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class DonateBloodController extends GetxController with WayOnMap {
  final FeedTakerModel payload;
  DonateBloodController({required this.payload});
  final HomeRepository _homeRepository = HomeRepository();

  @override
  void onInit() {
    super.onInit();
    loadMap();
  }

  Future<void> loadMap({bool openSettings = false}) =>
      loadWay(payload.location ?? '', openSettings: openSettings);

  Future<AcceptResult> aceeptDonationRequest(
      Map<String, dynamic> payload) async {
    try {
      showLoader('adding request...');
      return await _homeRepository.aceeptDonationRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while adding donation request!');
      return AcceptResult.failed;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<DonateAcceptModel?> getSingleDonorAcceptance(
      String takerEmail, String donorEmail) async {
    try {
      return await _homeRepository.getSingleDonorAcceptance(
          takerEmail, donorEmail);
    } catch (e) {
      Helper.handleError(e, 'Error while getting donation request!');
      return null;
    }
  }

  Future<void> sendNotification(String email) async {
    try {
      return await _homeRepository.sendNotification(email);
    } catch (e) {
      Helper.handleError(e, 'Error while sending notification request!');
    }
  }
}
