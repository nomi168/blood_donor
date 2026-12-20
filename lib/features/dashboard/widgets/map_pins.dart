import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:blood_donor/common/ui/ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A marker of the app: every one of them is a drop of blood.
abstract class MapPin {
  const MapPin();
  Size get size;

  /// The point of the picture that stands on the place.
  Offset get anchor;
  void paint(Canvas canvas);

  Future<BitmapDescriptor> render(double pixelRatio) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(pixelRatio));
    final ui.Image image = await recorder.endRecording().toImage(
        (size.width * pixelRatio).ceil(), (size.height * pixelRatio).ceil());
    final ByteData? bytes =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List(),
        width: size.width, height: size.height);
  }
}

void _icon(
    Canvas canvas, IconData icon, Offset center, double size, Color color) {
  final TextPainter text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: size,
              height: 1,
              color: color)))
    ..layout();
  text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
}

void _shadow(Canvas canvas, Path path, {double blur = 4, double drop = 2}) =>
    canvas.drawPath(
        path.shift(Offset(0, drop)),
        Paint()
          ..color = const Color(0x4D5A0A14)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur));

/// A drop that hangs, so its tip points at the place.
class PlacePin extends MapPin {
  final IconData? icon;
  final String initials;
  final ui.Image? photo;
  const PlacePin.icon(IconData this.icon)
      : initials = '',
        photo = null;
  const PlacePin.person(this.initials, {this.photo}) : icon = null;

  static const Size _drop = Size(46, 60);
  static const double _margin = 8;
  static const Offset tip = Offset(.5, (60 + _margin) / (60 + _margin * 2));

  @override
  Size get size => const Size(46 + _margin * 2, 60 + _margin * 2);
  @override
  Offset get anchor => tip;

  @override
  void paint(Canvas canvas) {
    final bool filled = icon != null;
    final Path drop = bloodDropPath(_drop).transform((Matrix4.identity()
          ..translateByDouble(_margin, _margin + _drop.height, 0, 1)
          ..scaleByDouble(1, -1, 1, 1))
        .storage);
    final Offset center = Offset(size.width / 2, _margin + _drop.height * .345);

    // Where the tip touches the ground
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width / 2, _margin + _drop.height),
            width: 18,
            height: 6),
        Paint()
          ..color = const Color(0x595A0A14)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    _shadow(canvas, drop);
    canvas.drawPath(
        drop, Paint()..color = filled ? AppColors.red : AppColors.white);
    canvas.drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = filled ? AppColors.white : AppColors.red);

    if (filled) return _icon(canvas, icon!, center, 25, AppColors.white);

    final Rect face = Rect.fromCircle(center: center, radius: 16.5);
    canvas.drawOval(face, Paint()..color = AppColors.blushStrong);
    if (photo case final ui.Image photo) {
      canvas.save();
      canvas.clipPath(Path()..addOval(face));
      paintImage(canvas: canvas, rect: face, image: photo, fit: BoxFit.cover);
      canvas.restore();
    } else if (initials.isEmpty) {
      _icon(canvas, Icons.person_rounded, center, 22, AppColors.red);
    } else {
      final TextPainter text = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
              text: initials,
              style: AppText.label
                  .copyWith(fontSize: 14, height: 1, color: AppColors.red)))
        ..layout();
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    }
  }
}

/// The travelling donor: the tip of the drop shows where they are going. The
/// map turns the marker, so it is drawn going north.
class TravelPin extends MapPin {
  const TravelPin();
  @override
  Size get size => const Size(72, 72);
  @override
  Offset get anchor => const Offset(.5, .5);

  @override
  void paint(Canvas canvas) {
    final Offset center = size.center(Offset.zero);
    canvas.drawCircle(center, 34, Paint()..color = const Color(0x2EDE0A1E));
    final Path drop = bloodDropPath(const Size(31, 42))
        .shift(center - const Offset(15.5, 23));
    _shadow(canvas, drop);
    canvas.drawPath(drop, Paint()..color = AppColors.red);
    canvas.drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.white);
  }
}

/// A donor with their blood group. [near] ones will hear about the request.
class DonorPin extends MapPin {
  final bool near;
  final String group;
  const DonorPin({required this.near, required this.group});
  @override
  Size get size => near ? const Size(46, 56) : const Size(40, 48);
  @override
  Offset get anchor => const Offset(.5, .5);

  @override
  void paint(Canvas canvas) {
    final Path drop = bloodDropPath(Size(size.width - 10, size.height - 10))
        .shift(const Offset(5, 5));
    _shadow(canvas, drop, blur: 2.5, drop: 1.5);
    canvas.drawPath(
        drop, Paint()..color = near ? AppColors.red : AppColors.white);
    canvas.drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = near ? 2.4 : 1.8
          ..strokeJoin = StrokeJoin.round
          ..color = near ? AppColors.white : const Color(0xFFEE8A95));
    final TextPainter text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
            text: group,
            style: AppText.label.copyWith(
                fontSize: near ? 13 : 11,
                height: 1,
                fontWeight: FontWeight.w800,
                color: near ? AppColors.white : AppColors.red)))
      ..layout();
    text.paint(
        canvas,
        Offset(size.width / 2 - text.width / 2,
            5 + (size.height - 10) * .645 - text.height / 2));
  }
}

/// The user, when they are not the donor.
class MePin extends MapPin {
  const MePin();
  @override
  Size get size => const Size(36, 36);
  @override
  Offset get anchor => const Offset(.5, .5);

  @override
  void paint(Canvas canvas) {
    final Offset center = size.center(Offset.zero);
    canvas.drawCircle(center, 17, Paint()..color = const Color(0x29241417));
    canvas.drawCircle(center, 10, Paint()..color = AppColors.white);
    canvas.drawCircle(center, 6.5, Paint()..color = AppColors.ink);
  }
}

String initialsOf(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first.toUpperCase())
    .join();

/// The photo at [url], or null when it can't be loaded.
Future<ui.Image?> loadPhoto(String? url) async {
  if (url == null || !url.startsWith('http')) return null;
  final Completer<ui.Image?> done = Completer();
  final ImageStream stream = CachedNetworkImageProvider(url, maxWidth: 160)
      .resolve(ImageConfiguration.empty);
  final ImageStreamListener listener = ImageStreamListener((info, _) {
    if (!done.isCompleted) done.complete(info.image.clone());
    info.dispose();
  }, onError: (_, __) {
    if (!done.isCompleted) done.complete(null);
  });
  stream.addListener(listener);
  final ui.Image? photo = await done.future;
  stream.removeListener(listener);
  return photo;
}

/// The shortest turn from [from] to [to] in degrees, at [t] of the way.
double turnBetween(double from, double to, double t) =>
    (from + ((to - from + 540) % 360 - 180) * t) % 360;

/// The corners around [points].
LatLngBounds boundsOf(Iterable<LatLng> points) => LatLngBounds(
    southwest: LatLng(points.map((p) => p.latitude).reduce(math.min),
        points.map((p) => p.longitude).reduce(math.min)),
    northeast: LatLng(points.map((p) => p.latitude).reduce(math.max),
        points.map((p) => p.longitude).reduce(math.max)));
