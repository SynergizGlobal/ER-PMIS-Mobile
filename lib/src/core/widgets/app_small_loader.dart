import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:er_pmis_mobile/src/core/constants/app_assets.dart';

/// Compact ring loader for inline, table, and icon-sized busy states.
///
/// Picks the navy or white ring from [onDark], or from the current theme
/// when [onDark] is omitted. Falls back to [CircularProgressIndicator] if
/// the Lottie asset fails to load.
class AppSmallLoader extends StatelessWidget {
  const AppSmallLoader({super.key, this.size = 24, this.onDark});

  /// White ring — filled / dark buttons and dark scrims.
  const AppSmallLoader.onDark({super.key, this.size = 24}) : onDark = true;

  final double size;

  /// When null, uses [ThemeData.brightness].
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final bool dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    final Color fallback = dark
        ? Colors.white
        : Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        dark ? AppAssets.loaderSmallOnDarkLottie : AppAssets.loaderSmallLottie,
        width: size,
        height: size,
        fit: BoxFit.contain,
        repeat: true,
        frameRate: FrameRate.max,
        addRepaintBoundary: true,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
              debugPrint('Small loader Lottie failed: $error\n$stackTrace');
              return CircularProgressIndicator(
                strokeWidth: size < 18 ? 2 : 2.4,
                color: fallback,
              );
            },
      ),
    );
  }
}
