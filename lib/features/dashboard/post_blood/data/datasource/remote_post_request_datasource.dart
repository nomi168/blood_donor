import 'dart:io';

import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class RemotePostRequestDatasource {
  RemotePostRequestDatasource._privateController();
  static final RemotePostRequestDatasource _postRequestDatasource =
      RemotePostRequestDatasource._privateController();
  factory RemotePostRequestDatasource() {
    return _postRequestDatasource;
  }

  Future<bool> postBloodRequest(Map<String, dynamic> payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;
      final DocumentReference docRef = _firestore.collection('taker').doc();

      if (payload['blood_image'] != null && payload['blood_image'].isNotEmpty) {
        final file1 = File(payload['blood_image']);
        logSuccess("File is $file1");

        if (await file1.exists()) {
          // Its own name, or it would replace the slip of an earlier request
          String bloodName = '${docRef.id}.jpg';

          final Reference storageReference =
              FirebaseStorage.instance.ref().child('blood_images/$bloodName');

          final uploadTask = storageReference.putFile(file1);
          await uploadTask.whenComplete(() => null);

          final imageUrl = await storageReference.getDownloadURL();

          payload['blood_image'] = imageUrl;
        } else {
          logError("Error: File at '${payload['image']}' doesn't exist.");
          // Show an error message to the user
        }
      } else {
        // Handle case where picture path is null or empty
        logError("Error: Picture path is null or empty.");
      }
      payload['createdAt'] = FieldValue.serverTimestamp();

      // One write, so a request can't be left behind without its taker_id
      await docRef.set({...payload, 'taker_id': docRef.id});
      return true;
    } catch (error) {
      rethrow;
    }
  }

  /// Donors with this blood group, or all of them when it is empty.
  Future<List<UserModel>> getUserData(String blood) async {
    Query<Map<String, dynamic>> donors = FirebaseFirestore.instance
        .collection('users')
        .where('type', isEqualTo: 'donor');
    if (blood.isNotEmpty) {
      donors = donors.where('bloodgroup', isEqualTo: blood);
    }
    final List<UserModel> userList = [];
    for (final doc in (await donors.get()).docs) {
      try {
        userList.add(UserModel.fromJson(doc.data()));
      } catch (e) {
        // One incomplete account must not hide all the others
        logError('Skipping donor ${doc.id}: $e');
      }
    }
    return userList;
  }

  Future<List<UserLocationModel>> getDonorLocations() async {
    try {
      List<UserLocationModel> userLocationList = [];

      QuerySnapshot chatQuerySnapshot =
          await FirebaseFirestore.instance.collection('donor_location').get();

      if (chatQuerySnapshot.docs.isNotEmpty) {
        for (var doc in chatQuerySnapshot.docs) {
          userLocationList.add(
              UserLocationModel.fromJson((doc.data() as Map<String, dynamic>)));
        }
      } else {
        logError('data not found!');
      }

      return userLocationList;
    } catch (e) {
      rethrow;
    }
  }
}
