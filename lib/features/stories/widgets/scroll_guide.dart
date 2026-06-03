import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';

class ScrollGuide extends StatefulWidget {
  const ScrollGuide({super.key});

  @override
  State<ScrollGuide> createState() => _ScrollGuideState();
}

class _ScrollGuideState extends State<ScrollGuide>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0,
      end: 15,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                "tap or slide",
                style: TextStyle(fontSize: 10, color: AppColors.unfocused),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primary,
                size: 24,
              ),
            ],
          ),
        );
      },
    );
  }
}
