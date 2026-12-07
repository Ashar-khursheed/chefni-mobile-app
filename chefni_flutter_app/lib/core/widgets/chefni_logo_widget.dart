import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The Chefni wordmark, drawn from the supplied brand asset.
///
/// The artwork carries the ribbon tagline, which is unreadable below roughly
/// 120 logical pixels — so [showTagline] crops to the oval for app bars and
/// other tight spots.
class ChefniLogoWidget extends StatelessWidget {
  const ChefniLogoWidget({
    super.key,
    this.width = 160,
    this.isDark = true,
    this.showTagline = true,
  });

  final double width;

  /// Retained so existing call sites keep compiling; the asset reads on either
  /// ground, so it no longer changes what is drawn.
  final bool isDark;

  /// False keeps only the oval badge — the tagline is illegible when small.
  final bool showTagline;

  static const String _asset = 'assets/images/chefni_logo.png';

  /// The source art is 603x356 with the ribbon occupying the lower ~33%.
  static const double _fullRatio = 603 / 356;
  static const double _ovalRatio = 603 / 238;

  /// The source PNG was painted pink; the brand is blue now. A hue-rotation
  /// matrix shifts the pink badge to blue while leaving the white script and
  /// grey outline (zero saturation) untouched, so no new artwork is needed.
  /// Measured source hue ~345°, target (AppTheme.coralPrimary) hue ~216°.
  static ColorFilter get _blueShift => _hueRotation(-129);

  static ColorFilter _hueRotation(double degrees) {
    final radians = degrees * math.pi / 180;
    final cosA = math.cos(radians);
    final sinA = math.sin(radians);
    return ColorFilter.matrix(<double>[
      0.213 + cosA * 0.787 - sinA * 0.213,
      0.715 - cosA * 0.715 - sinA * 0.715,
      0.072 - cosA * 0.072 + sinA * 0.928,
      0,
      0,
      0.213 - cosA * 0.213 + sinA * 0.143,
      0.715 + cosA * 0.285 + sinA * 0.140,
      0.072 - cosA * 0.072 - sinA * 0.283,
      0,
      0,
      0.213 - cosA * 0.213 - sinA * 0.787,
      0.715 - cosA * 0.715 + sinA * 0.715,
      0.072 + cosA * 0.928 + sinA * 0.072,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (showTagline) {
      return ColorFiltered(
        colorFilter: _blueShift,
        child: Image.asset(
          _asset,
          width: width,
          fit: BoxFit.contain,
          semanticLabel: 'Chefni',
        ),
      );
    }

    // Crop the ribbon away rather than scaling the whole lockup down, so the
    // script stays as large as the space allows.
    return SizedBox(
      width: width,
      height: width / _ovalRatio,
      child: ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: _ovalRatio / _fullRatio,
          child: ColorFiltered(
            colorFilter: _blueShift,
            child: Image.asset(
              _asset,
              width: width,
              fit: BoxFit.contain,
              semanticLabel: 'Chefni',
            ),
          ),
        ),
      ),
    );
  }
}
