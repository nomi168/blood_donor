import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/donor_location_controller.dart'
    show arrivalText;
import 'dart:async';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class TakerAnaylsisController extends GetxController with WayOnMap {
  final DonateAcceptModel payload;
  TakerAnaylsisController(
      {required this.payload, HomeRepository? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepository();
  static TakerAnaylsisController get to => Get.find();
  final HomeRepository _homeRepository;

  bool isNextProcess = false;
  String donorLocation = '';
  @override
  Future<void> onInit() async {
    super.onInit();
    checkIsNextProcessData();
    await loadMap();
  }

  Future<void> loadMap() => loadWay(payload.location, donorPlace: () async {
        await getCurrentDonorLocationData();
        return findPlace(donorLocation);
      });

  Future<void> checkIsNextProcessData() async {
    bool response = await checkIsNextProcess(payload.id);
    if (response) {
      isNextProcess = true;
      update();
    }
  }

  Future<void> getCurrentDonorLocationData() async {
    if (UserController.to.userModel!.type == "taker") {
      String? response = await getCurrentDonorLocation(payload.donorEmail);
      if (response != null && response.isNotEmpty) {
        donorLocation = response;
        update();
      }
    }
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

  /// Marks the donation as received, then tells the donor.
  ///
  /// The status is saved first so a failed notification can't block the
  /// donation from being completed.
  Future<bool> confirmDonation() async {
    if (isNextProcess) return true;

    final bool saved = await updateReceivedStatue(payload.id);
    if (!saved) return false;

    isNextProcess = true;
    update();
    try {
      // The patient has the blood, so nobody else has to come
      await _homeRepository.updateTakerStatus(payload.takerId);
    } catch (e) {
      logError('The request could not be closed: $e');
    }

    await sendNotificationToDonorReached(payload.donorEmail);
    return true;
  }

  Future<bool> sendNotificationToDonorReached(String email) async {
    showLoader('please wait...');
    try {
      return await Push.sendToEmail(email,
          title: 'Blood Request',
          body: (name) =>
              'Thank you $name for giving blood. Please click on the Continue button to proceed to the next process.');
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

  Future<bool> updateReceivedStatue(String id) async {
    try {
      showLoader('please wait...');
      final bool updated = await _homeRepository.updateReceivedStatue(id);
      if (!updated) {
        Helper.handleError(
            'This donation request was not found', 'Error while updating status!');
      }
      return updated;
    } catch (e) {
      Helper.handleError(e, 'Error while updating status!');
      return false;
    } finally {
      await EasyLoading.dismiss();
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

  Future<bool> deleteAcceptedRequest(dynamic payload) async {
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

  Future<String?> getCurrentDonorLocation(String id) async {
    try {
      showLoader('getting current location...');
      return await _homeRepository.getCurrentDonorLocation(id);
    } catch (e) {
      Helper.handleError(e, 'Error while getting data!');
      return null;
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
