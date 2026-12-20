import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// "20 Dec 2026" from an ISO date, or the original text if it isn't a date.
String formatDay(String? value) {
  final DateTime? date = DateTime.tryParse(value ?? '');
  return date == null ? (value ?? '') : DateFormat('d MMM yyyy').format(date);
}

/// Date and time of a request on one line.
String formatWhen(String? date, String? time) =>
    [formatDay(date), time ?? ''].where((part) => part.isNotEmpty).join(', ');

bool isCritical(String? situation) => situation == 'critical';

/// A blood request in any list: home, feed, accepted requests.
class RequestTicket extends StatelessWidget {
  final String name;
  final String? image;
  final String group;
  final String hospital;
  final String location;
  final String when;
  final String? situation;
  final String? note;
  final bool muted;
  final String? caption;
  final String? tabCaption;
  final Widget? trailing;
  final List<Widget> actions;
  final VoidCallback? onTap;
  const RequestTicket(
      {super.key,
      required this.name,
      this.image,
      required this.group,
      required this.hospital,
      required this.location,
      required this.when,
      this.situation,
      this.note,
      this.muted = false,
      this.caption,
      this.tabCaption = 'needed',
      this.trailing,
      this.actions = const [],
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return BloodTicket(
      group: group,
      tabCaption: tabCaption,
      urgent: isCritical(situation),
      muted: muted,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PersonHeader(
            name: name,
            imageUrl: image,
            caption: caption,
            trailing: trailing,
          ),
          const SizedBox(height: 6),
          InfoLine(Icons.local_hospital_outlined, hospital,
              color: AppColors.ink),
          InfoLine(Icons.location_on_outlined, location),
          InfoLine(Icons.schedule_rounded, when),
          if (note != null) InfoLine(Icons.notes_rounded, note!),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final (int index, Widget action) in actions.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              action,
            ],
          ],
        ],
      ),
    );
  }
}
