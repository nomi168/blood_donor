import 'dart:math' as math;

import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

/// The assistant: a drop of blood that beats like a heart, with blood moving
/// inside it and the three dots of somebody typing.
class BloodBotIcon extends StatefulWidget {
  /// Its height.
  final double size;

  /// Lifts it off the page, for when it floats above other content.
  final bool floating;
  const BloodBotIcon({super.key, required this.size, this.floating = false});

  @override
  State<BloodBotIcon> createState() => _BloodBotIconState();
}

class _BloodBotIconState extends State<BloodBotIcon>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 2400);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.size * .84, widget.size),
          painter: _BotPainter(loop, widget.floating),
        ),
      );
}

class _BotPainter extends CustomPainter {
  /// 0 to 1, two heartbeats long.
  final Animation<double> loop;
  final bool floating;
  _BotPainter(this.loop, this.floating) : super(repaint: loop);

  static double _bump(double t, double at, double width) =>
      math.exp(-math.pow((t - at) / width, 2).toDouble());

  @override
  void paint(Canvas canvas, Size size) {
    final double t = loop.value;
    final double beat = (t * 2) % 1;
    // The two sounds of a heartbeat: a strong one and a softer one
    final double squeeze =
        _bump(beat, .18, .07) + .55 * _bump(beat, .40, .07);

    canvas.save();
    // Grows from its round part, so the tip does the moving
    canvas.translate(size.width / 2, size.height * .66);
    canvas.scale(.92 + .08 * squeeze);
    canvas.translate(-size.width / 2, -size.height * .66);

    // White edge, so the drop also stands out on the red panels
    final Path edge = bloodDropPath(size);
    if (floating) canvas.drawShadow(edge, AppColors.redDeep, 5, true);
    canvas.drawPath(edge, Paint()..color = AppColors.white);

    final double line = size.height * .04;
    final Size inner = Size(size.width - 2 * line, size.height - 2.7 * line);
    canvas.translate(line, line * 1.7);
    canvas.clipPath(bloodDropPath(inner));
    canvas.drawRect(Offset.zero & inner, Paint()..color = AppColors.red);
    _wave(canvas, inner, top: .46, height: .045, turn: t, alpha: .45);
    _wave(canvas, inner, top: .72, height: .035, turn: .4 - t, alpha: .6);

    // Light on the left side
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(inner.width * .5, inner.height * .66),
            width: inner.width * .74,
            height: inner.height * .5),
        math.pi * .86,
        math.pi * .27,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = line * .9
          ..color = AppColors.white.withValues(alpha: .5));

    final double dot = inner.width * .068;
    for (int i = 0; i < 3; i++) {
      final double up = _bump(beat, .5 + i * .13, .09);
      canvas.drawCircle(
          Offset(inner.width * (.31 + i * .19),
              inner.height * .66 - up * inner.height * .07),
          dot,
          Paint()..color = AppColors.white);
    }
    canvas.restore();
  }

  void _wave(Canvas canvas, Size size,
      {required double top,
      required double height,
      required double turn,
      required double alpha}) {
    final Path path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width + 2; x += 2) {
      path.lineTo(
          x,
          size.height *
              (top +
                  height * math.sin((x / size.width + turn) * 2 * math.pi)));
    }
    path
      ..lineTo(size.width + 2, size.height)
      ..close();
    canvas.drawPath(
        path, Paint()..color = AppColors.redDeep.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(_BotPainter old) => old.floating != floating;
}
