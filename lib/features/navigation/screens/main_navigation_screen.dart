import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/features/stories/screens/stories_screen.dart';
import 'package:pointofu_flutter/features/explore/screens/explore_screen.dart';
import 'package:pointofu_flutter/features/submit/screens/submit_screen.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/navigation/widgets/web_floating_overlay.dart';
import 'package:pointofu_flutter/features/navigation/widgets/web_navigation_sidebar.dart';

enum WebOverlayType { none, story, info }

class WebOverlayNotifier extends Notifier<WebOverlayType> {
  @override
  WebOverlayType build() => WebOverlayType.none;

  void update(WebOverlayType val) {
    state = val;
  }
}

final activeWebOverlayProvider =
    NotifierProvider<WebOverlayNotifier, WebOverlayType>(
      () => WebOverlayNotifier(),
    );

class WebStoryNotifier extends Notifier<Story?> {
  @override
  Story? build() => null;

  void update(Story? val) {
    state = val;
  }
}

final activeWebStoryProvider = NotifierProvider<WebStoryNotifier, Story?>(
  () => WebStoryNotifier(),
);

class WebStoriesNotifier extends Notifier<List<Story>> {
  @override
  List<Story> build() => const [];

  void update(List<Story> val) {
    state = val;
  }
}

final activeWebStoriesProvider =
    NotifierProvider<WebStoriesNotifier, List<Story>>(
      () => WebStoriesNotifier(),
    );

class WebLocationSearchNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void update(String? val) {
    state = val;
  }
}

final webLocationSearchProvider =
    NotifierProvider<WebLocationSearchNotifier, String?>(
      () => WebLocationSearchNotifier(),
    );

class WebNavigationIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void update(int val) {
    state = val;
  }
}

final webNavigationIndexProvider =
    NotifierProvider<WebNavigationIndexNotifier, int>(
      () => WebNavigationIndexNotifier(),
    );

class MainNavigationScreen extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationScreen({super.key, required this.navigationShell});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  final TextEditingController _webSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(webNavigationIndexProvider.notifier)
          .update(widget.navigationShell.currentIndex);
    });
  }

  @override
  void didUpdateWidget(MainNavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.navigationShell.currentIndex !=
        oldWidget.navigationShell.currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(webNavigationIndexProvider.notifier)
            .update(widget.navigationShell.currentIndex);
      });
    }
  }

  void _goBranch(int index) {
    HapticFeedback.selectionClick();
    ref.read(webNavigationIndexProvider.notifier).update(index);
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  void dispose() {
    _webSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color inactiveColor = AppColors.softGrey;
    const Color warmNavbarBg = AppColors.white;
    const Color lightBorder = AppColors.lightBorder;

    final currentIndex = widget.navigationShell.currentIndex;
    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;

    if (isWeb) {
      final activeOverlay = ref.watch(activeWebOverlayProvider);
      final activeStory = ref.watch(activeWebStoryProvider);

      return Scaffold(
        backgroundColor: AppColors.webBackground,
        body: Row(
          children: [
            // 1. LEFT SIDEBAR (Width: 240)
            WebNavigationSidebar(
              currentIndex: currentIndex,
              onBranchSelected: _goBranch,
            ),

            // 2. RIGHT CONTENT PANEL (Expanded)
            Expanded(
              child: Stack(
                children: [
                  // Background Main area: ExploreScreen Map (index 0) or Map Split layout!
                  Positioned.fill(
                    child: Row(
                      children: [
                        // Middle column for Feed or Submit tabs
                        if (currentIndex == 1) // Feed Tab
                          const SizedBox(width: 420, child: StoriesScreen()),
                        if (currentIndex == 2) // Submit Tab (Write)
                          const SizedBox(width: 420, child: SubmitScreen()),
                        // Map takes up the remaining expanded space!
                        const Expanded(child: ExploreScreen()),
                      ],
                    ),
                  ),

                  // Floating Overlay on top of the Map!
                  if (activeOverlay != WebOverlayType.none)
                    Positioned(
                      top: 24,
                      right: 24,
                      bottom: 24,
                      child: WebFloatingOverlay(
                        overlay: activeOverlay,
                        story: activeStory,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // --- MOBILE SCROLL LAYOUT (Original) ---
    return Scaffold(
      backgroundColor: AppColors.webBackground, // Warm screen background
      body: Stack(
        children: [
          // 1. The main feature content area
          Positioned.fill(child: widget.navigationShell),

          // 2. The Custom Bottom Navigation Bar container
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: warmNavbarBg,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandDeepPurple.withAlpha(10),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
                border: const Border(
                  top: BorderSide(color: lightBorder, width: 1.0),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 64,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // LEFT TAB: Explore (Index 0)
                      Expanded(
                        child: Material(
                          color: AppColors.transparent,
                          borderRadius: BorderRadius.circular(50),
                          child: InkWell(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(50),
                              bottomLeft: Radius.circular(50),
                            ),
                            onTap: () => _goBranch(0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  currentIndex == 0
                                      ? CupertinoIcons.compass_fill
                                      : CupertinoIcons.compass,
                                  size: 24,
                                  color: currentIndex == 0
                                      ? AppColors.brandPurple
                                      : inactiveColor,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Explore',
                                  style: AppTextStyles.inter11Medium.copyWith(
                                    fontWeight: currentIndex == 0
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: currentIndex == 0
                                        ? AppColors.brandPurple
                                        : inactiveColor,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // MIDDLE TAB: STORIES (Index 1)
                      Expanded(
                        child: Material(
                          color: AppColors.transparent,
                          child: InkWell(
                            onTap: () => _goBranch(1),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  currentIndex == 1
                                      ? CupertinoIcons.book_fill
                                      : CupertinoIcons.book,
                                  size: 22,
                                  color: currentIndex == 1
                                      ? AppColors.brandPurple
                                      : inactiveColor,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Feed',
                                  style: AppTextStyles.inter11Medium.copyWith(
                                    fontWeight: currentIndex == 1
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: currentIndex == 1
                                        ? AppColors.brandPurple
                                        : inactiveColor,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // RIGHT TAB: Submit (Index 2)
                      Expanded(
                        child: Material(
                          color: AppColors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(50),
                              bottomRight: Radius.circular(50),
                            ),
                            onTap: () => _goBranch(2),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  currentIndex == 2
                                      ? CupertinoIcons.mail_solid
                                      : CupertinoIcons.mail,
                                  size: 22,
                                  color: currentIndex == 2
                                      ? AppColors.brandPurple
                                      : inactiveColor,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Write',
                                  style: AppTextStyles.inter11Medium.copyWith(
                                    fontWeight: currentIndex == 2
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: currentIndex == 2
                                        ? AppColors.brandPurple
                                        : inactiveColor,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Floating glowing central Stories button (Index 1)
        ],
      ),
    );
  }
}
