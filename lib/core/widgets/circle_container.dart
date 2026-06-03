import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class CircleContainer extends StatelessWidget {
  const CircleContainer({
    super.key,
    this.size,
    this.padding,
    this.color = AppColors.white,
    this.boxShadow,
    this.border,
    this.child,
    this.sigma = 0,
  });

  final double? size;
  final EdgeInsetsGeometry? padding;
  final Color color;
  final List<BoxShadow>? boxShadow;
  final BoxBorder? border;
  final Widget? child;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: size,
      height: size,
      padding: padding,
      decoration: BoxDecoration(
        color: sigma > 0 ? color : color,
        shape: BoxShape.circle,
        boxShadow: boxShadow,
        border: border,
      ),
      child: child,
    );

    if (sigma > 0) {
      return ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: content,
        ),
      );
    }

    return content;
  }
}
