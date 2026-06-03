import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'mascot_beanie_blob.dart';

class LoadingStateWidget extends StatefulWidget {
  final String message;

  const LoadingStateWidget({super.key, this.message = "Loading..."});

  @override
  State<LoadingStateWidget> createState() => _LoadingStateWidgetState();
}

class _LoadingStateWidgetState extends State<LoadingStateWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = Tween<double>(begin: 0.0, end: -12.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutSine,
      ),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. Bobbing Mascot
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _animation.value),
                child: child,
              );
            },
            child: const MascotBeanieBlob(size: 70),
          ),
          const SizedBox(height: 28),

          // 2. Custom Spinner Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha(200),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandDeepPurple.withAlpha(8),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppColors.brandPurple,
                strokeWidth: 2,
                strokeCap: StrokeCap.round,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Branded Typography Loading Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              widget.message.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTextStyles.editorialHeader14Regular.copyWith(
                color: AppColors.brandDeepPurple.withAlpha(180),
                letterSpacing: 2.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
