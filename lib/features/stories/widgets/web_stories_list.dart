import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/features/stories/providers/story_provider.dart';
import 'package:pointofu_flutter/features/navigation/screens/main_navigation_screen.dart';

class WebStoriesList extends ConsumerWidget {
  final ScrollController scrollController;

  const WebStoriesList({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsyncValue = ref.watch(paginatedStoriesProvider);

    return storiesAsyncValue.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.brandPurple),
      ),
      error: (error, stack) {
        return Center(
          child: EmptyStateWidget(
            icon: Icons.wifi_off,
            title: "Failed to load",
            subtitle: "Please try again later.",
            buttonText: "Try Again",
            onButtonPressed: () =>
                ref.read(paginatedStoriesProvider.notifier).refresh(),
          ),
        );
      },
      data: (storiesState) {
        final stories = storiesState.stories;

        if (stories.isEmpty) {
          return Center(
            child: EmptyStateWidget(
              icon: Icons.search_off,
              title: "No stories found",
              subtitle: "Try searching for a different name.",
            ),
          );
        }

        final showBottomWidget = storiesState.hasMore || storiesState.error != null;

        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: stories.length + (showBottomWidget ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == stories.length) {
              if (storiesState.error != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          storiesState.error!,
                          style: AppTextStyles.inter12Medium.copyWith(
                            color: AppColors.softGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () {
                            ref
                                .read(paginatedStoriesProvider.notifier)
                                .fetchNextPage();
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(
                            "Retry",
                            style: AppTextStyles.inter13SemiBold.copyWith(
                              color: AppColors.brandPurple,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.brandPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.brandPurple,
                      strokeWidth: 2.5,
                    ),
                  ),
                ),
              );
            }

            final story = stories[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: StoryCard(
                story: story,
                onTap: () {
                  ref.read(activeWebStoriesProvider.notifier).update([story]);
                  ref.read(activeWebStoryProvider.notifier).update(story);
                  ref
                      .read(activeWebOverlayProvider.notifier)
                      .update(WebOverlayType.story);
                },
              ),
            );
          },
        );
      },
    );
  }
}
