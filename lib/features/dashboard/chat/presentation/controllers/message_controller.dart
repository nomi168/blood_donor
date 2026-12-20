import 'package:blood_donor/core/utils/push.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/common/ui/feedback.dart';

import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/chat/data/models/chat_accept_model.dart';
import 'package:blood_donor/features/dashboard/chat/domain/chat_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class MessageController extends GetxController {
  final ChatAcceptModel payload;

  MessageController({required this.payload});
  final ChatRepository _chatRepository = ChatRepository();
  final ScrollController scrollController = ScrollController();
  final TextEditingController message = TextEditingController();
  final FocusNode nosw = FocusNode();
  bool useractive = false;

  int latestMessageId = 0;

  @override
  void onInit() {
    latestMeessageId();
    // getMessagesList(payload.donorId, payload.takerId);

    super.onInit();
  }

  Future<void> latestMeessageId() async {
    latestMessageId = await getLatestMessageID();
    update();
  }

  Future<void> openWhatsApp(String number) async {
    // WhatsApp needs the country code: 0300... becomes 92300...
    final String digits = number.replaceAll(RegExp(r'\D'), '');
    final String full = digits.startsWith('00')
        ? digits.substring(2)
        : digits.startsWith('0')
            ? '92${digits.substring(1)}'
            : digits;
    if (!await launchUrl(Uri.parse('https://wa.me/$full'),
        mode: LaunchMode.externalApplication)) {
      AppSnack.error('WhatsApp could not be opened.');
    }
  }

  Future<void> sendNotificationsToUser(String email) async {
    final sender = UserController.to.userModel;
    if (sender == null) return;
    await Push.sendToEmail(email,
        title: 'New message',
        body: (_) =>
            'You have a new message from ${sender.firstname} ${sender.lastname}',
        type: 'chat');
  }


  Future<int> getLatestMessageID() async {
    try {
      return await _chatRepository.getLatestMessageID();
    } catch (e) {
      Helper.handleError(e, 'Error while getting message id!');
      // Starting again at 0 would put the next message at the top
      return latestMessageId;
    }
  }

  Stream<QuerySnapshot> getMessagesList(String senderId, String receiverId) {
    try {
      return _chatRepository.getMessagesList(senderId, receiverId);
    } catch (e) {
      Helper.handleError(e, 'Error while getting message list!');
      return Stream.empty();
    }
  }

  Stream<bool> getOnlineOffline(String senderEmail, String receiverEmail) {
    try {
      return _chatRepository.getOnlineOffline(senderEmail, receiverEmail);
    } catch (e) {
      Helper.handleError(e, 'Error while online and offline user!');
      return Stream.value(false);
    }
  }

  Future<bool> sendMessage(dynamic payload) async {
    try {
      await _chatRepository.sendMessage(payload);
      return true;
    } catch (e) {
      Helper.handleError(e, 'Error while sending message!');
      return false;
    }
  }
}
