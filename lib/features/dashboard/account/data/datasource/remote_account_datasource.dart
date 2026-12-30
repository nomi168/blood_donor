import 'dart:io';

import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/donation_cooldown.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/data/models/history_model.dart';
import 'package:blood_donor/features/dashboard/account/data/models/voucher_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class RemoteAccountDatasource {
  RemoteAccountDatasource._privateController();
  static final RemoteAccountDatasource _accountDatasource =
      RemoteAccountDatasource._privateController();
  factory RemoteAccountDatasource() {
    return _accountDatasource;
  }
  Future<bool> checkDonorAvailability(String email) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('available_donor')
          .where('email', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return isInDonationCooldown(
            querySnapshot.docs.first.data() as Map<String, dynamic>);
      } else if (querySnapshot.docs.isEmpty) {
        return false;
      } else {
        return false;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<DateTime?> getDonorBackToDonate(String email) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('available_donor')
          .where('email', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        DocumentSnapshot userDoc = querySnapshot.docs.first;

        final createdAt =
            (userDoc.data() as Map<String, dynamic>)['createdAt'];
        if (createdAt is! Timestamp) return null;

        return createdAt.toDate().add(donationCooldown);
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> updateUserType(String userType, String email) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        String documentId = querySnapshot.docs.first.id;

        await FirebaseFirestore.instance
            .collection('users')
            .doc(documentId)
            .update({
          'type': userType,
        });

        return true;
      } else {
        return false;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkingDonorSwitcher(String email) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('donor_switcher')
          .where('email', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return true;
      }
      return false;
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> addingDonorSwitcher(String email) async {
    try {
      await FirebaseFirestore.instance.collection('donor_switcher').add({
        'email': email,
        'status': true,
      });
      await _acceptDonorTerms();

      return true;
    } catch (error) {
      rethrow;
    }
  }

  /// Takers signed up without the donor terms and accept them in the health
  /// check. Only the terms page shows this, so a failure does not stop them.
  Future<void> _acceptDonorTerms() async {
    try {
      final QuerySnapshot accepted = await FirebaseFirestore.instance
          .collection('terms_condition')
          .where('user_id', isEqualTo: UserController.to.userModel!.id)
          .get();
      for (final doc in accepted.docs) {
        await doc.reference.update({
          'donation_process': true,
          'eligibility': true,
          'hygiene': true,
          'safety': true,
          'privacy_policy': true,
        });
      }
    } catch (error) {
      debugPrint('The accepted terms were not updated: $error');
    }
  }

  Future<bool> addHomeAddress(dynamic payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;
      await _firestore.collection('useraddress').add(payload);
      return true;
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> addWorkAddress(dynamic payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      await _firestore.collection('useraddress').add(payload);

      return true;
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> addTravelAddress(dynamic payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      await _firestore.collection('useraddress').add(payload);

      return true;
    } catch (error) {
      rethrow;
    }
  }

  Future<List<BloodHistoryModel>> getHistoryList(
      String email, String type) async {
    try {
      List<BloodHistoryModel> historyLogData = [];

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('history')
          .where(type == 'donor' ? 'donoremail' : 'takeremail',
              isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        for (var element in querySnapshot.docs) {
          historyLogData.add(BloodHistoryModel.fromMap(
              element.data() as Map<String, dynamic>));
        }
      }

      return historyLogData;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> updateProfile(Map<String, dynamic> payload) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('id', isEqualTo: UserController.to.userModel!.id)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        DocumentSnapshot documentSnapshot = querySnapshot.docs.first;
        String documentId = documentSnapshot.id;

        // Handle image upload
        final String? imagePath = payload['image'];
        if (imagePath != null &&
            imagePath.isNotEmpty &&
            !imagePath.startsWith('http')) {
          final File imageFile = File(imagePath);

          if (imageFile.existsSync()) {
            final storageRef = FirebaseStorage.instance
                .ref()
                .child('profile_images/${UserController.to.userModel!.id}.jpg');

            await storageRef.putFile(imageFile);
            String imageUrl = await storageRef.getDownloadURL();
            payload['image'] = imageUrl;
          } else {
            debugPrint("❌ Image file does not exist at: $imagePath");
            return null;
          }
        }

        // ✅ Update user data
        await FirebaseFirestore.instance
            .collection('users')
            .doc(documentId)
            .update(payload);

        // ✅ Fetch updated document
        DocumentSnapshot updatedDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(documentId)
            .get();

        // ✅ Convert to UserModel
        UserModel updatedUser =
            UserModel.fromJson(updatedDoc.data() as Map<String, dynamic>);

        // ✅ Optionally update global user data
        // UserController.to.userModel = updatedUser;

        return updatedUser;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("❌ Update Profile Error: $e");
      rethrow;
    }
  }

  Future<List<VoucherModel>> getVoucherHistory() async {
    try {
      List<VoucherModel> voucherList = [];
      QuerySnapshot voucherQuerySnapshot = await FirebaseFirestore.instance
          .collection('vouchers')
          .where('email', isEqualTo: UserController.to.userModel!.email)
          .get();

      if (voucherQuerySnapshot.docs.isNotEmpty) {
        for (var doc in voucherQuerySnapshot.docs) {
          voucherList
              .add(VoucherModel.fromMap((doc.data() as Map<String, dynamic>)));
        }
      } else {
        logError('data not found!');
      }
      return voucherList;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkUserCnicVerification(String card) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('card_scanning_users')
          .where('email', isEqualTo: card)
          .get();
      if (querySnapshot.docs.isNotEmpty) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      rethrow;
    }
  }
}
