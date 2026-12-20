import 'dart:math' as math;
import 'dart:ui';

import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Fades and lifts [child] into place. Give items in a list their [index] so
/// they arrive one after another.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  const Reveal({super.key, required this.child, this.index = 0});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const int _length = 420;
  late final int _delay = math.min(widget.index, 8) * 55;
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: Duration(milliseconds: _length + _delay));
  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delay / (_length + _delay), 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, child) => Transform.translate(
            offset: Offset(0, 18 * (1 - _animation.value)), child: child),
        child: widget.child,
      ),
    );
  }
}

/// Shrinks slightly while pressed.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  const Pressable(
      {super.key, required this.child, this.onTap, this.semanticLabel});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (widget.onTap != null && _down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onTap!();
              },
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: AnimatedScale(
          scale: _down ? .97 : 1,
          duration: const Duration(milliseconds: 110),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Runs a looping controller, unless the user has turned animations off.
mixin LoopingAnimation<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  Duration get loopDuration;
  late final AnimationController loop =
      AnimationController(vsync: this, duration: loopDuration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      loop.stop();
    } else if (!loop.isAnimating) {
      loop.repeat();
    }
  }

  @override
  void dispose() {
    loop.dispose();
    super.dispose();
  }
}

/// The upright drop from the logo, filling [size].
Path bloodDropPath(Size size) {
  final double w = size.width, h = size.height;
  return Path()
    ..moveTo(w * .5, 0)
    ..cubicTo(w * .56, h * .22, w, h * .42, w, h * .68)
    ..cubicTo(w, h * .87, w * .78, h, w * .5, h)
    ..cubicTo(w * .22, h, 0, h * .87, 0, h * .68)
    ..cubicTo(0, h * .42, w * .44, h * .22, w * .5, 0)
    ..close();
}

class BloodDropClipper extends CustomClipper<Path> {
  const BloodDropClipper();
  @override
  Path getClip(Size size) => bloodDropPath(size);
  @override
  bool shouldReclip(BloodDropClipper oldClipper) => false;
}

/// Blood standing at [level] (0 to 1) of the available height, with a slow
/// wave on the surface. Use it only where the level means something.
class LiquidFill extends StatefulWidget {
  final double level;
  final Color color;
  final double amplitude;
  final Widget? child;
  const LiquidFill(
      {super.key,
      required this.level,
      this.color = AppColors.red,
      this.amplitude = 5,
      this.child});

  @override
  State<LiquidFill> createState() => _LiquidFillState();
}

class _LiquidFillState extends State<LiquidFill>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.level.clamp(0, 1).toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, level, child) => CustomPaint(
        painter: _LiquidPainter(loop, level, widget.color, widget.amplitude),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _LiquidPainter extends CustomPainter {
  final Animation<double> phase;
  final double level;
  final Color color;
  final double amplitude;
  _LiquidPainter(this.phase, this.level, this.color, this.amplitude)
      : super(repaint: phase);

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0) return;
    void wave(double shift, double alpha) {
      // A full vessel has no visible surface
      final double amp = level >= 1 ? 0 : amplitude;
      final double top = size.height * (1 - level);
      final Path path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 4; x += 4) {
        path.lineTo(
            x,
            top +
                math.sin((x / size.width * 1.4 + phase.value + shift) *
                        2 *
                        math.pi) *
                    amp);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    wave(.35, .35);
    wave(0, 1);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.level != level || old.color != color;
}

/// The app's signature panel: red with darker blood moving slowly inside it.
class BloodSurface extends StatefulWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  const BloodSurface(
      {super.key,
      required this.child,
      this.radius = 30,
      this.padding = EdgeInsets.zero});

  @override
  State<BloodSurface> createState() => _BloodSurfaceState();
}

class _BloodSurfaceState extends State<BloodSurface>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(seconds: 12);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: dropRadius(widget.radius), boxShadow: AppShadow.red),
      child: ClipRRect(
        borderRadius: dropRadius(widget.radius),
        child: CustomPaint(
          painter: BloodFlowPainter(loop),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
  }
}

/// Three layers of deeper red, each with its own slow wave.
class BloodFlowPainter extends CustomPainter {
  final Animation<double> phase;
  BloodFlowPainter(this.phase) : super(repaint: phase);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.red);
    // (height it starts at, wave height, shift, speed, opacity)
    for (final (double top, double wave, double shift, int speed, double alpha)
        in const [
      (.34, .10, .0, 1, .22),
      (.58, .08, .45, -1, .30),
      (.80, .06, .2, 2, .42),
    ]) {
      final Path path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 6; x += 6) {
        final double turn = x / size.width * .9 + shift + phase.value * speed;
        path.lineTo(
            x, size.height * (top + math.sin(turn * 2 * math.pi) * wave));
      }
      path
        ..lineTo(size.width + 6, size.height)
        ..close();
      canvas.drawPath(
          path, Paint()..color = AppColors.redDeep.withValues(alpha: alpha));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BloodFlowPainter old) => false;
}

/// A heartbeat trace with a bright pulse running along it.
class PulseLine extends StatefulWidget {
  final Color color;
  final double height;
  final double strokeWidth;
  final int beats;
  const PulseLine(
      {super.key,
      this.color = AppColors.red,
      this.height = 36,
      this.strokeWidth = 2.2,
      this.beats = 2});

  @override
  State<PulseLine> createState() => _PulseLineState();
}

class _PulseLineState extends State<PulseLine>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 2400);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _PulsePainter(loop, widget.color, widget.strokeWidth,
              widget.beats, MediaQuery.disableAnimationsOf(context)),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;
  final double strokeWidth;
  final int beats;
  final bool still;
  _PulsePainter(
      this.progress, this.color, this.strokeWidth, this.beats, this.still)
      : super(repaint: progress);

  // One beat as (x, y) with y from -1 (top) to 1 (bottom)
  static const List<Offset> _beat = [
    Offset(.28, 0),
    Offset(.34, -.18),
    Offset(.40, 0),
    Offset(.46, .22),
    Offset(.52, -1),
    Offset(.58, .72),
    Offset(.63, 0),
    Offset(.71, -.28),
    Offset(.79, 0),
    Offset(1, 0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double mid = size.height / 2;
    final double half = mid - strokeWidth;
    final double beatWidth = size.width / beats;
    final Path path = Path()..moveTo(0, mid);
    for (int i = 0; i < beats; i++) {
      for (final Offset p in _beat) {
        path.lineTo((i + p.dx) * beatWidth, mid + p.dy * half);
      }
    }
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (still) {
      canvas.drawPath(path, paint..color = color);
      return;
    }
    canvas.drawPath(path, paint..color = color.withValues(alpha: .22));
    final PathMetric metric = path.computeMetrics().first;
    final double head = progress.value * 1.45 * metric.length;
    canvas.drawPath(
        metric.extractPath(math.max(0, head - metric.length * .45),
            math.min(head, metric.length)),
        paint..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter old) =>
      old.color != color || old.beats != beats || old.still != still;
}

/// Rings spreading out from [child], for things happening live.
class RippleRings extends StatefulWidget {
  final Widget child;
  final Color color;
  final double spread;
  const RippleRings(
      {super.key,
      required this.child,
      this.color = AppColors.red,
      this.spread = 28});

  @override
  State<RippleRings> createState() => _RippleRingsState();
}

class _RippleRingsState extends State<RippleRings>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 2600);

  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: _RipplePainter(loop, widget.color, widget.spread),
      child: widget.child);
}

class _RipplePainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;
  final double spread;
  _RipplePainter(this.progress, this.color, this.spread)
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 2; i++) {
      final double t = (progress.value + i * .5) % 1;
      canvas.drawCircle(
        size.center(Offset.zero),
        size.shortestSide / 2 + spread * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: .45 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.color != color;
}

/// Opens [page] with the app's own page transition.
Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.push<T>(context, MaterialPageRoute<T>(builder: (_) => page));
