import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/constants/links.dart';
import 'package:pointofu_flutter/features/navigation/screens/main_navigation_screen.dart';
import '../../info/widgets/about_content.dart';
import '../../info/widgets/how_to_use_content.dart';
import '../../info/widgets/report_content.dart';
import '../../info/widgets/terms_content.dart';

class WebFloatingOverlay extends ConsumerStatefulWidget {
  final WebOverlayType overlay;
  final Story? story;

  const WebFloatingOverlay({
    super.key,
    required this.overlay,
    required this.story,
  });

  @override
  ConsumerState<WebFloatingOverlay> createState() => _WebFloatingOverlayState();
}

class _WebFloatingOverlayState extends ConsumerState<WebFloatingOverlay> {
  int _selectedInfoTab = 0;

  String _formatDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  Widget _buildTabSelector() {
    final tabs = ["About", "Help", "Report", "Terms"];
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.webBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedInfoTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedInfoTab = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.white : AppColors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.brandDeepPurple.withAlpha(8),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: AppTextStyles.inter12SemiBold.copyWith(
                    color: isSelected
                        ? AppColors.brandDeepPurple
                        : AppColors.softGrey,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overlay = widget.overlay;
    final story = widget.story;
    final activeStories = ref.watch(activeWebStoriesProvider);
    final int currentIndex = story != null ? activeStories.indexOf(story) : -1;

    return Container(
      width: 380,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(15),
            blurRadius: 30,
            offset: const Offset(-6, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Close button header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                overlay == WebOverlayType.story
                    ? "Story Details"
                    : "INFO & SUPPORT",
                style: AppTextStyles.interCaption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.softGrey,
                  letterSpacing: 1.0,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                color: AppColors.softGrey,
                onPressed: () {
                  ref
                      .read(activeWebOverlayProvider.notifier)
                      .update(WebOverlayType.none);
                  ref.read(activeWebStoryProvider.notifier).update(null);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Render tab selector if Info Overlay is active
          if (overlay == WebOverlayType.info) ...[
            _buildTabSelector(),
            const SizedBox(height: 24),
          ],

          // Scrollable Dynamic Content
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (overlay == WebOverlayType.story && story != null) ...[
                    // To [Recipient] Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.webBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.lightBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                story.feeling.emojiAssetPath,
                                width: 16,
                                height: 16,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "To ${story.recipient}",
                                style: AppTextStyles.inter12SemiBold.copyWith(
                                  color: AppColors.brandDeepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Cormorant Quote & Mascot Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            '“${story.message}”',
                            style: AppTextStyles.editorialHeader18Italic
                                .copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          story.feeling.mascotAssetPath,
                          width: 90,
                          height: 90,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Location Pin, name, and Sent Date
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 18,
                          color: AppColors.brandPurple,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            story.locationTag ?? story.locationName,
                            style: AppTextStyles.inter13Medium.copyWith(
                              color: AppColors.brandDeepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 24.0),
                      child: Text(
                        "${story.lat}, ${story.lng}",
                        style: AppTextStyles.inter12Medium,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 24.0),
                      child: Text(
                        "Sent on ${_formatDate(story.createdAt)}",
                        style: AppTextStyles.inter12Medium,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Action buttons (Share & Report)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            context.push('/story/${story.id}', extra: story);
                          },
                          icon: const Icon(CupertinoIcons.map, size: 16),
                          label: Text(
                            "Full View",
                            style: AppTextStyles.inter12SemiBold,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.brandDeepPurple,
                            side: const BorderSide(
                              color: AppColors.lightBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Share options',
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: AppColors.brandDeepPurple.withAlpha(20),
                              width: 0.5,
                            ),
                          ),
                          color: AppColors.white,
                          elevation: 6,
                          offset: const Offset(0, 48),
                          onSelected: (value) {
                            final storyUrl =
                                "${AppLinks.baseUrl}/story/${story.id}";
                            if (value == 'copy_link') {
                              Clipboard.setData(ClipboardData(text: storyUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_outline,
                                        color: AppColors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Link copied to clipboard!",
                                        style: AppTextStyles.inter12SemiBold
                                            .copyWith(color: AppColors.white),
                                      ),
                                    ],
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.brandPurple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } else if (value == 'share_story') {
                              Share.share(
                                "Check out this story on PointOfU: $storyUrl",
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem<String>(
                              value: 'copy_link',
                              height: 40,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.copy_all_outlined,
                                    color: AppColors.brandDeepPurple,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Copy Link",
                                    style: AppTextStyles.inter12SemiBold
                                        .copyWith(
                                          color: AppColors.brandDeepPurple,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'share_story',
                              height: 40,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.share_outlined,
                                    color: AppColors.brandDeepPurple,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Share Story",
                                    style: AppTextStyles.inter12SemiBold
                                        .copyWith(
                                          color: AppColors.brandDeepPurple,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.lightBorder),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical:
                                  12, // Match OutlinedButton height exactly
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.share_outlined,
                                  color: AppColors.brandDeepPurple,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Share",
                                  style: AppTextStyles.inter12SemiBold.copyWith(
                                    color: AppColors.brandDeepPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedInfoTab = 2; // Report tab
                            });
                            ref
                                .read(activeWebOverlayProvider.notifier)
                                .update(WebOverlayType.info);
                          },
                          icon: const Icon(Icons.flag_outlined, size: 16),
                          label: Text(
                            "Report",
                            style: AppTextStyles.inter12SemiBold,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.softGrey,
                            side: const BorderSide(
                              color: AppColors.lightBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Bottom Dashed Box matching Image 3
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.webBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mail_outline_rounded,
                            color: AppColors.brandPurple,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "The story stays here forever as the footprint of your connected memories.",
                              style: AppTextStyles.inter11Medium.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (activeStories.length > 1 && currentIndex != -1) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: Container(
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: currentIndex > 0
                                    ? AppColors.brandPurple
                                    : AppColors.outlineLight,
                                onPressed: currentIndex > 0
                                    ? () {
                                        ref
                                            .read(
                                              activeWebStoryProvider.notifier,
                                            )
                                            .update(
                                              activeStories[currentIndex - 1],
                                            );
                                      }
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  activeStories.length,
                                  (index) => Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: currentIndex == index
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
                                color: currentIndex < activeStories.length - 1
                                    ? AppColors.brandPurple
                                    : AppColors.outlineLight,
                                onPressed:
                                    currentIndex < activeStories.length - 1
                                    ? () {
                                        ref
                                            .read(
                                              activeWebStoryProvider.notifier,
                                            )
                                            .update(
                                              activeStories[currentIndex + 1],
                                            );
                                      }
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ] else if (overlay == WebOverlayType.info) ...[
                    // Unified Switchable Info & Support Panel Content
                    if (_selectedInfoTab == 0) const AboutContent(),
                    if (_selectedInfoTab == 1) const HowToUseContent(),
                    if (_selectedInfoTab == 2)
                      ReportContent(
                        prefilledType: story != null
                            ? 'Inappropriate Content'
                            : null,
                        prefilledMessage: story != null
                            ? 'Reporting story ID: ${story.id}\nLink: ${AppLinks.baseUrl}/story/${story.id}\nLocation: ${story.locationTag ?? story.locationName}\nCoordinates: ${story.lat}, ${story.lng}'
                            : null,
                        onSubmitted: () {
                          ref
                              .read(activeWebOverlayProvider.notifier)
                              .update(WebOverlayType.none);
                        },
                      ),
                    if (_selectedInfoTab == 3) const TermsContent(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
