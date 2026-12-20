import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/common/ui/feedback.dart';

import 'package:blood_donor/core/utils/accept_request.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/request_expiry.dart';
import 'package:blood_donor/core/utils/donation_cooldown.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/chat_request_model.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/feed_taker_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RemoteFeedDatasource {
  RemoteFeedDatasource._privateController();
  static final RemoteFeedDatasource _remoteFeedDatasource =
      RemoteFeedDatasource._privateController();
  factory RemoteFeedDatasource() {
    return _remoteFeedDatasource;
  }

  Future<List<FeedTakerModel>> getFeedTakerData() async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('taker')
          .where('status', isEqualTo: false)
          .get();

      List<FeedTakerModel> takerList = [];

      if (querySnapshot.docs.isNotEmpty) {
        for (var doc in querySnapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['email'] != UserController.to.userModel?.email) {
            takerList.add(FeedTakerModel.fromJson(data));
          }
        }
      } else {
        // showCustomSnackBar(navigatorKey.currentContext!,
        //     message: 'No data found!');
      }

      return takerList;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> sendChatRequest(Map<String, dynamic> payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      final QuerySnapshot senderSnapshot = await _firestore
          .collection('chat_request')
          .where('senderEmail', isEqualTo: payload['senderEmail'])
          .where('recipientEmail', isEqualTo: payload['recipientEmail'])
          .get();

      if (senderSnapshot.docs.isNotEmpty) {
        AppSnack.info("You have already asked to chat with ${payload['name']}.");

        return false;
      }

      await _firestore.collection('chat_request').add(payload);
      AppSnack.success("Your chat request has been sent.");

      return true;
    } catch (error) {
      rethrow;
    }
  }

  /// Tells [email] that the user has accepted their request, or with
  /// [wantsToChat] that the user would like to talk to them.
  Future<void> sendNotification(String email,
      {bool wantsToChat = false}) async {
    final user = UserController.to.userModel!;
    final String name = '${user.firstname} ${user.lastname}';
    await Push.sendToEmail(email,
        title: wantsToChat ? 'Chat request' : 'Blood Request Accepted',
        body: (_) => wantsToChat
            ? '$name wants to chat with you about your blood request.'
            : 'Good news! $name has accepted your blood request.',
        type: wantsToChat
            ? 'chat_request_notification'
            : 'blood_accept_notification');
  }

  Future<bool?> getavailableDonor(String email) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('available_donor')
          .where('email', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return isInDonationCooldown(
            querySnapshot.docs.first.data() as Map<String, dynamic>);
      } else {
        // showCustomSnackBar(navigatorKey.currentContext!,
        //     message: 'User not found with email: $email');
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ChatRequestModel>> getChatRequestData() async {
    try {
      List<ChatRequestModel> chatList = [];
      String email = UserController.to.userModel!.email;

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('chat_request')
          .where('status', isEqualTo: 'pending')
          .where('recipientEmail', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        chatList = [
          for (final doc in querySnapshot.docs)
            ChatRequestModel.fromJson(doc.data() as Map<String, dynamic>)
        ];
      } else {
        // showCustomSnackBar(navigatorKey.currentContext!,
        //     message: 'No pending chat requests found');
      }

      return chatList;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteChatRequest(String email) async {
    try {
      String userEmail = UserController.to.userModel!.email;

      // Query for both sender-recipient combinations
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('chat_request')
          .where('status', isEqualTo: 'pending')
          .where('senderEmail', whereIn: [userEmail, email]).where(
              'recipientEmail',
              whereIn: [userEmail, email]).get();

      if (snapshot.docs.isEmpty) {
        // showCustomSnackBar(navigatorKey.currentContext!,
        //     message: 'No pending requests found!');

        return;
      }

      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (var doc in snapshot.docs) {
        // Optional: confirm the direction is correct
        final sender = doc['senderEmail'];
        final recipient = doc['recipientEmail'];
        if ((sender == userEmail && recipient == email) ||
            (sender == email && recipient == userEmail)) {
          batch.delete(doc.reference);
        }
      }

      await batch.commit();

      logSuccess("Pending requests deleted successfully.");
    } catch (e) {
      rethrow;
    }
  }

  // Future<void> deleteRequest(String email) async {
  //   try {
  //     String userEmail = UserController.to.userModel!.email.toString();
  //     QuerySnapshot querySnapshot = await FirebaseFirestore.instance
  //         .collection('chat_request')
  //         .where('status', isEqualTo: 'pending')
  //         .where('recipientEmail', isEqualTo: userEmail)
  //         .where('senderEmail', isEqualTo: email)
  //         .get();
  //     QuerySnapshot querySnapshot1 = await FirebaseFirestore.instance
  //         .collection('chat_request')
  //         .where('status', isEqualTo: 'pending')
  //         .where('recipientEmail', isEqualTo: email)
  //         .where('senderEmail', isEqualTo: userEmail)
  //         .get();

  //     if (querySnapshot.docs.isNotEmpty) {
  //       for (var doc in querySnapshot.docs) {
  //         await FirebaseFirestore.instance
  //             .collection('chat_request')
  //             .doc(doc.id)
  //             .delete();
  //       }
  //       print("Pending requests deleted successfully.");
  //     } else if (querySnapshot1.docs.isNotEmpty) {
  //       for (var doc in querySnapshot1.docs) {
  //         await FirebaseFirestore.instance
  //             .collection('chat_request')
  //             .doc(doc.id)
  //             .delete();
  //       }
  //       print("Pending requests deleted successfully.");
  //     } else {
  //       print("No pending requests found.");
  //     }
  //   } catch (e) {
  //     print('Error updating or deleting user: $e');
  //   }
  // }

  Future<bool> acceptChatRequest(Map<String, dynamic> payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('chat_accept')
          .where('donor_email', isEqualTo: payload['donor_email'])
          .where('taker_email', isEqualTo: payload['taker_email'])
          .get();

      QuerySnapshot querySnapshot1 = await FirebaseFirestore.instance
          .collection('chat_accept')
          .where('donor_email', isEqualTo: payload['taker_email'])
          .where('taker_email', isEqualTo: payload['donor_email'])
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        AppSnack.error("This person is already in chat.");

        return false;
      } else if (querySnapshot1.docs.isNotEmpty) {
        AppSnack.error("This person is already in chat.");
        return false;
      } else {
        // If senderEmail does not exist, send chat request
        DocumentReference docRef =
            await _firestore.collection('chat_accept').add(payload);
        String documentId = docRef.id;

        await docRef.update({
          'id': documentId,
        });
        aceeptingNotification(payload['donor_email']);

        // // Call function to send request (not sure about this function)
        // AcceptRequest(senderemail);
        return true;
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updateChatRequest(
      String senderEmail, String recipientEmail) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      final QuerySnapshot requests = await _firestore
          .collection('chat_request')
          .where('senderEmail', isEqualTo: senderEmail)
          .where('recipientEmail', isEqualTo: recipientEmail)
          .get();

      for (final doc in requests.docs) {
        await doc.reference.update({'status': 'accepting'});
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<void> aceeptingNotification(String email) async {
    await Push.sendToEmail(email,
        title: 'Request Accept', body: (_) => 'You have in Chat.');
  }

  Future<void> deleteExpiredRequests() => closeExpiredRequests();

  Future<void> updateAppStatus(bool isActive) async {
    try {
      String userEmail = UserController.to.userModel!.email;
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        String userId = querySnapshot.docs.first.id;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({'status': isActive});
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<AcceptResult> aceeptDonationRequest(Map<String, dynamic> payload) =>
      acceptRequest(payload);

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

  Future<bool> checkChatBox(Map<String, dynamic> payload) async {
    try {
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      final QuerySnapshot senderSnapshot = await _firestore
          .collection('chat_request')
          .where('senderEmail', isEqualTo: payload['senderEmail'])
          .where('recipientEmail', isEqualTo: payload['recipientEmail'])
          .where('status', isEqualTo: 'accepting')
          .get();

      if (senderSnapshot.docs.isNotEmpty) {
        return true;
      } else {
        final QuerySnapshot senderSnapshot1 = await _firestore
            .collection('chat_request')
            .where('senderEmail', isEqualTo: payload['recipientEmail'])
            .where('recipientEmail', isEqualTo: payload['senderEmail'])
            .where('status', isEqualTo: 'accepting')
            .get();
        if (senderSnapshot1.docs.isNotEmpty) {
          return true;
        } else {
          return false;
        }
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<String?> getDonorCurrentLocation(String donorEmail) async {
    try {
      // Step 1: Fetch user document ID based on email
      QuerySnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: donorEmail)
          .get();

      if (userSnapshot.docs.isEmpty) {
        logError('User not found');
        return null;
      }

      String userId = userSnapshot.docs.first.id;

      QuerySnapshot locationSnapshot = await FirebaseFirestore.instance
          .collection('donor_location')
          .where('user_id', isEqualTo: userId)
          .get();

      if (locationSnapshot.docs.isNotEmpty) {
        return locationSnapshot.docs.first['donor_location'] as String?;
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<FeedTakerModel>> getTakerList() async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('taker')
          .where('email', isEqualTo: UserController.to.userModel!.email)
          .get();

      List<FeedTakerModel> takerList = [];

      if (querySnapshot.docs.isNotEmpty) {
        for (var doc in querySnapshot.docs) {
          takerList
              .add(FeedTakerModel.fromJson(doc.data() as Map<String, dynamic>));
        }
      } else {
        // showCustomSnackBar(navigatorKey.currentContext!,
        //     message: 'No data found!');
      }

      return takerList;
    } catch (e) {
      rethrow;
    }
  }

  /// Closes the user's open request [takerId]. A donor who has accepted it and
  /// hasn't given blood yet is released.
 
Future<bool> deleteBloodRequest(String? takerId) async {
  try {
    final firestore = FirebaseFirestore.instance;

    final requests = await firestore
        .collection('taker')
        .where(
          'email',
          isEqualTo: UserController.to.userModel!.email,
        )
        .where('status', isEqualTo: false)
        .get();

    if (requests.docs.isEmpty) return false;

    // Find matching request without firstWhere/orElse
    QueryDocumentSnapshot<Map<String, dynamic>>? request;

    for (final doc in requests.docs) {
      if (doc.data()['taker_id'] == takerId) {
        request = doc;
        break;
      }
    }

    if (request == null) return false;

    await request.reference.update({
      'status': true,
    });

    if (takerId == null) return true;

    final accepted = await firestore
        .collection('acceptdonation')
        .where('takerid', isEqualTo: takerId)
        .where('is_delete', isEqualTo: false)
        .get();

    for (final doc in accepted.docs) {
      if (doc.data()['status'] == true) continue;

      await doc.reference.update({
        'is_delete': true,
        'received_status': true,
        'taker_received_status': true,
      });
    }

    return true;
  } catch (e) {
    logError('Delete blood request error: $e');
    return false;
  }
}

  //   Future<void> checkAvailabilityDonor() async {
  //   final firestore = FirebaseFirestore.instance;

  //   // Calculate the timestamp for 2 minutes ago
  //   DateTime twoMinutesAgo = DateTime.now().subtract(Duration(minutes: 2));
  //   Timestamp twoMinutesAgoTimestamp = Timestamp.fromDate(twoMinutesAgo);

  //   // Get all donors added more than 2 minutes ago
  //   QuerySnapshot querySnapshot = await firestore
  //       .collection('available_donor')
  //       .where('createdAt', isLessThanOrEqualTo: twoMinutesAgoTimestamp)
  //       .get();

  //   // Update the status of each expired document to 'false'
  //   for (var doc in querySnapshot.docs) {
  //     await firestore.collection('available_donor').doc(doc.id).update({
  //       'status': false,
  //     });
  //   }
  // }
}
