import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/stories/providers/story_provider.dart';

class MobileStoriesList extends ConsumerWidget {
  final String activeSearchQuery;

  const MobileStoriesList({super.key, required this.activeSearchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsyncValue = ref.watch(paginatedStoriesProvider);

    return storiesAsyncValue.when(
      loading: () => const SliverToBoxAdapter(child: StoryListShimmer()),
      error: (error, stack) {
        bool isOffline =
            error.toString().contains("No internet") ||
            error.toString().contains("SocketException");
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 40.0),
            child: EmptyStateWidget(
              icon: Icons.wifi_off,
              title: isOffline ? "You're offline" : "Failed to load stories.",
              subtitle: isOffline
                  ? "Please check your network and try again."
                  : "We couldn't reach the servers. Try again later.",
              buttonText: "Try Again",
              onButtonPressed: () =>
                  ref.read(paginatedStoriesProvider.notifier).refresh(),
            ),
          ),
        );
      },
      data: (storiesState) {
        final stories = storiesState.stories;

        if (stories.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 40.0),
              child: EmptyStateWidget(
                icon: Icons.search_off,
                title: activeSearchQuery.isEmpty
                    ? "No stories yet"
                    : "No stories found.",
                subtitle: activeSearchQuery.isEmpty
                    ? "Switch to the map or hit Submit to leave your first story!"
                    : "Try searching for a different name, place or story message.",
              ),
            ),
          );
        }

        final showBottomWidget = storiesState.hasMore || storiesState.error != null;

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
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
              return StoryCard(
                story: story,
                onTap: () => context.go('/story/${story.id}', extra: story),
              );
            },
            childCount: stories.length + (showBottomWidget ? 1 : 0),
          ),
        );
      },
    );
  }
}
