import 'dart:math' as math;

import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

export 'package:blood_donor/features/dashboard/widgets/app_map.dart';

/// Map behind, details in a panel over its lower edge.
class MapPage extends StatelessWidget {
  final Widget map;
  final List<Widget> children;
  final Widget? footer;

  /// How far the panel lies over the map.
  static const double overlap = 30;

  /// How much of the screen the map keeps.
  final double mapShare;
  const MapPage(
      {super.key,
      required this.map,
      required this.children,
      this.footer,
      this.mapShare = .42});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, box) {
        final double mapHeight = box.maxHeight * mapShare;
        return Stack(children: [
          Positioned(
              top: 0, left: 0, right: 0, height: mapHeight + overlap, child: map),
          Positioned(
            top: mapHeight,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(3)),
              ),
              child: SafeArea(
                top: false,
                child: Column(children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      children: children,
                    ),
                  ),
                  if (footer != null)
                    Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: footer),
                ]),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 20,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: MapButton(Icons.arrow_back_rounded,
                    tooltip: 'Back', onTap: () => Navigator.maybePop(context)),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

/// White so it stands out on the map.
class MapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const MapButton(this.icon,
      {super.key, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        semanticLabel: tooltip,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: dropRadius(24),
            border: Border.all(color: AppColors.blushStrong, width: 1.5),
            boxShadow: AppShadow.card,
          ),
          child: Icon(icon, size: 22, color: AppColors.red),
        ),
      );
}

/// "1 h 12 min", or an empty string when there is no route yet.
String formatEta(int hours, int minutes, int seconds) {
  if (hours > 0) return '$hours h $minutes min';
  if (minutes > 0) return '$minutes min';
  return seconds > 0 ? 'Less than a minute' : '';
}

/// Donor and hospital joined by a vessel with blood flowing along it.
class RouteVessel extends StatefulWidget {
  final String fromLabel;
  final String toLabel;
  final String? fromImage;
  final String? fromName;
  final String eta;
  final double distanceInKm;
  final bool isLoading;
  const RouteVessel(
      {super.key,
      required this.fromLabel,
      required this.toLabel,
      this.fromImage,
      this.fromName,
      required this.eta,
      required this.distanceInKm,
      this.isLoading = false});

  @override
  State<RouteVessel> createState() => _RouteVesselState();
}

class _RouteVesselState extends State<RouteVessel>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  @override
  Duration get loopDuration => const Duration(milliseconds: 2200);

  @override
  Widget build(BuildContext context) {
    final double km = widget.distanceInKm;
    final bool hasTime = widget.eta.isNotEmpty;
    final bool ready = hasTime || km > 0;
    final String left = '${km.toStringAsFixed(1)} km to go';
    Widget end(Widget icon, String label) => SizedBox(
          width: 76,
          child: Column(children: [
            icon,
            const SizedBox(height: 6),
            Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(height: 1.25)),
          ]),
        );
    return Column(children: [
      Text(
        hasTime
            ? widget.eta
            : ready
                ? (km < .3 ? 'Almost there' : left)
                : widget.isLoading
                    ? 'Working out the route'
                    : 'No route yet',
        textAlign: TextAlign.center,
        style: ready ? AppText.display : AppText.title,
      ),
      if (hasTime)
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(left,
              style: AppText.caption.copyWith(fontSize: 14)),
        ),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        end(
            DropAvatar(
                url: widget.fromImage, name: widget.fromName ?? '', size: 54),
            widget.fromLabel),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              height: 54,
              width: double.infinity,
              child: CustomPaint(
                  painter: _VesselPainter(
                      loop, MediaQuery.disableAnimationsOf(context))),
            ),
          ),
        ),
        end(
            const DropIcon(Icons.local_hospital_rounded,
                size: 54, filled: true),
            widget.toLabel),
      ]),
    ]);
  }
}

class _VesselPainter extends CustomPainter {
  final Animation<double> flow;
  final bool still;
  _VesselPainter(this.flow, this.still) : super(repaint: flow);

  @override
  void paint(Canvas canvas, Size size) {
    final double mid = size.height / 2;
    Offset at(double t) => Offset(
        size.width * t, mid + math.sin(t * 2 * math.pi) * size.height * .16);
    final Path vessel = Path()..moveTo(at(0).dx, at(0).dy);
    for (double t = .02; t <= 1.001; t += .02) {
      vessel.lineTo(at(t).dx, at(t).dy);
    }
    canvas.drawPath(
        vessel,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = AppColors.blushStrong);
    final Paint cell = Paint()..color = AppColors.red;
    for (int i = 0; i < 4; i++) {
      final double t = ((still ? .12 : flow.value) + i / 4) % 1;
      canvas.drawCircle(at(t), 3.8, cell);
    }
  }

  @override
  bool shouldRepaint(_VesselPainter oldDelegate) => false;
}

/// Label and value pairs in the panel.
class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  const DetailRow(this.label, this.value, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 104,
              child:
                  Text(label, style: AppText.caption.copyWith(fontSize: 14))),
          Expanded(child: Text(value, style: AppText.label)),
          if (trailing != null) trailing!,
        ]),
      );
}

/// Finished steps as a vein that fills from top to bottom.
class JourneyVessel extends StatefulWidget {
  final List<(String, String)> steps;
  const JourneyVessel(this.steps, {super.key});

  @override
  State<JourneyVessel> createState() => _JourneyVesselState();
}

class _JourneyVesselState extends State<JourneyVessel>
    with SingleTickerProviderStateMixin {
  static const double _row = 88;
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400));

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
    final int last = widget.steps.length - 1;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final double reached =
            Curves.easeInOut.transform(_controller.value) * last;
        return Column(children: [
          for (final (int i, (String title, String text))
              in widget.steps.indexed)
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: i == last ? 0 : _row),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 44,
                      child: Stack(alignment: Alignment.topCenter, children: [
                        if (i != last)
                          Positioned.fill(
                            top: 20,
                            child: Center(
                              child: Container(
                                width: 10,
                                color: AppColors.blushStrong,
                                alignment: Alignment.topCenter,
                                child: FractionallySizedBox(
                                  heightFactor:
                                      (reached - i).clamp(0, 1).toDouble(),
                                  widthFactor: 1,
                                  child: const ColoredBox(color: AppColors.red),
                                ),
                              ),
                            ),
                          ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                              color: reached >= i - .02
                                  ? AppColors.red
                                  : AppColors.blushStrong,
                              borderRadius: dropRadius(22)),
                          child: const Icon(Icons.check_rounded,
                              color: AppColors.white, size: 22),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 320),
                        opacity: reached >= i - .25 ? 1 : 0,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2, bottom: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppText.heading),
                              const SizedBox(height: 2),
                              Text(text,
                                  style:
                                      AppText.caption.copyWith(fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ]);
      },
    );
  }
}

/// Cancels an accepted request after asking.
Future<bool> confirmCancelRequest(BuildContext context) => confirmDialog(
      context,
      icon: Icons.heart_broken_outlined,
      title: 'Cancel this request?',
      message: 'This ends it for both of you and cannot be undone.',
      confirmLabel: 'Yes, cancel it',
      cancelLabel: 'Keep it',
    );
