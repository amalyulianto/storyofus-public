import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:math' as math;
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/core/constants/width.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/features/stories/providers/story_provider.dart';
import 'package:pointofu_flutter/features/stories/widgets/web_stories_list.dart';
import 'package:pointofu_flutter/features/stories/widgets/mobile_stories_list.dart';

// Beautiful decorative widget for the screen header
class HeaderMascotDecoration extends StatelessWidget {
  const HeaderMascotDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Image.asset('assets/images/pou_header.png', fit: BoxFit.contain),
    );
  }
}

class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _activeSearchQuery = "";

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedStoriesProvider.notifier).fetchNextPage();
    }
  }

  void _handleSearch() {
    final query = _searchController.text.trim();
    setState(() {
      _activeSearchQuery = query;
    });
    ref.read(paginatedStoriesProvider.notifier).performSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    const Color warmBackground = Colors.white;
    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;

    if (isWeb) {
      return Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact Search Bar Row for Web Feed Column
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.lightBorder,
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.search_rounded,
                            color: AppColors.softGrey,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              textAlignVertical: TextAlignVertical.center,
                              onChanged: (value) => setState(() {}),
                              onSubmitted: (_) => _handleSearch(),
                              style: AppTextStyles.inter13Medium,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                hintText: "Search your name",
                                hintStyle: AppTextStyles.inter12Medium,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.softGrey,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _activeSearchQuery = "";
                                });
                                ref
                                    .read(paginatedStoriesProvider.notifier)
                                    .performSearch(null);
                              },
                            ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _handleSearch,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.brandPurple,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          "Search",
                          style: AppTextStyles.inter13SemiBold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Expanded List Column
            Expanded(
              child: WebStoriesList(scrollController: _scrollController),
            ),
          ],
        ),
      );
    }

    // --- MOBILE SCREEN SCROLL LAYOUT (Original) ---
    final double horizontalPadding =
        math.max(0, (MediaQuery.of(context).size.width - mobileMaxWidth) / 2) +
        18.0;

    return Scaffold(
      backgroundColor: warmBackground, // cozy pastel background
      endDrawer: const CustomSideDrawer(),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 0. Custom App Bar Row (Centered layout matching story details)
            SliverToBoxAdapter(
              child: CustomAppBar(
                title: "STORY OF US",
                horizontalPadding: horizontalPadding,
                rightButton: Builder(
                  builder: (buttonContext) {
                    return HamburgerMenuButton(
                      isCircle: false,
                      icon: CupertinoIcons.ellipsis,
                    );
                  },
                ),
              ),
            ),

            // 1. Cozy Editorial Header
            SliverPadding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                top: 8.0,
                bottom: 12.0,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Find stories about you here.',
                        style: AppTextStyles.editorialHeader34,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const HeaderMascotDecoration(),
                  ],
                ),
              ),
            ),

            // 2. Polished Search Bar Row
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 8.0,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    // Search Input Field
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.lightBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.softGrey,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                textAlignVertical: TextAlignVertical.center,
                                onChanged: (value) => setState(() {}),
                                onSubmitted: (_) => _handleSearch(),
                                style: AppTextStyles.inter14Medium,
                                decoration: InputDecoration(
                                  isCollapsed: true,
                                  hintText: "Search your name",
                                  hintStyle: AppTextStyles.inter13Medium
                                      .copyWith(color: AppColors.softGrey),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.softGrey,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _activeSearchQuery = "";
                                  });
                                  ref
                                      .read(paginatedStoriesProvider.notifier)
                                      .performSearch(null);
                                },
                              ),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Solid Purple Search Button
                    GestureDetector(
                      onTap: _handleSearch,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: AppColors.brandPurple,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandPurple.withAlpha(40),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "Search",
                            style: AppTextStyles.inter14SemiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Main Stories Feed (Single Column)
            SliverPadding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                top: 16.0,
                bottom: 84.0, // space for floating bottom bar
              ),
              sliver: MobileStoriesList(activeSearchQuery: _activeSearchQuery),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
