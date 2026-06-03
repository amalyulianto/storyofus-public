import 'package:go_router/go_router.dart';
import '../../features/navigation/screens/main_navigation_screen.dart';
import '../domain/models/story.dart';
import '../../features/stories/screens/story_detail_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/stories/screens/stories_screen.dart';
import '../../features/submit/screens/submit_screen.dart';
import '../../features/info/screens/info_screen.dart';
import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final GlobalKey<NavigatorState> _shellNavigatorExploreKey =
    GlobalKey<NavigatorState>(debugLabel: 'explore');
final GlobalKey<NavigatorState> _shellNavigatorStoriesKey =
    GlobalKey<NavigatorState>(debugLabel: 'stories');
final GlobalKey<NavigatorState> _shellNavigatorSubmitKey =
    GlobalKey<NavigatorState>(debugLabel: 'submit');

class AppRouter {
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/explore',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/explore'),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainNavigationScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorExploreKey,
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorStoriesKey,
            routes: [
              GoRoute(
                path: '/stories',
                builder: (context, state) => const StoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSubmitKey,
            routes: [
              GoRoute(
                path: '/submit',
                builder: (context, state) => const SubmitScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/how-to-use',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const InfoScreen(section: InfoSection.help),
      ),
      GoRoute(
        path: '/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const InfoScreen(section: InfoSection.about),
      ),
      GoRoute(
        path: '/terms',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const InfoScreen(section: InfoSection.terms),
      ),
      GoRoute(
        path: '/report',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, String>?;
          final prefilledType = extra?['prefilledType'];
          final prefilledMessage = extra?['prefilledMessage'];
          return InfoScreen(
            section: InfoSection.report,
            prefilledType: prefilledType,
            prefilledMessage: prefilledMessage,
          );
        },
      ),
      GoRoute(
        path: '/story/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final story = state.extra as Story?;
          return StoryDetailScreen(story: story, storyId: id);
        },
      ),
    ],
  );
}
