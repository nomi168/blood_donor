import 'package:blood_donor/common/ui/feedback.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/domain/account_repository.dart';

import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/main_splash_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:restart_app/restart_app.dart';

class UserSwticherController extends GetxController {
  final AccountRepository _accountRepository = AccountRepository();
  String selectedOption = '';
  bool checkExistDonor = false;
  bool isLoading = false;


  @override
  void onInit() {
    onInitData();
    super.onInit();
  }

  Future<void> onInitData() async {
    isLoading = true;
    bool result =
        await checkingDonorSwitcher(UserController.to.userModel!.email);
    if (result == true) {
      checkExistDonor = true;
    }
    if (UserController.to.userModel!.type == 'donor' &&
        UserController.to.userModel!.status &&
        checkExistDonor) {
      selectedOption = 'donor';
    } else if (UserController.to.userModel!.type == 'donor' &&
        !UserController.to.userModel!.status &&
        !checkExistDonor) {
      selectedOption = 'donor';
    } else if (UserController.to.userModel!.type == 'donor' &&
        !UserController.to.userModel!.status &&
        checkExistDonor) {
      selectedOption = 'donor';
    } else if (UserController.to.userModel!.type == 'taker' &&
        UserController.to.userModel!.status &&
        checkExistDonor) {
      selectedOption = 'taker';
    } else if (UserController.to.userModel!.type == 'taker' &&
        !UserController.to.userModel!.status &&
        checkExistDonor) {
      selectedOption = 'taker';
    } else if (UserController.to.userModel!.type == 'taker' &&
        !UserController.to.userModel!.status &&
        checkExistDonor == false) {
      selectedOption = 'taker';
    }
    isLoading = false;
    update();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   showPopup(navigatorKey.currentContext!);
    // });
  }

  /// Saves the new role and restarts the app in it.
  Future<void> switchTo(String role) async {
    final String email = UserController.to.userModel!.email;
    // Saved once, it lets a taker switch back to donor
    final bool ready = role != 'taker' ||
        checkExistDonor ||
        await addingDonorSwitcher(email);
    if (ready && await updateUserType(role, email)) {
      await _restart();
    } else {
      AppSnack.error('Your role could not be changed. Please try again.');
    }
  }

  /// Android starts the app again. iOS can't, so the user is loaded again
  /// and the app opens from its start.
  Future<void> _restart() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      await Restart.restartApp();
      return;
    }
    final UserController user = UserController.to;
    user.userModel = null;
    await user.getUserData();
    Get.offAll(() => const MainSplash());
  }

  Future<bool> checkingDonorSwitcher(String email) async {
    try {
      return await _accountRepository.checkingDonorSwitcher(email);
    } catch (e) {
      Helper.handleError(e, 'Error while checking donor switcher!');
      return false;
    }
  }

  Future<bool> addingDonorSwitcher(String email) async {
    try {
      showLoader('adding...');
      return await _accountRepository.addingDonorSwitcher(email);
    } catch (e) {
      Helper.handleError(e, 'Error while adding donor switcher!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }

  Future<bool> updateUserType(String userType, String email) async {
    try {
      showLoader('updating type...');
      return await _accountRepository.updateUserType(userType, email);
    } catch (e) {
      Helper.handleError(e, 'Error while updating user type!');
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
