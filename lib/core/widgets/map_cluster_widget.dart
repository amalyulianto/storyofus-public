import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'marker_icon.dart';

class MapClusterWidget extends StatelessWidget {
  final int count;
  final bool isSelected;
  final String? emoji;
  final Color? color;

  const MapClusterWidget({
    super.key,
    required this.count,
    this.isSelected = false,
    this.emoji,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final feeling = emoji != null ? StoryFeeling.fromEmoji(emoji) : null;

    if (isSelected) {
      // Dark blue/purple theme matching the mockup image exactly
      const pinColor = AppColors
          .brandPurple; // Cozy brand blue-violet matching the mockup image

      // ==========================================
      // Adjustable Teardrop Pin Size Parameters
      // ==========================================
      const double pinWidth =
          38.0; // Width of the teardrop pin (adjust to resize)
      const double pinHeight =
          48.0; // Height of the teardrop pin (adjust to resize)
      const double emojiFontSize =
          18.0; // Font size of the emoji inside the bubble

      const double boxWidth = 54.0;
      const double boxHeight = 68.0;
      const double centerX = boxWidth / 2; // 27.0
      const double centerY = boxHeight / 2; // 34.0

      // Compute positioned layout dynamically relative to the center of the box (27, 34)
      const double pinLeft = centerX - (pinWidth / 2);
      const double pinTop = centerY - pinHeight;

      // Center the emoji bubble perfectly within the upper circular part of the teardrop
      const double emojiBubbleSize =
          pinWidth * 0.8; // fits snugly in the 42px top circle
      const double emojiLeft = centerX - (emojiBubbleSize / 2);
      final double emojiTop = pinTop + ((pinWidth - emojiBubbleSize) / 2);

      return SizedBox(
        width: boxWidth,
        height: boxHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 1. Concentric Pulsing Rings centered EXACTLY at the center of the box (27, 34)
            Positioned(
              left: centerX - 50,
              top: centerY - 50,
              width: 100,
              height: 100,
              child: const PulsingConcentricRings(color: pinColor),
            ),

            // 2. Standalone Teardrop Pin Path whose tip points EXACTLY to center of the box (27, 34)
            Positioned(
              left: pinLeft,
              top: pinTop,
              width: pinWidth,
              height: pinHeight,
              child: CustomPaint(
                painter: MapPinPainter(
                  color: pinColor,
                  borderColor: AppColors.black.withAlpha(60),
                ),
              ),
            ),

            // 3. Standalone Circular Container for Emoji centered in the circular top of pin
            Positioned(
              left: emojiLeft,
              top: emojiTop,
              width: emojiBubbleSize,
              height: emojiBubbleSize,
              child: ClipOval(
                child: Container(
                  color: AppColors.white,
                  alignment: Alignment.center,
                  child: feeling != null
                      ? Image.asset(
                          feeling.emojiAssetPath,
                          width: emojiFontSize * 1.4,
                          height: emojiFontSize * 1.4,
                          fit: BoxFit.contain,
                        )
                      : Text(
                          emoji ?? '😊',
                          style: const TextStyle(
                            fontSize: emojiFontSize,
                            height: 1.15,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Default concentric circle styles for unselected pins (8 distinct tiers)
    Color primaryColor;
    if (count == 1 && color != null) {
      primaryColor = color!;
    } else if (count <= 4) {
      primaryColor = AppColors.brandYellow; // Cozy gold/yellow
    } else if (count <= 10) {
      primaryColor = AppColors.brandBlue; // Cozy blue
    } else if (count <= 25) {
      primaryColor = AppColors.brandLightPurple; // Vibrant light purple
    } else if (count <= 70) {
      primaryColor = AppColors.brandPurple; // Deep brand purple
    } else if (count <= 200) {
      primaryColor = AppColors.brandCoral; // Vibrant coral-red
    } else if (count <= 1000) {
      primaryColor = AppColors.brandDeepPurple; // Dark/deep indigo/purple
    } else {
      primaryColor = AppColors.primary; // Sleek charcoal-black for 1000+
    }

    // Dynamic sizing based on density tiers
    final double innerSize;
    if (count <= 1) {
      innerSize = 26.0;
    } else if (count <= 4) {
      innerSize = 26.0;
    } else if (count <= 10) {
      innerSize = 30.0;
    } else if (count <= 25) {
      innerSize = 34.0;
    } else if (count <= 70) {
      innerSize = 38.0;
    } else if (count <= 200) {
      innerSize = 42.0;
    } else if (count <= 1000) {
      innerSize = 46.0;
    } else {
      innerSize = 52.0;
    }
    final double outerSize = innerSize + 14.0; // Concentric ring

    // Generate a rich, high-contrast version of the pastel feeling color for outer concentric borders
    Color richAccentColor = primaryColor;
    if (count == 1 && color != null) {
      final hsl = HSLColor.fromColor(primaryColor);
      richAccentColor = hsl
          .withLightness((hsl.lightness - 0.25).clamp(0.0, 1.0))
          .withSaturation((hsl.saturation + 0.35).clamp(0.0, 1.0))
          .toColor();
    }

    return SizedBox(
      width: outerSize,
      height: outerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Concentric Translucent Ring
          Container(
            width: outerSize,
            height: outerSize,
            decoration: BoxDecoration(
              color: count == 1 && color != null
                  ? richAccentColor.withAlpha(50)
                  : primaryColor.withAlpha(45),
              shape: BoxShape.circle,
              border: Border.all(
                color: count == 1 && color != null
                    ? richAccentColor.withAlpha(160)
                    : primaryColor.withAlpha(70),
                width: 1.0,
              ),
            ),
          ),
          // Inner Solid Glowing Circle
          Container(
            width: innerSize,
            height: innerSize,
            decoration: BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
              border: count == 1 && color != null
                  ? Border.all(
                      color: richAccentColor.withAlpha(160),
                      width: 1.0,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: count == 1 && color != null
                      ? richAccentColor.withAlpha(80)
                      : primaryColor.withAlpha(60),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: count == 1 && emoji != null
                  ? (feeling != null
                      ? Image.asset(
                          feeling.emojiAssetPath,
                          width: 18.0,
                          height: 18.0,
                          fit: BoxFit.contain,
                        )
                      : Text(
                          emoji!,
                          style: const TextStyle(
                            fontSize: 15.0,
                            height: 1.15, // Perfect centering
                          ),
                        ))
                  : Text(
                      count.toString(),
                      style: AppTextStyles.inter14SemiBold.copyWith(
                        color: AppColors.white,
                        fontSize: count <= 4
                            ? 11.0
                            : (count <= 10
                                ? 12.0
                                : (count <= 25
                                    ? 13.0
                                    : (count <= 70
                                        ? 14.0
                                        : (count <= 200
                                            ? 15.0
                                            : (count <= 1000 ? 16.0 : 18.0))))),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class PulsingConcentricRings extends StatefulWidget {
  final Color color;
  const PulsingConcentricRings({super.key, required this.color});

  @override
  State<PulsingConcentricRings> createState() => _PulsingConcentricRingsState();
}

class _PulsingConcentricRingsState extends State<PulsingConcentricRings>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Concentric radiating circles
            _buildRing(progress, 0.0),
            _buildRing(progress, 0.33),
            _buildRing(progress, 0.66),
          ],
        );
      },
    );
  }

  Widget _buildRing(double progress, double delayOffset) {
    double waveProgress = (progress + delayOffset) % 1.0;
    final double size = 20.0 + (80.0 * waveProgress);
    final double opacity = (1.0 - waveProgress) * 0.4;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.color.withAlpha((opacity * 255).toInt()),
      ),
    );
  }
}
