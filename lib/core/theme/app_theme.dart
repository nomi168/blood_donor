import 'package:flutter/material.dart';

/// The whole app is red, white and ink. Anything that needs attention is red,
/// everything else is ink on white.
abstract final class AppColors {
  static const Color red = Color(0xFFDE0A1E);
  static const Color redDeep = Color(0xFFB00717);

  /// Barely-red surfaces: inputs, quiet buttons, icon tiles.
  static const Color blush = Color(0xFFFFF3F4);
  static const Color blushStrong = Color(0xFFFBDDE0);

  static const Color ink = Color(0xFF241417);
  static const Color inkSoft = Color(0xFF705C60);
  static const Color line = Color(0xFFF0E4E6);
  static const Color white = Color(0xFFFFFFFF);
}

/// Shadows carry a little of the red, so cards lift off the page warmly
/// instead of sitting in grey.
abstract final class AppShadow {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D5A0A14), blurRadius: 4, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x125A0A14), blurRadius: 28, offset: Offset(0, 12)),
  ];
  static const List<BoxShadow> red = [
    BoxShadow(color: Color(0x40DE0A1E), blurRadius: 22, offset: Offset(0, 10)),
  ];
}

abstract final class AppText {
  static const String family = 'LibreFranklin';

  static const TextStyle display = TextStyle(
      fontFamily: family,
      fontSize: 32,
      height: 1.1,
      letterSpacing: -0.8,
      fontWeight: FontWeight.w800,
      color: AppColors.ink);
  static const TextStyle title = TextStyle(
      fontFamily: family,
      fontSize: 22,
      height: 1.2,
      letterSpacing: -0.4,
      fontWeight: FontWeight.w700,
      color: AppColors.ink);
  static const TextStyle heading = TextStyle(
      fontFamily: family,
      fontSize: 17,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
      color: AppColors.ink);
  static const TextStyle body = TextStyle(
      fontFamily: family,
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: AppColors.ink);
  static const TextStyle label = TextStyle(
      fontFamily: family,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const TextStyle caption = TextStyle(
      fontFamily: family,
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: AppColors.inkSoft);
}

/// A drop of blood lying on its side is a circle with one sharp corner. Cards,
/// buttons, avatars and chat bubbles all use that shape.
BorderRadius dropRadius(double radius, {Alignment tip = Alignment.topRight}) {
  const Radius sharp = Radius.circular(3);
  final Radius round = Radius.circular(radius);
  return BorderRadius.only(
    topLeft: tip == Alignment.topLeft ? sharp : round,
    topRight: tip == Alignment.topRight ? sharp : round,
    bottomLeft: tip == Alignment.bottomLeft ? sharp : round,
    bottomRight: tip == Alignment.bottomRight ? sharp : round,
  );
}

ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.red,
    primary: AppColors.red,
    onPrimary: AppColors.white,
    secondary: AppColors.ink,
    surface: AppColors.white,
    onSurface: AppColors.ink,
    error: AppColors.redDeep,
    outline: AppColors.line,
  );
  final RoundedRectangleBorder buttonShape =
      RoundedRectangleBorder(borderRadius: dropRadius(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.family,
    scaffoldBackgroundColor: AppColors.white,
    splashColor: AppColors.red.withValues(alpha: .06),
    highlightColor: AppColors.red.withValues(alpha: .04),
    dividerColor: AppColors.line,
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1.2),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.red,
      selectionColor: AppColors.blushStrong,
      selectionHandleColor: AppColors.red,
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.red),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.title,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.red,
        foregroundColor: AppColors.white,
        elevation: 0,
        textStyle: AppText.label.copyWith(fontSize: 16),
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.red,
        textStyle: AppText.label,
        shape: buttonShape,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: dropRadius(28)),
      titleTextStyle: AppText.title,
      contentTextStyle: AppText.body,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.red
              : AppColors.blushStrong),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _FlowTransition(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

/// Pages slide in a short distance while fading, instead of flying across.
class _FlowTransition extends PageTransitionsBuilder {
  const _FlowTransition();

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final Animation<double> curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(.08, 0), end: Offset.zero)
            .animate(curved),
        child: child,
      ),
    );
  }
}
