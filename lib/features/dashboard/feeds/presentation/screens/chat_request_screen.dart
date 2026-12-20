import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/chat_request_model.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/chat_request_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatRequestScreen extends StatelessWidget {
  const ChatRequestScreen({super.key});

  Future<void> _reject(
      ChatRequestController controller, ChatRequestModel chat) async {
    try {
      await controller.deleteChatRequest(chat.senderEmail ?? '');
    } catch (_) {
      return; // The controller has shown why
    }
    controller.chatRequestList.remove(chat);
    controller.update();
  }

  Future<void> _accept(
      ChatRequestController controller, ChatRequestModel chat) async {
    final DateTime now = DateTime.now();
    final bool accepted;
    try {
      accepted = await controller.acceptChatRequest({
        'id': '',
        'taker_id': chat.receiverId,
        'taker_number': chat.recipientNumber,
        'taker_email': chat.recipientEmail,
        'taker_image': chat.receiverImage,
        'taker_name': chat.name,
        'date': DateFormat('MM-dd-yyyy').format(now),
        'time': DateFormat('h:mm a').format(now),
        'donor_id': chat.senderId,
        'donor_number': chat.senderNumber,
        'donor_email': chat.senderEmail,
        'donor_name': chat.senderName,
        'donor_image': chat.image,
      });
      // Also when they already had a chat, or it would stay here for ever
      await controller.updateChatRequest(
          chat.senderEmail ?? '', chat.recipientEmail ?? '');
    } catch (_) {
      return; // The controller has shown why
    }
    controller.chatRequestList.remove(chat);
    controller.update();
    if (accepted) AppSnack.success('You can now chat with ${chat.senderName}.');
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatRequestController>(
      init: ChatRequestController(),
      builder: (controller) => RefreshIndicator(
        color: AppColors.red,
        onRefresh: controller.getChatRequestList,
        child: controller.isLoading
            ? const SkeletonList(itemHeight: 140)
            : controller.chatRequestList.isEmpty
                ? const RefreshableEmpty(
                    title: 'No chat requests',
                    message:
                        'When someone wants to talk to you about a donation, you can answer them here.',
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: controller.chatRequestList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, index) {
                      final ChatRequestModel chat =
                          controller.chatRequestList[index];
                      return Reveal(
                        index: index,
                        // The sharp corner points at the sender, like a bubble
                        child: AppCard(
                          tip: Alignment.topLeft,
                          child: Column(children: [
                            PersonHeader(
                                name: chat.senderName ?? '',
                                imageUrl: chat.image,
                                caption: 'wants to chat with you',
                                avatarSize: 56),
                            const SizedBox(height: 16),
                            Row(children: [
                              Expanded(
                                child: AppButton('Reject',
                                    compact: true,
                                    style: AppButtonStyle.soft,
                                    onPressed: () => _reject(controller, chat)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton('Accept',
                                    compact: true,
                                    onPressed: () => _accept(controller, chat)),
                              ),
                            ]),
                          ]),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
