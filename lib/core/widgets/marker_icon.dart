import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'dart:math' as math;

class MarkerIcon extends StatelessWidget {
  const MarkerIcon({
    super.key,
    required this.emoji,
    this.size = 35,
    this.borderColor = AppColors.white,
    this.borderWidth = 3.0,
    this.fontSize = 22,
    this.isSelected = false,
    this.backgroundColor = AppColors.white,
  });

  final String emoji;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final double fontSize;
  final bool isSelected;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final feeling = StoryFeeling.fromEmoji(emoji);

    if (isSelected) {
      final pinWidth = size * 1.2;
      final pinHeight = size * 1.5;

      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          CustomPaint(
            size: Size(pinWidth, pinHeight),
            painter: MapPinPainter(
              color: backgroundColor.withAlpha(255),
              borderColor: AppColors.black.withAlpha(60),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(4.5),
            child: Container(
              width: pinWidth * 0.82,
              height: pinWidth * 0.82,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.black.withAlpha(80),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha(15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  feeling.emojiAssetPath,
                  width: fontSize * 1.4,
                  height: fontSize * 1.4,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor.withAlpha(230),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.black.withAlpha(60), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(15),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(
          feeling.emojiAssetPath,
          width: fontSize * 1.15,
          height: fontSize * 1.15,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class MapPinPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  MapPinPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final radius = width / 2;

    final path = Path();
    // Start from left middle of the circular bulb
    path.moveTo(0, radius);

    // Top semi-circle
    path.arcTo(
      Rect.fromCircle(center: Offset(radius, radius), radius: radius),
      math.pi,
      math.pi,
      false,
    );

    // Right swooping curve to the bottom tip
    path.quadraticBezierTo(width, height * 0.65, width / 2, height);

    // Left swooping curve from bottom tip back to left middle
    path.quadraticBezierTo(0, height * 0.65, 0, radius);

    path.close();

    // Fill
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Drop Shadow
    final shadowPaint = Paint()
      ..color = color.withAlpha(100)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    canvas.drawPath(path, shadowPaint);

    // Add white border around the pin using edge tracing
    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
