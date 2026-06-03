import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/core/data/story_repository.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Provider for the Story Repository
final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  return StoryRepository();
});

/// State for paginated stories
class StoriesState {
  final List<Story> stories;
  final bool hasMore;
  final bool isLoadingMore;
  final String? searchQuery;
  final String? error;

  StoriesState({
    required this.stories,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.searchQuery,
    this.error,
  });

  StoriesState copyWith({
    List<Story>? stories,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? error,
  }) {
    return StoriesState(
      stories: stories ?? this.stories,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      error:
          error, // If passed null, it resets to null. If not passed, keeps previous?
      // Actually standard copyWith for nullable fields usually allows nulling out.
    );
  }
}

/// Simple provider that fetches ALL stories (used by the map for clustering)
final storiesProvider = AsyncNotifierProvider<StoriesNotifier, List<Story>>(() {
  return StoriesNotifier();
});

class StoriesNotifier extends AsyncNotifier<List<Story>> {
  RealtimeChannel? _subscription;

  @override
  Future<List<Story>> build() async {
    _setupRealtime();
    final repository = ref.watch(storyRepositoryProvider);
    final rawData = await repository.fetchStories();
    return rawData.map((m) => Story.fromMap(m)).toList();
  }

  void _setupRealtime() {
    _subscription = Supabase.instance.client
        .channel('public:stories_all')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'pointofu',
          callback: (payload) {
            final newStory = Story.fromMap(payload.newRecord);
            if (state.hasValue) {
              final current = state.value!;
              if (!current.any((m) => m.id == newStory.id)) {
                state = AsyncValue.data([newStory, ...current]);
              }
            }
          },
        )
        .subscribe();
    ref.onDispose(() => _subscription?.unsubscribe());
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(storyRepositoryProvider);
      final rawData = await repository.fetchStories();
      state = AsyncValue.data(rawData.map((m) => Story.fromMap(m)).toList());
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Paginated provider for the stories list screen
final paginatedStoriesProvider =
    AsyncNotifierProvider<PaginatedStoriesNotifier, StoriesState>(() {
      return PaginatedStoriesNotifier();
    });

class PaginatedStoriesNotifier extends AsyncNotifier<StoriesState> {
  RealtimeChannel? _subscription;
  static const int _pageSize = 20;

  @override
  Future<StoriesState> build() async {
    _setupRealtime();
    final repository = ref.watch(storyRepositoryProvider);
    final rawData = await repository.fetchStories(from: 0, to: _pageSize - 1);
    final stories = rawData.map((m) => Story.fromMap(m)).toList();

    return StoriesState(stories: stories, hasMore: stories.length >= _pageSize);
  }

  void _setupRealtime() {
    _subscription = Supabase.instance.client
        .channel('public:stories_paginated')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'pointofu',
          callback: (payload) {
            final newStory = Story.fromMap(payload.newRecord);
            if (state.hasValue) {
              final current = state.value!;

              // Only add if it matches current search query (if any)
              bool matchesSearch = true;
              if (current.searchQuery != null &&
                  current.searchQuery!.isNotEmpty) {
                final q = current.searchQuery!.toLowerCase();
                matchesSearch = newStory.recipient.toLowerCase().contains(q);
              }

              if (matchesSearch &&
                  !current.stories.any((m) => m.id == newStory.id)) {
                state = AsyncValue.data(
                  current.copyWith(stories: [newStory, ...current.stories]),
                );
              }
            }
          },
        )
        .subscribe();
    ref.onDispose(() => _subscription?.unsubscribe());
  }

  /// Reset the list and fetch with a new search query
  Future<void> performSearch(String? query) async {
    final search = (query == null || query.trim().isEmpty)
        ? null
        : query.trim();

    // If query is same as current, don't re-search
    if (state.hasValue && state.value!.searchQuery == search) return;

    state = const AsyncValue.loading();
    try {
      final repository = ref.read(storyRepositoryProvider);
      final rawData = await repository.fetchStories(
        from: 0,
        to: _pageSize - 1,
        searchQuery: search,
      );
      final stories = rawData.map((m) => Story.fromMap(m)).toList();
      state = AsyncValue.data(
        StoriesState(
          stories: stories,
          hasMore: stories.length >= _pageSize,
          searchQuery: search,
        ),
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refresh() async {
    if (!state.hasValue) return;
    final currentQuery = state.value!.searchQuery;

    state = const AsyncValue.loading();
    try {
      final repository = ref.read(storyRepositoryProvider);
      final rawData = await repository.fetchStories(
        from: 0,
        to: _pageSize - 1,
        searchQuery: currentQuery,
      );
      final stories = rawData.map((m) => Story.fromMap(m)).toList();
      state = AsyncValue.data(
        StoriesState(
          stories: stories,
          hasMore: stories.length >= _pageSize,
          searchQuery: currentQuery,
        ),
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> fetchNextPage() async {
    if (!state.hasValue ||
        state.value!.isLoadingMore ||
        !state.value!.hasMore) {
      return;
    }

    final current = state.value!;
    // Clear previous error when trying again
    state = AsyncValue.data(current.copyWith(isLoadingMore: true, error: null));

    try {
      final repository = ref.read(storyRepositoryProvider);
      final from = current.stories.length;
      final to = from + _pageSize - 1;

      final rawData = await repository.fetchStories(
        from: from,
        to: to,
        searchQuery: current.searchQuery,
      );
      final newStories = rawData.map((m) => Story.fromMap(m)).toList();

      if (newStories.isEmpty) {
        state = AsyncValue.data(
          current.copyWith(hasMore: false, isLoadingMore: false),
        );
        return;
      }

      final existingIds = current.stories.map((m) => m.id).toSet();
      final filteredNew = newStories
          .where((m) => !existingIds.contains(m.id))
          .toList();

      state = AsyncValue.data(
        current.copyWith(
          stories: [...current.stories, ...filteredNew],
          hasMore: newStories.length == _pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      // Keep existing data but signal the error
      state = AsyncValue.data(
        current.copyWith(
          isLoadingMore: false,
          error: "Failed to load more stories. Please try again.",
        ),
      );
    }
  }
}
