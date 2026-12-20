import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/temp_data/custom_map_design.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/map_pins.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// [near] donors are the ones who are asked.
typedef DonorPlace = ({LatLng place, bool near, String group});

/// The app's map. It only needs to know the places: it draws the drops and
/// the vessel between them, keeps everything in view and leaves the camera
/// alone once the user has moved it.
class AppMap extends StatefulWidget {
  final LatLng? donor;
  final LatLng? hospital;
  final IconData hospitalIcon;

  /// From the donor to the hospital; a straight line unless [isRoad].
  final List<LatLng> route;
  final bool isRoad;

  final String donorName;
  final String? donorImage;

  /// Whether the donor is the one who is looking at the map.
  final bool donorIsMe;

  /// The donor is on the way: their drop shows the [heading].
  final bool isTravelling;
  final double heading;

  /// The camera drives along with the donor.
  final bool followDonor;

  /// Other donors, and how far around the hospital they are looked for.
  final List<DonorPlace> donors;
  final double? radiusInKm;

  /// Shown as long as there is no hospital.
  final LatLng? area;

  /// A map between other things on a page that scrolls, not behind a panel.
  final bool isCard;

  final bool isLoading;
  final String? problem;
  final VoidCallback? onRetry;

  const AppMap(
      {super.key,
      this.donor,
      this.hospital,
      this.hospitalIcon = Icons.local_hospital_rounded,
      this.route = const [],
      this.isRoad = false,
      this.donorName = '',
      this.donorImage,
      this.donorIsMe = false,
      this.isTravelling = false,
      this.heading = 0,
      this.followDonor = false,
      this.donors = const [],
      this.radiusInKm,
      this.area,
      this.isCard = false,
      this.isLoading = false,
      this.problem,
      this.onRetry});

  AppMap.way(WayOnMap way,
      {super.key,
      this.hospitalIcon = Icons.local_hospital_rounded,
      this.donorName = '',
      this.donorImage,
      this.donorIsMe = false,
      this.isTravelling = false,
      this.followDonor = false,
      this.onRetry})
      : donor = way.donor,
        hospital = way.hospital,
        route = way.route,
        isRoad = way.isRoad,
        heading = way.heading,
        isLoading = way.isMapLoading,
        problem = way.mapProblem,
        donors = const [],
        area = null,
        isCard = false,
        radiusInKm = null;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> with TickerProviderStateMixin {
  GoogleMapController? _map;

  /// Blood runs into the vessel when the road is first known.
  late final AnimationController _fill;

  /// The donor glides from one position to the next.
  late final AnimationController _glide;
  LatLng? _from;
  double _fromHeading = 0;

  bool _movedByHand = false;
  bool _isUnderWay = false;
  LatLng? _me;

  final Map<String, BitmapDescriptor> _icons = {};
  double? _pixelRatio;

  void _redraw() => setState(() {});

  @override
  void initState() {
    super.initState();
    _fill = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..addListener(_redraw);
    _glide = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900), value: 1)
      ..addListener(_redraw);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    if (ratio == _pixelRatio) return;
    _pixelRatio = ratio;
    _drawIcons();
    if (widget.isRoad) _fillVessel();
  }

  @override
  void didUpdateWidget(AppMap old) {
    super.didUpdateWidget(old);
    if (old.donorImage != widget.donorImage ||
        old.donorName != widget.donorName ||
        old.hospitalIcon != widget.hospitalIcon) {
      _drawIcons();
    }
    if (widget.isRoad && !old.isRoad) _fillVessel();
    if (!listEquals(old.donors, widget.donors)) _drawDonorIcons();

    final LatLng? before = old.donor;
    final LatLng? now = widget.donor;
    if (before != now && before != null && now != null) {
      _isUnderWay = true;
      final LatLng from = _donorNow(old)!;
      _fromHeading = _headingNow(old);
      _from = from;
      // A jump over half the city is a correction, not a trip
      _glide.value = kmBetween(from, now) > 2 ? 1 : 0;
      if (_glide.value == 0) _glide.forward();
    }
    if (before != now ||
        old.hospital != widget.hospital ||
        old.area != widget.area ||
        old.radiusInKm != widget.radiusInKm ||
        old.isRoad != widget.isRoad ||
        (_showsDonorsOnly && !listEquals(old.donors, widget.donors))) {
      // The map may get another size in this frame
      WidgetsBinding.instance.addPostFrameCallback((_) => _keepInView());
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _glide.dispose();
    super.dispose();
  }

  void _fillVessel() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _fill.value = 1;
    } else {
      _fill.forward(from: 0);
    }
  }

  // ---- what is on the map

  Future<void> _drawIcons() async {
    final String? url = widget.donorImage;
    await _drawIcon('donor', PlacePin.person(initialsOf(widget.donorName)));
    await _drawIcon('hospital', PlacePin.icon(widget.hospitalIcon));
    await _drawIcon('travel', const TravelPin());
    await _drawIcon('me', const MePin());
    await _drawDonorIcons(again: true);

    final ui.Image? photo = await loadPhoto(url);
    if (photo != null && mounted && url == widget.donorImage) {
      await _drawIcon('donor', PlacePin.person('', photo: photo));
    }
    photo?.dispose();
  }

  static String _donorIcon(DonorPlace donor) =>
      '${donor.near ? 'near' : 'far'} ${donor.group}';

  /// One picture per blood group, only for the groups that are on the map.
  Future<void> _drawDonorIcons({bool again = false}) async {
    final Map<String, DonorPlace> kinds = {
      for (final DonorPlace donor in widget.donors) _donorIcon(donor): donor
    };
    for (final MapEntry(key: name, value: donor) in kinds.entries) {
      if (!again && _icons.containsKey(name)) continue;
      await _drawIcon(name, DonorPin(near: donor.near, group: donor.group));
    }
  }

  Future<void> _drawIcon(String name, MapPin pin) async {
    final double? ratio = _pixelRatio;
    if (!mounted || ratio == null) return;
    try {
      final BitmapDescriptor icon = await pin.render(ratio);
      if (mounted) setState(() => _icons[name] = icon);
    } catch (e) {
      logError('A map pin could not be drawn: $e');
    }
  }

  LatLng? _donorNow(AppMap map) {
    final LatLng? from = _from;
    final LatLng? to = map.donor;
    if (from == null || to == null || _glide.value == 1) return to;
    final double t = Curves.easeInOut.transform(_glide.value);
    return LatLng(from.latitude + (to.latitude - from.latitude) * t,
        from.longitude + (to.longitude - from.longitude) * t);
  }

  double _headingNow(AppMap map) =>
      turnBetween(_fromHeading, map.heading, _glide.value);

  Set<Marker> get _markers {
    const Offset middle = Offset(.5, .5);
    // Nothing until the picture is ready, or Google's own red pin would show
    Marker? marker(String id, LatLng? place, String icon, Offset anchor,
            {double turn = 0, bool flat = false, int z = 1}) =>
        place == null || _icons[icon] == null
            ? null
            : Marker(
                markerId: MarkerId(id),
                position: place,
                icon: _icons[icon]!,
                anchor: anchor,
                rotation: turn,
                flat: flat,
                zIndexInt: z,
                consumeTapEvents: true);
    return {
      for (final (int i, DonorPlace other) in widget.donors.indexed)
        marker('other$i', other.place, _donorIcon(other), middle,
            z: other.near ? 2 : 1),
      marker('me', _me, 'me', middle, z: 3),
      marker('hospital', widget.hospital, 'hospital', PlacePin.tip, z: 4),
      widget.isTravelling
          ? marker('donor', _donorNow(widget), 'travel', middle,
              turn: _headingNow(widget), flat: true, z: 5)
          : marker('donor', _donorNow(widget), 'donor', PlacePin.tip, z: 5),
    }.nonNulls.toSet();
  }

  Set<Polyline> get _polylines {
    final List<LatLng> way = widget.route;
    if (way.length < 2) return const {};

    // Android measures the gaps in pixels of the screen, but not the width
    final double px =
        defaultTargetPlatform == TargetPlatform.android ? _pixelRatio ?? 1 : 1;
    Polyline line(int layer, List<LatLng> points, int width, Color color,
            {List<PatternItem> patterns = const []}) =>
        Polyline(
            polylineId: PolylineId('$layer'),
            points: points,
            width: width,
            color: color,
            patterns: patterns,
            zIndex: layer,
            jointType: JointType.round,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap);

    if (!widget.isRoad) {
      return {
        line(1, way, 4, AppColors.red.withValues(alpha: .55),
            patterns: [PatternItem.dash(12 * px), PatternItem.gap(10 * px)]),
      };
    }
    final int filled = math.max(
        2, (way.length * Curves.easeInOut.transform(_fill.value)).ceil());
    final List<LatLng> blood =
        filled >= way.length ? way : way.sublist(0, filled);
    return {
      line(1, way, 14, AppColors.white),
      line(2, way, 10, const Color(0xFFF6BCC3)),
      line(3, blood, 7, AppColors.red),
      // The cells in the vessel
      line(4, blood, 3, AppColors.white.withValues(alpha: .9),
          patterns: [PatternItem.dot, PatternItem.gap(16 * px)]),
    };
  }

  Set<Circle> get _circles {
    final LatLng? hospital = widget.hospital;
    if (hospital == null) return const {};
    final double? km = widget.radiusInKm;
    return {
      Circle(
        circleId: const CircleId('around'),
        center: hospital,
        // Within 100 m a donor has arrived
        radius: (km ?? .1) * 1000,
        fillColor: AppColors.red.withValues(alpha: km == null ? .12 : .06),
        strokeColor: AppColors.red.withValues(alpha: .4),
        strokeWidth: 2,
      ),
    };
  }

  // ---- the camera

  /// The map lies behind the status bar, the buttons and the panel, and a pin
  /// stands above its place.
  double get _covered => widget.isCard ? 0 : MapPage.overlap;

  EdgeInsets _paddingIn(Size size) => EdgeInsets.only(
      // In a card everything fits beside the buttons
      top: widget.isCard
          ? 8
          : math.min(
              MediaQuery.paddingOf(context).top +
                  64 +
                  (widget.radiusInKm == null ? 52 : 0),
              size.height * .38),
      bottom: _covered + 8,
      left: 8,
      right: 8);

  bool get _showsDonorsOnly =>
      widget.hospital == null && widget.donor == null && widget.area == null;

  List<LatLng> get _everything {
    if (_showsDonorsOnly) return [for (final it in widget.donors) it.place];
    final LatLng? hospital = widget.hospital ?? widget.area;
    final double? km = widget.radiusInKm;
    return [
      if (widget.donor != null) widget.donor!,
      if (hospital != null) hospital,
      ...widget.route,
      if (hospital != null && km != null)
        for (final int side in [-1, 1])
          LatLng(
              hospital.latitude + side * km / 111,
              hospital.longitude +
                  side *
                      km /
                      (111 * math.cos(hospital.latitude * math.pi / 180))),
    ];
  }

  void _keepInView() {
    if (!mounted || _movedByHand) return;
    if (widget.followDonor && _isUnderWay) {
      _driveAlong();
    } else {
      _showEverything();
    }
  }

  void _driveAlong() {
    final LatLng? donor = widget.donor;
    if (donor == null) return;
    _move(CameraUpdate.newCameraPosition(CameraPosition(
        target: donor, zoom: 17, tilt: 45, bearing: widget.heading)));
  }

  Future<void> _showEverything() async {
    final List<LatLng> points = _everything;
    if (_map == null || points.isEmpty) return;
    final Size? size = context.size;
    if (size == null) return;

    final LatLngBounds bounds = boundsOf(points);
    // So close together that the map would show only a roof
    if (kmBetween(bounds.southwest, bounds.northeast) < .3) {
      await _move(CameraUpdate.newLatLngZoom(
          LatLng((bounds.southwest.latitude + bounds.northeast.latitude) / 2,
              (bounds.southwest.longitude + bounds.northeast.longitude) / 2),
          16));
      return;
    }
    final Size free = _paddingIn(size).deflateSize(size);
    final double edge = (free.shortestSide * .16).clamp(6, 48);
    if (!await _move(CameraUpdate.newLatLngBounds(bounds, edge))) {
      // Too early: the map has no size yet
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (mounted) _move(CameraUpdate.newLatLngBounds(bounds, edge));
    }
  }

  Future<bool> _move(CameraUpdate update) async {
    try {
      await _map?.animateCamera(update);
      return true;
    } catch (e) {
      logError('The map could not move: $e');
      return false;
    }
  }

  void _showWay() {
    _movedByHand = false;
    _isUnderWay = false;
    if (widget.donor == null || widget.hospital == null) {
      widget.onRetry?.call();
    }
    _showEverything();
  }

  Future<void> _showMe() async {
    if (widget.donorIsMe) {
      if (widget.donor == null) return widget.onRetry?.call();
      if (widget.followDonor) {
        _movedByHand = false;
        _isUnderWay = true;
        return _driveAlong();
      }
      _movedByHand = true;
      await _move(CameraUpdate.newLatLngZoom(widget.donor!, 16));
      return;
    }
    try {
      final LatLng me = await findMe(openSettings: true);
      if (!mounted) return;
      setState(() => _me = me);
      _movedByHand = true;
      await _move(CameraUpdate.newLatLngZoom(me, 15));
    } on MapProblem catch (problem) {
      AppSnack.error(problem.message);
    } catch (_) {
      AppSnack.error('Your location could not be found.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.blush,
      child: LayoutBuilder(
        builder: (context, box) => Stack(children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: (_) => _movedByHand = true,
              child: GoogleMap(
                style: bloodMapStyle,
                // Or the page would scroll when the map is dragged
                gestureRecognizers: {
                  if (widget.isCard)
                    Factory<OneSequenceGestureRecognizer>(
                        EagerGestureRecognizer.new),
                },
                initialCameraPosition: CameraPosition(
                    target: widget.hospital ??
                        widget.donor ??
                        widget.area ??
                        const LatLng(31.5497, 74.3436), // Lahore
                    zoom: 12),
                onMapCreated: (map) {
                  _map = map;
                  _keepInView();
                },
                padding: _paddingIn(box.biggest),
                markers: _markers,
                polylines: _polylines,
                circles: _circles,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                indoorViewEnabled: false,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 20,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(children: [
                  MapButton(Icons.route_outlined,
                      tooltip: 'Show the whole way', onTap: _showWay),
                  const SizedBox(width: 10),
                  MapButton(
                      widget.followDonor
                          ? Icons.navigation_outlined
                          : Icons.my_location_rounded,
                      tooltip: 'My location',
                      onTap: _showMe),
                ]),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: _covered + 14,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: widget.problem != null
                    ? MapNote(widget.problem!,
                        key: ValueKey(widget.problem),
                        onRetry: widget.isLoading ? null : widget.onRetry)
                    : widget.isLoading
                        ? const MapNote('Finding the way',
                            key: ValueKey('loading'), isLoading: true)
                        : const SizedBox.shrink(),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Says on the map what it is doing, or why something is missing.
class MapNote extends StatelessWidget {
  final String text;
  final bool isLoading;
  final VoidCallback? onRetry;
  const MapNote(this.text, {super.key, this.isLoading = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final Widget note = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: dropRadius(16),
          boxShadow: AppShadow.card),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (isLoading)
          const SizedBox.square(
              dimension: 14, child: CircularProgressIndicator(strokeWidth: 2.4))
        else
          const Icon(Icons.error_outline_rounded,
              size: 18, color: AppColors.red),
        const SizedBox(width: 9),
        Flexible(
            child: Text(text, style: AppText.label.copyWith(fontSize: 13.5))),
        if (onRetry != null) ...[
          const SizedBox(width: 10),
          Text('Try again',
              style:
                  AppText.label.copyWith(fontSize: 13.5, color: AppColors.red)),
        ],
      ]),
    );
    return onRetry == null ? note : Pressable(onTap: onRetry!, child: note);
  }
}
