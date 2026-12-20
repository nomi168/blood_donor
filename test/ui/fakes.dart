import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/home/data/models/donor_accept_model.dart';
import 'package:blood_donor/features/dashboard/home/data/models/taker_model.dart';
import 'package:blood_donor/features/dashboard/home/presentation/controllers/home_controller.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/constroller/notification_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

/// Long texts on purpose, so cramped layouts fail.
const String longAddress =
    'House 14, Street 7, Block C, Johar Town, Lahore, Punjab, Pakistan';

UserModel fakeUser(String type) => UserModel.fromJson({
      'id': 'u1',
      'firstname': 'Muhammad',
      'lastname': 'Abdurrehman',
      'email': 'someone.with.long.name@test.com',
      'phonenumber': '03001234567',
      'gender': 'Male',
      'location': longAddress,
      'type': type,
      'bloodgroup': 'AB+',
      'blood_count': 4,
      'availabledonate': true,
      'created_at': Timestamp.fromDate(DateTime(2025, 3, 4)),
    });

void signIn(String type) {
  Get.put(UserController()
    ..isUserData = true
    ..userModel = fakeUser(type));
  Get.put(NotificationsProvider());
}

final Map<String, dynamic> _accept = {
  'id': 'req1',
  'fullname': 'Ayesha Siddiqui',
  'email': 'taker@test.com',
  'hospitalname': 'Shaukat Khanum Memorial Hospital',
  'date': '2026-12-22',
  'time': '04:30 PM',
  'location': longAddress,
  'blood': 'AB+',
  'situation': 'critical',
  'donor_name': 'Bilal Ahmed Chaudhry',
  'donor_email': 'donor@test.com',
  'donor_number': '03001234567',
  'donor_blood': 'AB+',
};

DonateAcceptModel fakeAccept() => DonateAcceptModel.fromJson(_accept);

FeedTakerModel fakeTaker(String name, String blood, String situation) =>
    FeedTakerModel.fromJson({
      'taker_id': 't1',
      'fullname': name,
      'name': name,
      'image': '',
      'email': 'taker@test.com',
      'hospitalname': 'Shaukat Khanum Memorial Hospital',
      'hospital_name': 'Shaukat Khanum Memorial Hospital',
      'date': '2026-12-22',
      'time': '04:30 PM',
      'location': longAddress,
      'blood': blood,
      'bloodtype': blood,
      'situation': situation,
      'note': 'Please bring your CNIC. The ward is on the second floor.',
    });

class FakeHomeController extends HomeController {
  @override
  // ignore: must_call_super
  Future<void> onInit() async {}

  @override
  Future<bool> checkUserCnicVerification() async => true;
}
