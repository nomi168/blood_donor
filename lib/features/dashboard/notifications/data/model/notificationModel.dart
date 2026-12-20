import 'package:blood_donor/features/dashboard/notifications/presentation/enum/notification_enum.dart';

class NotificationModel {
  late int id = 0;
  late NotificationType notificationType;
  late String title;
  late String content;
  int? orderId;
  DateTime? timeSpan;
  bool read = false;

  NotificationModel(
      {required this.notificationType,
      required this.id,
      required this.title,
      required this.content,
      this.orderId,
      this.timeSpan});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    notificationType =
        NotificationType.values.asNameMap()[json['notificationType']] ??
            NotificationType.order;
    title = json['title'] ?? '';
    content = json['content'] ?? '';
    orderId = json['orderId'];
    read = json['read'] ?? false;
    timeSpan = DateTime.tryParse('${json['timeSpan']}') ?? DateTime.now();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['notificationType'] = notificationType.name;
    data['title'] = title;
    data['content'] = content;
    data['orderId'] = orderId;
    data['read'] = read;
    data['timeSpan'] = timeSpan.toString();
    return data;
  }
}
