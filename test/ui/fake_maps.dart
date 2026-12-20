import 'dart:math' as math;

import 'package:blood_donor/core/utils/map_route.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

const LatLng fakeHospital = LatLng(31.4860, 74.3010);

/// A road through Lahore that ends at [fakeHospital].
final List<LatLng> fakeRoad = [
  for (final (double lat, double lng) in const [
    (31.5497, 74.3436),
    (31.5452, 74.3440),
    (31.5436, 74.3371),
    (31.5371, 74.3352),
    (31.5359, 74.3262),
    (31.5288, 74.3240),
    (31.5197, 74.3262),
    (31.5128, 74.3188),
    (31.5064, 74.3205),
    (31.4989, 74.3117),
    (31.4921, 74.3098),
    (31.4899, 74.3022),
    (31.4860, 74.3010),
  ])
    LatLng(lat, lng)
];

void putOnFakeRoad(WayOnMap way, {int from = 0}) => way
  ..hospital = fakeHospital
  ..donor = fakeRoad[from]
  ..route = fakeRoad.sublist(from)
  ..isRoad = true
  ..heading = 215;

/// Stands in for the native map: it draws what it is given on plain streets,
/// and remembers where the camera was sent.
class FakeMaps extends GoogleMapsFlutterPlatform {
  final List<CameraUpdate> moves = [];
  MapObjects objects = const MapObjects();

  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> animateCameraWithConfiguration(CameraUpdate cameraUpdate,
          CameraUpdateAnimationConfiguration configuration,
          {required int mapId}) async =>
      moves.add(cameraUpdate);
  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate,
          {required int mapId}) async =>
      moves.add(cameraUpdate);
  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration,
      {required int mapId}) async {}
  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updatePolygons(PolygonUpdates polygonUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateCircles(CircleUpdates circleUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateHeatmaps(HeatmapUpdates heatmapUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateTileOverlays(
      {required Set<TileOverlay> newTileOverlays, required int mapId}) async {}
  @override
  Future<void> updateClusterManagers(ClusterManagerUpdates updates,
      {required int mapId}) async {}
  @override
  Future<void> updateGroundOverlays(GroundOverlayUpdates updates,
      {required int mapId}) async {}
  @override
  void dispose({required int mapId}) {}
  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MapTapEvent> onTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) =>
      const Stream.empty();

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    void Function(int) onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    objects = mapObjects;
    return _FakeMap(
        onCreated: () => onPlatformViewCreated(creationId),
        padding: mapConfiguration.padding ?? EdgeInsets.zero,
        objects: mapObjects);
  }
}

class _FakeMap extends StatefulWidget {
  final VoidCallback onCreated;
  final EdgeInsets padding;
  final MapObjects objects;
  const _FakeMap(
      {required this.onCreated, required this.padding, required this.objects});

  @override
  State<_FakeMap> createState() => _FakeMapState();
}

class _FakeMapState extends State<_FakeMap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onCreated());
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final MapObjects objects = widget.objects;
        final List<LatLng> points = [
          for (final Marker marker in objects.markers) marker.position,
          for (final Polyline line in objects.polylines) ...line.points,
          for (final Circle circle in objects.circles)
            for (final int side in [-1, 1])
              LatLng(circle.center.latitude + side * circle.radius / 111000,
                  circle.center.longitude + side * circle.radius / 94000),
        ];
        final Rect free =
            widget.padding.deflateRect(Offset.zero & box.biggest).deflate(22);
        Offset Function(LatLng) place = (_) => free.center;
        double perMeter = 0;
        if (points.length > 1) {
          final double south = points.map((p) => p.latitude).reduce(math.min);
          final double north = points.map((p) => p.latitude).reduce(math.max);
          final double west = points.map((p) => p.longitude).reduce(math.min);
          final double east = points.map((p) => p.longitude).reduce(math.max);
          const double k = .85; // A degree of longitude in Lahore
          final double scale = math.min(
              free.width / math.max((east - west) * k, .0001),
              free.height / math.max(north - south, .0001));
          perMeter = scale / 111000;
          place = (p) =>
              free.center +
              Offset((p.longitude - (east + west) / 2) * k,
                      -(p.latitude - (north + south) / 2)) *
                  scale;
        }
        final List<Marker> markers = objects.markers.toList()
          ..sort((a, b) => a.zIndexInt.compareTo(b.zIndexInt));
        return ClipRect(
          child: Stack(children: [
            Positioned.fill(
                child:
                    CustomPaint(painter: _Painter(objects, place, perMeter))),
            for (final Marker marker in markers)
              if (marker.icon case final BytesMapBitmap icon)
                Positioned(
                  left: place(marker.position).dx -
                      icon.width! * marker.anchor.dx,
                  top: place(marker.position).dy -
                      icon.height! * marker.anchor.dy,
                  child: Transform.rotate(
                    angle: marker.rotation * math.pi / 180,
                    child: Image.memory(icon.byteData,
                        width: icon.width, height: icon.height),
                  ),
                ),
          ]),
        );
      });
}

class _Painter extends CustomPainter {
  final MapObjects objects;
  final Offset Function(LatLng) place;
  final double perMeter;
  _Painter(this.objects, this.place, this.perMeter);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFFDF5F6), BlendMode.src);
    void street(Path path, double width, int fill, int edge) {
      for (final (double w, int color) in [(width + 2, edge), (width, fill)]) {
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = w
              ..color = Color(color));
      }
    }

    canvas.save();
    canvas.rotate(-.12);
    canvas.drawRect(Rect.fromLTWH(size.width * .55, size.height * .5, 150, 90),
        Paint()..color = const Color(0xFFF5E3E6));
    canvas.drawRect(const Rect.fromLTWH(20, 150, 70, 60),
        Paint()..color = const Color(0xFFFBD3D8));
    for (double x = -80; x < size.width + 120; x += 46) {
      street(
          Path()
            ..moveTo(x, -80)
            ..lineTo(x, size.height + 120),
          5,
          0xFFFFFFFF,
          0xFFF0DDE0);
    }
    for (double y = -20; y < size.height + 120; y += 38) {
      street(
          Path()
            ..moveTo(-80, y)
            ..lineTo(size.width + 120, y),
          5,
          0xFFFFFFFF,
          0xFFF0DDE0);
    }
    street(
        Path()
          ..moveTo(-80, size.height * .7)
          ..quadraticBezierTo(size.width * .5, size.height * .3,
              size.width + 120, size.height * .62),
        11,
        0xFFF7D9DD,
        0xFFECBFC5);
    canvas.restore();

    for (final Circle circle in objects.circles) {
      final Offset center = place(circle.center);
      canvas.drawCircle(
          center, circle.radius * perMeter, Paint()..color = circle.fillColor);
      canvas.drawCircle(
          center,
          circle.radius * perMeter,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = circle.strokeWidth.toDouble()
            ..color = circle.strokeColor);
    }
    final List<Polyline> lines = objects.polylines.toList()
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
    for (final Polyline line in lines) {
      final Path path = Path()
        ..addPolygon(line.points.map(place).toList(), false);
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = line.width.toDouble()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = line.color;
      if (line.patterns.isEmpty) {
        canvas.drawPath(path, paint);
        continue;
      }
      final double on = line.width == 4 ? 12 : .1;
      final double off = line.width == 4 ? 10 : 16;
      for (final metric in path.computeMetrics()) {
        for (double d = 0; d < metric.length; d += on + off) {
          canvas.drawPath(metric.extractPath(d, d + on), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
