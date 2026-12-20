import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/chat/data/models/chat_accept_model.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/controllers/chat_controller.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/screens/message_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDonor = UserController.to.userModel!.type == 'donor';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GetBuilder<ChatController>(
          init: ChatController(),
          builder: (controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Text('Chats',
                    style: AppText.display.copyWith(fontSize: 28)),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.red,
                  onRefresh: isDonor
                      ? controller.getDonorChatList
                      : controller.getTakerChatList,
                  child: controller.chatList.isEmpty
                      ? controller.isLoading
                          ? const SkeletonList(itemHeight: 76)
                          : RefreshableEmpty(
                              title: 'No chats yet',
                              message: isDonor
                                  ? 'Ask to chat on a request in the feed. The chat opens here once it is accepted.'
                                  : 'Accept a chat request in the feed and the chat opens here.',
                            )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: controller.chatList.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, indent: 72),
                          itemBuilder: (_, index) => Reveal(
                            index: index,
                            child: _ChatRow(
                                chat: controller.chatList[index],
                                isDonor: isDonor),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  final ChatAcceptModel chat;
  final bool isDonor;
  const _ChatRow({required this.chat, required this.isDonor});

  @override
  Widget build(BuildContext context) {
    final String name = isDonor ? chat.takerName : chat.donorName;
    return Pressable(
      onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(builder: (_) => MessageScreen(chatModel: chat))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: PersonHeader(
          name: name,
          imageUrl: isDonor ? chat.takerImage : chat.donorImage,
          caption: isDonor ? 'Needs blood' : 'Donor',
          avatarSize: 56,
          trailing: Text(chat.time, style: AppText.caption),
        ),
      ),
    );
  }
}
