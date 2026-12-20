import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/chat/data/models/chat_accept_model.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/controllers/message_controller.dart';
import 'package:blood_donor/features/dashboard/chat/presentation/screens/hero_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// How message times are stored.
final DateFormat _storedTime = DateFormat('dd-MM-yyyy h.mm a');

class MessageScreen extends StatefulWidget {
  final ChatAcceptModel chatModel;
  const MessageScreen({super.key, required this.chatModel});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen>
    with WidgetsBindingObserver {
  Stream<QuerySnapshot>? _messages;
  Stream<bool>? _online;
  bool _sending = false;

  ChatAcceptModel get chat => widget.chatModel;
  bool get _isDonor => UserController.to.userModel!.type == 'donor';
  String get _name => _isDonor ? chat.takerName : chat.donorName;
  String get _image => _isDonor ? chat.takerImage : chat.donorImage;
  String get _email => _isDonor ? chat.takerEmail : chat.donorEmail;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      UserController.to.updateAppStatus(false);
    } else if (state == AppLifecycleState.resumed) {
      UserController.to.updateAppStatus(true);
    }
  }

  Future<void> _send(MessageController controller) async {
    final String text = controller.message.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      controller.latestMessageId = await controller.getLatestMessageID() + 1;
      final bool sent = await controller.sendMessage({
        // Stored the other way round: receiver_email is who wrote the message
        'sender_email': _email,
        'receiver_email': _isDonor ? chat.donorEmail : chat.takerEmail,
        'sender_id': chat.donorId,
        'receiver_id': chat.takerId,
        'content': text,
        'time': _storedTime.format(DateTime.now()),
        'index': controller.latestMessageId
      });
      if (!sent) return; // Keeps the text, to try again
      controller.message.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
    await controller.sendNotificationsToUser(_email);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MessageController>(
      init: MessageController(payload: chat),
      builder: (controller) {
        _messages ??= controller.getMessagesList(chat.donorId, chat.takerId);
        _online ??=
            controller.getOnlineOffline(chat.donorEmail, chat.takerEmail);
        return Scaffold(
          body: SafeArea(
            child: Column(children: [
              _header(controller),
              const Divider(height: 1),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _messages,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final List<Map<String, dynamic>> messages = [
                      for (final doc in snapshot.data?.docs ?? const [])
                        if ((doc.data() as Map<String, dynamic>)['index'] !=
                            null)
                          doc.data() as Map<String, dynamic>
                    ]..sort((a, b) => b['index'].compareTo(a['index']));
                    if (messages.isEmpty) {
                      return SingleChildScrollView(
                        reverse: true,
                        child: EmptyView(
                            title: 'Say hello to $_name',
                            message:
                                'Agree on the hospital and the time here.'),
                      );
                    }
                    return MessageList(
                        messages: messages,
                        myEmail: UserController.to.userModel!.email,
                        scrollController: controller.scrollController);
                  },
                ),
              ),
              _composer(controller),
            ]),
          ),
        );
      },
    );
  }

  Widget _header(MessageController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: Row(children: [
        DropIcon(Icons.arrow_back_rounded,
            size: 44,
            tooltip: 'Back',
            onTap: () => Navigator.maybePop(context)),
        const SizedBox(width: 12),
        Pressable(
          semanticLabel: 'Photo of $_name',
          onTap: () =>
              openPage(context, HeroScreen(image: _image, name: _name)),
          child: Hero(
              tag: 'profile-image',
              child: DropAvatar(url: _image, name: _name, size: 46)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StreamBuilder<bool>(
            stream: _online,
            builder: (context, snapshot) {
              final bool online = snapshot.data ?? false;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_name,
                      style: AppText.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Row(children: [
                    if (online) ...[
                      const SizedBox(
                          width: 26,
                          child:
                              PulseLine(height: 14, beats: 1, strokeWidth: 1.5)),
                      const SizedBox(width: 6),
                    ],
                    Text(online ? 'Online' : 'Offline',
                        style: AppText.caption.copyWith(
                            color:
                                online ? AppColors.red : AppColors.inkSoft)),
                  ]),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Pressable(
          semanticLabel: 'Open WhatsApp',
          onTap: () => controller
              .openWhatsApp(_isDonor ? chat.takerNumber : chat.donorNumber),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.blush, borderRadius: dropRadius(22)),
            child: const FaIcon(FontAwesomeIcons.whatsapp,
                size: 20, color: AppColors.red),
          ),
        ),
      ]),
    );
  }

  Widget _composer(MessageController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: TextField(
            controller: controller.message,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            style: AppText.body,
            decoration: appInputDecoration(hint: 'Write a message'),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          semanticLabel: 'Send message',
          onTap: () => _send(controller),
          child: Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.red, borderRadius: dropRadius(27)),
            child: _sending
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: AppColors.white))
                : const Icon(Icons.send_rounded,
                    color: AppColors.white, size: 22),
          ),
        ),
      ]),
    );
  }
}

/// Newest message at the bottom, with the day written between days.
class MessageList extends StatelessWidget {
  /// Newest first.
  final List<Map<String, dynamic>> messages;
  final String myEmail;
  final ScrollController? scrollController;
  const MessageList(
      {super.key,
      required this.messages,
      required this.myEmail,
      this.scrollController});

  static DateTime? _when(Map<String, dynamic> message) {
    try {
      return _storedTime.parse(message['time']);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      itemCount: messages.length,
      itemBuilder: (_, index) {
        final Map<String, dynamic> message = messages[index];
        final DateTime? when = _when(message);
        final DateTime? before = index + 1 < messages.length
            ? _when(messages[index + 1])
            : null;
        final bool newDay =
            when != null && !DateUtils.isSameDay(when, before);
        return Column(children: [
          if (newDay)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                  DateUtils.isSameDay(when, DateTime.now())
                      ? 'Today'
                      : DateFormat('d MMM yyyy').format(when),
                  style: AppText.caption),
            ),
          Reveal(
            key: ValueKey(message['index']),
            child: _Bubble(
              text: '${message['content'] ?? ''}',
              time: when == null
                  ? '${message['time'] ?? ''}'
                  : DateFormat('h:mm a').format(when),
              isMe: message['receiver_email'] == myEmail,
            ),
          ),
        ]);
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  const _Bubble({required this.text, required this.time, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .76),
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 9),
        decoration: BoxDecoration(
          color: isMe ? AppColors.red : AppColors.blush,
          borderRadius: dropRadius(20,
              tip: isMe ? Alignment.bottomRight : Alignment.bottomLeft),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text,
                style: AppText.body.copyWith(
                    color: isMe ? AppColors.white : AppColors.ink)),
            const SizedBox(height: 3),
            Text(time,
                style: AppText.caption.copyWith(
                    fontSize: 12,
                    color: isMe ? AppColors.white : AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }
}
