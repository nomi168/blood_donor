import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/domain/auth_repository.dart';
import 'package:blood_donor/core/utils/push.dart';
import 'package:get/get.dart';

class UserController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  static UserController get to => Get.find();

  UserModel? userModel;
  bool isUserData = false;

  /// Makes [user] the signed-in user. Call it before opening any page that
  /// needs them, so nothing has to wait for a load from the server.
  static void signIn(UserModel user) {
    final bool isNew = !Get.isRegistered<UserController>();
    final UserController controller = isNew ? UserController() : to;
    controller
      ..userModel = user
      ..isUserData = true;
    if (isNew) {
      Get.put(controller, permanent: true);
    } else {
      controller.update();
    }
    Push.keepToken();
    user.alerts.remember();
  }

  @override
  void onInit() {
    if (!isUserData) {
      getUserData();
    }

    super.onInit();
  }

  Future<void> getUserData() async {
    if (userModel == null) {
      final UserModel? loaded = await getUserDataByEmail();
      // Someone may have signed in while this was loading, keep them
      userModel ??= loaded;
      // The choice made on another phone, or before signing out
      userModel?.alerts.remember();
    }

    update();
  }

  Future<UserModel?> getUserDataByEmail() async {
    try {
      return await _authRepository.getUserDataByEmail();
    } catch (e) {
      Helper.handleError(e, 'Error while getting user data!');
      return null;
    }
  }

  Future<void> updateAppStatus(bool isActive) async {
    try {
      return await _authRepository.updateAppStatus(isActive);
    } catch (e) {
      Helper.handleError(e, 'Error while updating app status!');
    }
  }
}
