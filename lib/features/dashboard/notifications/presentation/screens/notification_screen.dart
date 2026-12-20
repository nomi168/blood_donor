import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/services/notification_storage.dart';
import 'package:blood_donor/features/dashboard/notifications/data/model/notificationModel.dart';
import 'package:blood_donor/features/dashboard/notifications/presentation/constroller/notification_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    NotificationsProvider.to.loadNotifications();
  }

  /// Storage works with the position in the full list, not the filtered one.
  int _indexOf(NotificationModel notification) =>
      NotificationsProvider.to.notifications.indexOf(notification);

  Future<void> _open(NotificationModel notification) async {
    final int index = _indexOf(notification);
    final bool unread = !notification.read;
    setState(() => notification.read = true);
    showDialog(
      context: context,
      builder: (dialog) => AppDialog(
        icon: Icons.notifications_none_rounded,
        title: notification.title,
        message: '${notification.content}\n\n${_when(notification)}',
        actions: [
          AppButton('Close', onPressed: () => Navigator.pop(dialog)),
        ],
      ),
    );
    if (unread && index >= 0) await NotificationStorage.markAsRead(index);
  }

  Future<void> _remove(NotificationModel notification) async {
    final int index = _indexOf(notification);
    if (index < 0) return;
    setState(
        () => NotificationsProvider.to.notifications.remove(notification));
    await NotificationStorage.removeNotification(index);
  }

  static String _when(NotificationModel notification) {
    final DateTime? time = notification.timeSpan;
    if (time == null) return '';
    final String clock = DateFormat('h:mm a').format(time);
    return DateUtils.isSameDay(time, DateTime.now())
        ? 'Today, $clock'
        : '${DateFormat('d MMM yyyy').format(time)}, $clock';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Notifications'),
      body: SafeArea(
        child: GetBuilder<NotificationsProvider>(builder: (provider) {
          final int unread =
              provider.notifications.where((n) => !n.read).length;
          final List<NotificationModel> shown = [
            for (final NotificationModel n in provider.notifications)
              if (!_unreadOnly || !n.read) n
          ];
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: SegmentedDrops(
                options: ['All', unread > 0 ? 'Unread ($unread)' : 'Unread'],
                selected: _unreadOnly ? 1 : 0,
                onSelected: (index) => setState(() => _unreadOnly = index == 1),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyView(
                      title: _unreadOnly
                          ? 'You are all caught up'
                          : 'No notifications yet',
                      message:
                          'New blood requests, replies and messages will show up here.')
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: shown.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) => Reveal(
                        key: ObjectKey(shown[index]),
                        index: index,
                        child: Dismissible(
                          key: ObjectKey(shown[index]),
                          onDismissed: (_) => _remove(shown[index]),
                          background: const _DeleteBackground(
                              alignment: Alignment.centerLeft),
                          secondaryBackground: const _DeleteBackground(
                              alignment: Alignment.centerRight),
                          child: _NotificationCard(
                              notification: shown[index],
                              when: _when(shown[index]),
                              onTap: () => _open(shown[index])),
                        ),
                      ),
                    ),
            ),
          ]);
        }),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  final Alignment alignment;
  const _DeleteBackground({required this.alignment});

  @override
  Widget build(BuildContext context) => Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration:
            BoxDecoration(color: AppColors.red, borderRadius: dropRadius(22)),
        child:
            const Icon(Icons.delete_outline_rounded, color: AppColors.white),
      );
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final String when;
  final VoidCallback onTap;
  const _NotificationCard(
      {required this.notification, required this.when, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool unread = !notification.read;
    return AppCard(
      onTap: onTap,
      color: unread ? AppColors.blush : AppColors.white,
      padding: const EdgeInsets.all(16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropIcon(Icons.water_drop_outlined, size: 42, filled: unread),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(fontSize: 16)),
              const SizedBox(height: 3),
              Text(notification.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(fontSize: 15)),
              const SizedBox(height: 6),
              Text(when, style: AppText.caption),
            ],
          ),
        ),
      ]),
    );
  }
}
