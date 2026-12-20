import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/core/utils/accept_request.dart';
import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/feeds/domain/feed_repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class MapDonateController extends GetxController with WayOnMap {
  final Map<String, dynamic> payload;
  MapDonateController({required this.payload});
  final FeedRepository _feedRepository = FeedRepository();

  @override
  void onInit() {
    super.onInit();
    loadMap();
  }

  Future<void> loadMap({bool openSettings = false}) =>
      loadWay(payload['location'] ?? '', openSettings: openSettings);

  Future<AcceptResult> aceeptDonationRequest(Map<String, dynamic> payload) async {
    try {
      showLoader('adding request...');
      return await _feedRepository.aceeptDonationRequest(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while adding donation request!');
      return AcceptResult.failed;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<void> sendNotification(String email) async {
    try {
      return await _feedRepository.sendNotification(email);
    } catch (e) {
      Helper.handleError(e, 'Error while sending notification request!');
    } 
  }
}
