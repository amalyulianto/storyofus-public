import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'how_to_use_step.dart';
import 'how_to_use_tip_card.dart';

class HowToUseContent extends StatelessWidget {
  const HowToUseContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Getting Started",
          style: AppTextStyles.editorialHeader34.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Discover, share, and preserve stories tied to specific locations around the world.",
          style: AppTextStyles.inter13Medium.copyWith(
            fontSize: 14,
            color: AppColors.brandDarkGrey,
            height: 1.6,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 48),

        Text(
          "THE JOURNEY",
          style: AppTextStyles.editorialHeader13Tracking.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 4.0,
            color: AppColors.softGrey,
          ),
        ),
        const SizedBox(height: 24),

        const HowToUseStep(
          number: "01",
          icon: Icons.map_rounded,
          title: "Explore the World",
          description:
              "Navigate the interactive map to find stories left by others. Look for emoji markers representing the feelings at those locations.",
        ),
        const HowToUseStep(
          number: "02",
          icon: Icons.location_on_rounded,
          title: "Visit a Location",
          description:
              "When you're at a place that sparks a memory, or if you simply want to leave a mark, you're ready to share.",
        ),
        const HowToUseStep(
          number: "03",
          icon: Icons.history_edu_rounded,
          title: "Submit a Story",
          description:
              "Share who it's for, what you're thinking, and how you feel. Your story is pinned to your exact coordinates.",
        ),
        const HowToUseStep(
          number: "04",
          icon: Icons.auto_stories_rounded,
          title: "Read & Connect",
          description:
              "Browse the story list globally. Use search to find stories sent to you, or discover memories in your favorite spots.",
        ),
        const SizedBox(height: 24),
        const HowToUseTipCard(),
        const SizedBox(height: 60),
        const AppFooter(),
      ],
    );
  }
}
