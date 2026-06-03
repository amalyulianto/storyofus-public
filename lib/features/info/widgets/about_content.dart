import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'about_info_card.dart';

class AboutContent extends StatelessWidget {
  const AboutContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 16),

        // App Logo Card with elegant floating look
        Padding(
          padding: const EdgeInsets.all(22.0),
          child: Image.asset(
            'assets/images/web_favicon.png',
            fit: BoxFit.contain,
            height: 150,
          ),
        ),
        const SizedBox(height: 12),

        Text(
          "Story of Us",
          style: AppTextStyles.editorialHeader34.copyWith(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
            letterSpacing: 1.0,
            height: 1.1,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "VERSION 1.0.0",
          style: AppTextStyles.interCaption.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: AppColors.softGrey,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 40),

        // Poetic Motto
        Text(
          "A living archive of human emotions.\nEvery place tells a story.",
          textAlign: TextAlign.center,
          style: AppTextStyles.editorialHeader18Italic.copyWith(
            fontSize: 22,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Story of Us is a digital canvas where shared experiences are preserved forever. We believe that memories shouldn't just exist in our heads, but should be anchored to the very soil where they were born.",
          textAlign: TextAlign.center,
          style: AppTextStyles.inter13Medium.copyWith(
            fontSize: 14,
            color: AppColors.brandDarkGrey,
            height: 1.7,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 48),

        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "OUR CORE VALUES",
            style: AppTextStyles.editorialHeader14Tracking.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 3.0,
              color: AppColors.brandDeepPurple,
            ),
          ),
        ),
        const SizedBox(height: 16),

        const AboutInfoCard(
          icon: Icons.favorite_rounded,
          title: "Connection",
          description:
              "Find stories sent specifically to you, or discover how other people feel about the places you visit every day.",
          gradientColor: AppColors.brandLavender,
        ),
        const SizedBox(height: 16),
        const AboutInfoCard(
          icon: Icons.auto_stories_rounded,
          title: "Preservation",
          description:
              "Keep your most special stories alive by pinning them to the exact coordinates where they happened.",
          gradientColor: AppColors.secondaryBlue,
        ),
        const SizedBox(height: 48),

        Text(
          "Created with 💜 for the world.",
          style: AppTextStyles.editorialHeader16Italic.copyWith(
            color: AppColors.brandDarkGrey,
            fontSize: 16,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 60),
        const AppFooter(),
      ],
    );
  }
}
