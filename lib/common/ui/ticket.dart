import 'package:blood_donor/common/ui/motion.dart';
import 'package:blood_donor/common/ui/widgets.dart';
import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A blood request drawn like the label on a blood bag: the group in large
/// type on a red tab, a tear line, then the details.
class BloodTicket extends StatelessWidget {
  final String group;
  final String? tabCaption;
  final Widget child;
  final VoidCallback? onTap;
  final bool urgent;

  /// Greyed out, for requests that are over.
  final bool muted;
  const BloodTicket(
      {super.key,
      required this.group,
      required this.child,
      this.tabCaption,
      this.onTap,
      this.urgent = false,
      this.muted = false});

  static const double _tab = 84;

  @override
  Widget build(BuildContext context) {
    final Widget ticket = CustomPaint(
      painter: const _TicketPainter(_tab),
      foregroundPainter: const _PerforationPainter(_tab),
      child: ClipPath(
        clipper: const _TicketClipper(_tab),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(
                painter: muted
                    ? null
                    : BloodFlowPainter(const AlwaysStoppedAnimation(.15)),
                child: Container(
                  width: _tab,
                  color: muted ? AppColors.line : null,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // The slot a blood bag hangs from
                      Container(
                          width: 26,
                          height: 6,
                          decoration: BoxDecoration(
                              color: muted
                                  ? AppColors.inkSoft.withValues(alpha: .3)
                                  : AppColors.redDeep,
                              borderRadius: BorderRadius.circular(3))),
                      const Spacer(),
                      FittedBox(
                        child: Text(group,
                            style: AppText.display.copyWith(
                                fontSize: 36,
                                color: muted
                                    ? AppColors.inkSoft
                                    : AppColors.white)),
                      ),
                      if (tabCaption != null)
                        Text(tabCaption!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                                fontSize: 11.5,
                                height: 1.2,
                                color: muted
                                    ? AppColors.inkSoft
                                    : AppColors.white)),
                      const Spacer(),
                      if (urgent) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: dropRadius(10)),
                          child: FittedBox(
                            child: Text('Critical',
                                style: AppText.label.copyWith(
                                    fontSize: 12, color: AppColors.red)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const PulseLine(
                            color: AppColors.white,
                            height: 22,
                            beats: 1,
                            strokeWidth: 1.8),
                      ] else
                        const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                    child: child),
              ),
            ],
          ),
        ),
      ),
    );
    return onTap == null ? ticket : Pressable(onTap: onTap, child: ticket);
  }
}

Path _ticketPath(Size size, double tab) {
  const double notch = 8;
  return Path.combine(
    PathOperation.difference,
    Path()..addRRect(dropRadius(22).toRRect(Offset.zero & size)),
    Path()
      ..addOval(Rect.fromCircle(center: Offset(tab, 0), radius: notch))
      ..addOval(
          Rect.fromCircle(center: Offset(tab, size.height), radius: notch)),
  );
}

class _TicketClipper extends CustomClipper<Path> {
  final double tab;
  const _TicketClipper(this.tab);
  @override
  Path getClip(Size size) => _ticketPath(size, tab);
  @override
  bool shouldReclip(_TicketClipper oldClipper) => false;
}

class _TicketPainter extends CustomPainter {
  final double tab;
  const _TicketPainter(this.tab);

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = _ticketPath(size, tab);
    for (final BoxShadow shadow in AppShadow.card) {
      canvas.drawPath(path.shift(shadow.offset), shadow.toPaint());
    }
    canvas.drawPath(path, Paint()..color = AppColors.white);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = AppColors.line);
  }

  @override
  bool shouldRepaint(_TicketPainter oldDelegate) => false;
}

/// Small holes between the two halves, where a ticket tears.
class _PerforationPainter extends CustomPainter {
  final double tab;
  const _PerforationPainter(this.tab);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint hole = Paint()..color = AppColors.white;
    for (double y = 17; y < size.height - 14; y += 10) {
      canvas.drawCircle(Offset(tab, y), 2, hole);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) => false;
}

/// A person with a photo, shown at the top of tickets and cards.
class PersonHeader extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? caption;
  final Widget? trailing;
  final double avatarSize;
  const PersonHeader(
      {super.key,
      required this.name,
      this.imageUrl,
      this.caption,
      this.trailing,
      this.avatarSize = 44});

  @override
  Widget build(BuildContext context) => Row(children: [
        DropAvatar(url: imageUrl, name: name, size: avatarSize),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.heading.copyWith(fontSize: 16)),
              if (caption != null)
                Text(caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ]);
}
