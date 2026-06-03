import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class EmojiSelector extends StatelessWidget {
  final StoryFeeling selectedFeeling;
  final ValueChanged<StoryFeeling> onFeelingSelected;

  const EmojiSelector({
    super.key,
    required this.selectedFeeling,
    required this.onFeelingSelected,
  });

  @override
  Widget build(BuildContext context) {
    final displayedFeelings = StoryFeeling.values
        .where((f) => f.isSelectable)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final int crossAxisCount = constraints.maxWidth > 550 ? 7 : 4;
        const double spacing = 12.0;
        final double totalSpacing = spacing * (crossAxisCount - 1);
        final double itemWidth =
            (constraints.maxWidth - totalSpacing) / crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: displayedFeelings.map((feeling) {
            final bool isSelected = selectedFeeling == feeling;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onFeelingSelected(feeling);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: itemWidth,
                height: itemWidth * 1.25,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.white
                      : AppColors.white.withAlpha(100),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandPurple
                        : AppColors.lightBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: feeling.backgroundColor.withAlpha(40),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      feeling.emojiAssetPath,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      feeling.label,
                      style: isSelected
                          ? AppTextStyles.inter9Bold
                          : AppTextStyles.inter9Medium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
