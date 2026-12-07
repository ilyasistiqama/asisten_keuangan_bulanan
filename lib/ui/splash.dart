import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Same colour and logo as the native Android splash (values/colors.xml,
/// drawable-*/splash_logo.png), so the hand-off from it is invisible.
const splashBackground = Color(0xFF059669);
const splashLogo = AssetImage('assets/icon/splash_logo.png');

/// Logical size the native splash draws the logo at (Android 12+ icon size).
const _logoSize = 240.0;

class BrandSplash extends StatelessWidget {
  const BrandSplash({super.key});

  @override
  Widget build(BuildContext context) => const AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: splashBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: ColoredBox(
      color: splashBackground,
      child: Center(
        child: Image(image: splashLogo, width: _logoSize, height: _logoSize, gaplessPlayback: true),
      ),
    ),
  );
}
