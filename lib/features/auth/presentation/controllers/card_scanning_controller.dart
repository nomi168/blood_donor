import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/auth/domain/auth_repository.dart';
import 'package:cnic_scanner/cnic_scanner.dart';
import 'package:cnic_scanner/model/cnic_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CardScanningController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  TextEditingController nameTEController = TextEditingController();
  TextEditingController cnicTEController = TextEditingController();
  TextEditingController dobTEController = TextEditingController();
  TextEditingController doiTEController = TextEditingController();
  TextEditingController doeTEController = TextEditingController();
  bool correctcnic = false;

  CnicModel _cnicModel = CnicModel();

  Future<void> scanCnic(ImageSource imageSource) async {
    /// you will need to pass one argument of "ImageSource" as shown here
    try {
      _cnicModel = await CnicScanner().scanImage(imageSource: imageSource);
    } catch (e) {
      Helper.handleError(e, 'Error while scanning cnic!');
      AppSnack.error('The card could not be read. Please scan it again.');
      return;
    }
    // Nothing was picked: keep what an earlier scan has found
    if (_cnicModel.cnicNumber.isEmpty && cnicTEController.text.isNotEmpty) {
      return;
    }
    nameTEController.text = _cnicModel.cnicHolderName;
    cnicTEController.text = _cnicModel.cnicNumber;
    dobTEController.text = _cnicModel.cnicHolderDateOfBirth;
    doiTEController.text = _cnicModel.cnicIssueDate;
    doeTEController.text = _cnicModel.cnicExpiryDate;

    update();
  }

  /// At least 18 years old [today].
  bool isEligible({required String dob, DateTime? today}) {
    final DateTime dateOfBirth = DateFormat("dd/MM/yyyy").parse(dob);
    final DateTime now = today ?? DateTime.now();

    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }

    return age >= 18;
  }

  void showNotEligibleDialog({
    required String userType,
  }) {
    Get.dialog(
      AppDialog(
        icon: Icons.event_busy_rounded,
        title: 'Not eligible yet',
        message: userType == 'donor'
            ? 'You need to be at least 18 to donate blood.'
            : 'You need to be at least 18 to request blood.',
        actions: [
          AppButton('OK', onPressed: () {
            Get.back();
            Get.back();
          }),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<bool> checkingCNIC(String cnic) async {
    try {
      showLoader('checking cnic...');
      return await _authRepository.checkingCNIC(cnic);
    } catch (e) {
      Helper.handleError(e, 'Error while checking cnic!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<bool> addCnicCardDetail(dynamic payload) async {
    try {
      showLoader('adding cnic...');
      return await _authRepository.addCnicCardDetail(payload);
    } catch (e) {
      Helper.handleError(e, 'Error while adding cnic!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
