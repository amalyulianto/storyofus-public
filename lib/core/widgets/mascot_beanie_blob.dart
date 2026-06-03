import 'package:flutter/material.dart';

// Reusable premium Mascot Widget using assets/images/pou_header.png
class MascotBeanieBlob extends StatelessWidget {
  final double size;
  const MascotBeanieBlob({super.key, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/pou_header.png',
        fit: BoxFit.contain,
      ),
    );
  }
}
