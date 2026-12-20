import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/splashscreens/presentation/screens/start_with_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                    child: Center(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: FillingLogo(height: 340)))),
                const SizedBox(height: 24),
                const Reveal(
                  index: 5,
                  child: Text('Someone nearby needs your blood group.',
                      style: AppText.display),
                ),
                const SizedBox(height: 12),
                Reveal(
                  index: 7,
                  child: Text(
                      'Find donors around you, or become the one they are looking for.',
                      style: AppText.body
                          .copyWith(fontSize: 16, color: AppColors.inkSoft)),
                ),
                const SizedBox(height: 28),
                AppButton(
                  'Get started',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const StartWithSplashScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// The logo filling up with blood from the bottom.
class FillingLogo extends StatefulWidget {
  final double height;
  const FillingLogo({super.key, required this.height});

  @override
  State<FillingLogo> createState() => _FillingLogoState();
}

class _FillingLogoState extends State<FillingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1900));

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
    final double width = widget.height * 1176 / 1762;
    final Widget logo = SvgPicture.asset('images/svg/Logo.svg',
        height: widget.height, width: width, semanticsLabel: 'eBlood');
    return SizedBox(
      width: width,
      height: widget.height,
      child: Stack(children: [
        SvgPicture.asset('images/svg/Logo.svg',
            height: widget.height,
            width: width,
            excludeFromSemantics: true,
            colorFilter:
                const ColorFilter.mode(AppColors.blush, BlendMode.srcIn)),
        ClipPath(clipper: _RisingWaveClipper(_controller), child: logo),
      ]),
    );
  }
}

class _RisingWaveClipper extends CustomClipper<Path> {
  final Animation<double> progress;
  _RisingWaveClipper(this.progress) : super(reclip: progress);

  @override
  Path getClip(Size size) {
    final double t = Curves.easeInOutCubic.transform(progress.value);
    if (t >= 1) return Path()..addRect(Offset.zero & size);
    final double top = size.height * (1 - t);
    final double wave = 14 * (1 - t);
    return Path()
      ..moveTo(0, size.height)
      ..lineTo(0, top)
      ..cubicTo(size.width * .3, top - wave * 2, size.width * .6,
          top + wave * 2, size.width, top - wave)
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_RisingWaveClipper oldClipper) => false;
}
