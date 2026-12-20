import 'dart:io';
import 'dart:ui' as ui;

import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:sizer/sizer.dart';

final GlobalKey _shot = GlobalKey();

/// Set UI_SHOTS to a folder to also save every page as a PNG.
final String? _folder = Platform.environment['UI_SHOTS'];

Future<void> prepareApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  await Firebase.initializeApp();
  GoogleMapsFlutterPlatform.instance = _FakeMaps();
  await _loadFonts();
}

/// There is no native map in a test, so a plain area stands in for it.
class _FakeMaps extends GoogleMapsFlutterPlatform {
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) =>
      const ColoredBox(color: Color(0xFFF3D3D7), child: SizedBox.expand());
}

Future<void> _loadFonts() async {
  final FontLoader text = FontLoader(AppText.family);
  for (final String weight in [
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold'
  ]) {
    text.addFont(_read('fonts/LibreFranklin-$weight.ttf'));
  }
  await text.load();
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final FontLoader icons = FontLoader('MaterialIcons')
    ..addFont(_read(
        '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf'));
  await icons.load();
}

Future<ByteData> _read(String path) async =>
    ByteData.sublistView(await File(path).readAsBytes());

/// Opens [page] on a phone screen, lets its entrance finish and fails if
/// anything overflows or throws.
Future<void> showPage(WidgetTester tester, String name, Widget page,
    {Size size = const Size(390, 844),
    Future<void> Function()? then,
    bool tearDownPage = true}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: Sizer(
      builder: (_, __, ___) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: EasyLoading.init(),
        home: page,
      ),
    ),
  ));
  await settle(tester);
  if (then != null) {
    await then();
    await settle(tester);
  }
  await saveShot(tester, name);
  expect(tester.takeException(), isNull, reason: name);
  if (tearDownPage) {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    await Get.deleteAll(force: true);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> saveShot(WidgetTester tester, String name) async {
  if (_folder == null) return;
  // Tests draw shadows as hard shapes unless told otherwise
  debugDisableShadows = false;
  tester.binding.reassembleApplication();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    for (final Element element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element,
          onError: (_, __) {});
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));
  });
  await tester.pump();
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 1.4);
    final ByteData? bytes =
        await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_folder/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  debugDisableShadows = true;
}
