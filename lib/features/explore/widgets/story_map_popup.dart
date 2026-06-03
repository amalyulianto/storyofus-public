import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/widgets/story_card.dart';

class StoryMapPopup extends StatefulWidget {
  final List<Story> stories;
  final VoidCallback onClose;

  const StoryMapPopup({
    super.key,
    required this.stories,
    required this.onClose,
  });

  @override
  State<StoryMapPopup> createState() => _StoryMapPopupState();
}

class _StoryMapPopupState extends State<StoryMapPopup> {
  int _currentPageIndex = 0;

  @override
  void didUpdateWidget(StoryMapPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset page index if the stories list changes
    if (widget.stories != oldWidget.stories) {
      _currentPageIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty) return const SizedBox.shrink();

    final story = widget.stories[_currentPageIndex];

    return Container(
      padding: EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        bottom: 64.0 + MediaQuery.paddingOf(context).bottom,
        top: 8.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The floating StoryCard itself
          StoryCard(
            story: story,
            onTap: () => context.go('/story/${story.id}', extra: story),
          ),

          // PAGINATION (Visible only if multiple stories selected)
          if (widget.stories.length > 1) ...[
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandDeepPurple.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: AppColors.lightBorder),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: _currentPageIndex > 0
                        ? AppColors.brandPurple
                        : AppColors.outlineLight,
                    onPressed: _currentPageIndex > 0
                        ? () => setState(() => _currentPageIndex--)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      widget.stories.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPageIndex == index
                              ? AppColors.brandPurple
                              : AppColors.outlineLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: _currentPageIndex < widget.stories.length - 1
                        ? AppColors.brandPurple
                        : AppColors.outlineLight,
                    onPressed: _currentPageIndex < widget.stories.length - 1
                        ? () => setState(() => _currentPageIndex++)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
