import 'package:blood_donor/core/utils/map_route.dart';
import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DonorFeedbackController extends GetxController {
  final DonateAcceptModel payload;
  DonorFeedbackController({required this.payload});
  final HomeRepository _homeRepository = HomeRepository();

  /// Where the blood was given.
  LatLng? hospital;
  TextEditingController review = TextEditingController();
  int selectedRating = -1;

  @override
  void onInit() {
    super.onInit();
    _findHospital();
  }

  Future<void> _findHospital() async {
    try {
      hospital = await findPlace(payload.location);
      if (!isClosed) update();
    } catch (e) {
      logError('The hospital is not on the map: $e');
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
