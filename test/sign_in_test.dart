import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

UserModel _user(String email) =>
    UserModel.fromJson({'email': email, 'created_at': Timestamp.now()});

void main() {
  // Nothing is saved on the phone, as on a first login
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(Get.reset);

  test('the user is there right after the first login, and stays', () async {
    UserController.signIn(_user('a@test.com'));
    expect(UserController.to.userModel?.email, 'a@test.com');

    await pumpEventQueue();
    expect(UserController.to.userModel?.email, 'a@test.com');
  });

  test('an empty load that ends after login does not remove the user',
      () async {
    Get.put(UserController(), permanent: true); // starts loading
    UserController.signIn(_user('a@test.com'));

    await pumpEventQueue();
    expect(UserController.to.userModel?.email, 'a@test.com');
  });

  test('another account can sign in after logging out', () async {
    UserController.signIn(_user('a@test.com'));
    Get.delete<UserController>(force: true);
    UserController.signIn(_user('b@test.com'));

    await pumpEventQueue();
    expect(UserController.to.userModel?.email, 'b@test.com');
  });
}
