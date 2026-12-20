import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/feed_taker_model.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/feed_controller.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/screens/map_on_screen.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:blood_donor/features/dashboard/widgets/cnic_gate.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Open requests near the donor, the most urgent first.
class FeedsScreen extends StatelessWidget {
  const FeedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FeedController>(
      init: FeedController(),
      builder: (controller) {
        final bool searching =
            controller.searchController.text.trim().isNotEmpty;
        final List<FeedTakerModel> takers =
            searching ? controller.filterList : controller.takerList;
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.filterUsers,
              textInputAction: TextInputAction.search,
              style: AppText.body,
              decoration: appInputDecoration(
                  hint: 'Search by name or blood group',
                  icon: Icons.search_rounded),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.red,
              onRefresh: controller.getTakerData,
              child: controller.isLoading
                  ? const SkeletonList(itemHeight: 230)
                  : takers.isEmpty
                      ? RefreshableEmpty(
                          title: searching
                              ? 'No request matches'
                              : 'Nobody is waiting nearby',
                          message: searching
                              ? 'Try another name or blood group.'
                              : 'You see requests within 50 km of you. Pull down to check again.',
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: takers.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, index) => Reveal(
                            key: ValueKey(
                                '${takers[index].takerId}-${takers[index].createdAt}'),
                            index: index,
                            child: _FeedTicket(
                                taker: takers[index], controller: controller),
                          ),
                        ),
            ),
          ),
        ]);
      },
    );
  }
}

class _FeedTicket extends StatefulWidget {
  final FeedTakerModel taker;
  final FeedController controller;
  const _FeedTicket({required this.taker, required this.controller});

  @override
  State<_FeedTicket> createState() => _FeedTicketState();
}

class _FeedTicketState extends State<_FeedTicket> {
  FeedTakerModel get taker => widget.taker;
  FeedController get controller => widget.controller;

  /// Whether these two already have a chat. Null while it is being checked.
  bool? _hasChat;

  @override
  void initState() {
    super.initState();
    _checkChat();
  }

  Future<void> _checkChat() async {
    final bool result = await controller.checkChatBox({
      'senderEmail': taker.email,
      'recipientEmail': UserController.to.userModel!.email,
    });
    if (mounted) setState(() => _hasChat = result);
  }

  Future<void> _askToChat() async {
    final UserModel user = UserController.to.userModel!;
    if (user.type != 'donor') {
      return AppSnack.info('Only donors can ask to chat.');
    }
    final bool sent = await controller.sendChatRequest({
      'sender_id': user.id,
      'senderEmail': user.email,
      'senderName': '${user.firstname} ${user.lastname}',
      'senderNumber': user.phonenumber,
      'recipientEmail': taker.email,
      'recipientNumber': taker.number,
      'receiverimage': taker.image,
      'receiver_id': taker.takerId,
      'name': taker.name,
      'image': user.image,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
    if (sent) {
      controller.sendNotification(taker.email ?? '', wantsToChat: true);
    }
  }

  Future<void> _accept() async {
    final UserModel user = UserController.to.userModel!;
    if (user.bloodgroup != taker.blood) {
      return AppSnack.info(
          'This patient needs ${taker.blood}. Your blood group is ${user.bloodgroup}.');
    }
    final bool? verified =
        await controller.checkUserCnicVerification(user.email);
    if (!mounted || verified == null) return;
    if (!verified) {
      showCnicRequired(context);
      return;
    }
    if (user.type != 'donor') {
      return AppSnack.info('Switch to your donor account to give blood.');
    }
    if (controller.isAvailability == true) {
      return AppSnack.info(
          'You donated recently. Wait 90 days after a donation before giving blood again.');
    }
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => MapOnDonator(
          payload: {
            'id': '',
            'takerid': taker.takerId,
            'fullname': taker.name,
            'image': taker.image,
            'email': taker.email,
            'hospitalname': taker.hospitalName,
            'date': taker.date,
            'time': taker.time,
            'location': taker.location,
            'note': taker.note,
            'blood': taker.blood,
            'blood_image': taker.bloodImage,
            'unit': taker.unit,
            'phone_number': taker.number,
            'situation': taker.situation,
            'bloodtype': taker.bloodType,
            'donor_name': '${user.firstname} ${user.lastname}',
            'donor_email': user.email,
            'donor_number': user.phonenumber,
            'donor_image': user.image,
            'donor_blood': user.bloodgroup,
            'received_status': false,
            'status': false,
            'taker_received_status': false,
            'is_delete': false
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool matches =
        taker.blood == UserController.to.userModel!.bloodgroup;
    return RequestTicket(
      name: taker.name ?? '',
      image: taker.image,
      group: taker.blood ?? '',
      hospital: taker.hospitalName ?? '',
      location: taker.location ?? '',
      when: formatWhen(taker.date, taker.time),
      note: taker.note,
      situation: taker.situation,
      actions: [
        AppButton(
          matches ? 'Accept request' : 'Needs ${taker.blood} donor',
          compact: true,
          style: matches ? AppButtonStyle.filled : AppButtonStyle.soft,
          onPressed: _accept,
        ),
        AppButton(
          _hasChat == true ? 'Open chat' : 'Ask to chat',
          compact: true,
          icon: Icons.chat_bubble_outline_rounded,
          style: AppButtonStyle.outline,
          onPressed: _hasChat == null
              ? null
              : _hasChat!
                  ? () => context
                      .findAncestorStateOfType<DashboardState>()
                      ?.navigateToChatTab()
                  : _askToChat,
        ),
      ],
    );
  }
}
