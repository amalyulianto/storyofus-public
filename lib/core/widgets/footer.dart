import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Center(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              "©${DateTime.now().year} Story of Us",
              style: TextStyle(
                fontFamily: 'Cormorant Garamond',
                color: AppColors.black.withAlpha(150),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Connecting stories around the map.",
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.unfocused,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
