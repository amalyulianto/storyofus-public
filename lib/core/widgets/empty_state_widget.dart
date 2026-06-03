import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'mascot_beanie_blob.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 900),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: child,
            );
          },
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha(220),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.brandDeepPurple.withAlpha(35),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandDeepPurple.withAlpha(12),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Hero Mascot + Semantic Badge
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const MascotBeanieBlob(size: 90),
                    Positioned(
                      bottom: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandDeepPurple.withAlpha(25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          size: 18,
                          color: AppColors.brandPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // 2. Premium Branded Title
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.editorialHeader18Bold.copyWith(
                    color: AppColors.brandDeepPurple,
                    fontSize: 20,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 10),

                // 3. Cozy Description Subtitle
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.inter13Medium.copyWith(
                    color: AppColors.textGrey,
                    height: 1.5,
                  ),
                ),

                // 4. Primary Action Button
                if (buttonText != null && onButtonPressed != null) ...[
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: onButtonPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shadowColor: AppColors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          buttonText!.toUpperCase(),
                          style: AppTextStyles.inter12Medium.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
