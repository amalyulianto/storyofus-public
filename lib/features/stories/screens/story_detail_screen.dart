import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/constants/width.dart';
import 'package:pointofu_flutter/core/constants/links.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/map/map_view.dart';
import 'package:pointofu_flutter/core/data/story_repository.dart';
import '../../../core/domain/models/story.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:share_plus/share_plus.dart';

class StoryDetailScreen extends StatefulWidget {
  final Story? story;
  final String? storyId;
  const StoryDetailScreen({super.key, this.story, this.storyId});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  // --- FIELDS ---
  Story? _story;
  bool _isLoading = false;
  String? _errorMessage;
  final ScrollController _scrollController = ScrollController();

  // --- LIFECYCLE ---
  @override
  void initState() {
    super.initState();
    _initializeStory();
  }

  Future<void> _initializeStory() async {
    if (widget.story != null) {
      setState(() {
        _story = widget.story;
      });
    } else if (widget.storyId != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        final fetchedStory = await StoryRepository().getStoryById(
          widget.storyId!,
        );
        setState(() {
          _story = fetchedStory;
          if (_story == null) {
            _errorMessage = "Story not found.";
          } else {
            if (kIsWeb) {
              MetaSEO meta = MetaSEO();
              meta.ogTitle(
                ogTitle:
                    "Story at ${_story!.locationTag ?? _story!.locationName}",
              );
              meta.ogDescription(ogDescription: _story!.message);
            }
          }
        });
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage =
                "Could not load story. Please make sure you are online.";
          });
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      setState(() {
        _errorMessage = "Invalid story link.";
      });
    }
  }

  void _copyStoryLink() {
    if (_story == null) return;
    final storyUrl = "${AppLinks.baseUrl}/story/${_story!.id}";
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
              style: AppTextStyles.inter12SemiBold.copyWith(
                color: AppColors.white,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.brandPurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareStoryNatively() {
    if (_story == null) return;
    final storyUrl = "${AppLinks.baseUrl}/story/${_story!.id}";
    Share.share("Check out this story on PointOfU: $storyUrl");
  }

  void _reportStory() {
    if (_story == null) return;
    final storyUrl = "${AppLinks.baseUrl}/story/${_story!.id}";
    context.push(
      '/report',
      extra: {
        'prefilledType': 'Inappropriate Content',
        'prefilledMessage':
            'Reporting story ID: ${_story!.id}\nLink: $storyUrl\nLocation: ${_story!.locationTag ?? _story!.locationName}\nCoordinates: ${_story!.lat}, ${_story!.lng}',
      },
    );
  }

  void _showPopupMenu(BuildContext buttonContext) async {
    final RenderBox button = buttonContext.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Navigator.of(buttonContext).overlay!.context.findRenderObject()
            as RenderBox;

    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(0, button.size.height + 8),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero) + const Offset(0, 8),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final result = await showMenu<String>(
      context: buttonContext,
      position: position,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppColors.brandDeepPurple.withAlpha(20),
          width: 0.5,
        ),
      ),
      color: AppColors.white,
      elevation: 6,
      items: [
        PopupMenuItem<String>(
          value: 'copy_link',
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.copy_all_outlined,
                color: AppColors.brandDeepPurple,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                "Copy Link",
                style: AppTextStyles.inter13Medium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandDeepPurple,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'share_story',
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.share_outlined,
                color: AppColors.brandDeepPurple,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                "Share Story",
                style: AppTextStyles.inter13Medium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandDeepPurple,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'report',
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                CupertinoIcons.flag,
                color: AppColors.brandDeepPurple,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                "Report Story",
                style: AppTextStyles.inter13Medium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandDeepPurple,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (result == 'copy_link') {
      _copyStoryLink();
    } else if (result == 'share_story') {
      _shareStoryNatively();
    } else if (result == 'report') {
      _reportStory();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color brandDeepPurple = AppColors.brandDeepPurple;
    const Color brandPurple = AppColors.brandPurple;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: const LoadingStateWidget(message: 'Loading story...'),
      );
    }

    if (_errorMessage != null || _story == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              CustomAppBar(
                title: "STORY",
                leftButton: CustomAppBarButton(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: EmptyStateWidget(
                  icon: Icons.error_outline_rounded,
                  title: "Oops!",
                  subtitle:
                      _errorMessage ??
                      "Something went wrong while trying to load this story.",
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerSignal: (pointerSignal) {
        if (pointerSignal is PointerScrollEvent) {
          if (_scrollController.hasClients) {
            final newOffset =
                _scrollController.offset + pointerSignal.scrollDelta.dy;
            _scrollController.jumpTo(
              newOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
            );
          }
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // 1. FULL SCREEN MAP BACKGROUND (STRETCHED TO EDGE)
            Positioned.fill(
              child: MapView(
                // Offset latitude negatively to push the marker up the screen
                // so it sits above the 'A fragment of story...' text
                initialCenter: LatLng(_story!.lat - 0.010, _story!.lng),
                initialZoom: 14.5,
                disableInteraction: false,
                markers: [
                  Marker(
                    point: LatLng(_story!.lat, _story!.lng),
                    width: 60,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _story!.feeling.backgroundColor.withAlpha(230),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: brandDeepPurple.withAlpha(80),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withAlpha(15),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Image.asset(
                          _story!.feeling.emojiAssetPath,
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. MONOCHROMATIC GRADIENT OVERLAY (MATCHES FEELING)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      brandPurple.withAlpha(40),
                      brandPurple.withAlpha(10),
                      brandPurple.withAlpha(40),
                      brandPurple.withAlpha(60),
                    ],
                    stops: const [0.0, 0.4, 0.85, 1.0],
                  ),
                ),
              ),
            ),

            // 4. CONSTRAINED SCROLLABLE CONTENT (CENTERED)
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 32,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 260),

                        // Poetic Introduction (Glassmorphic Blur)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: brandPurple.withAlpha(5),
                                borderRadius: BorderRadius.circular(24),
                                // border: Border.all(
                                //   color: brandDeepPurple.withAlpha(40),
                                //   width: 0.5,
                                // ),
                              ),
                              child: Text(
                                "A fragment of a story,\nfound here.",
                                textAlign: TextAlign.center,
                                style: AppTextStyles.editorialHeader16Italic
                                    .copyWith(
                                      color: brandDeepPurple,
                                      height: 1.5,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // THE HERO CARD
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: brandDeepPurple.withAlpha(15),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child: StoryCard(
                            story: _story!,
                            onTap: null,
                            maxLines: null,
                            overflow: null,
                            hasScrollbar: false,
                            // borderColor: brandDeepPurple.withAlpha(30),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // METADATA (LOCATION & DATE)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: brandPurple.withAlpha(5),
                                borderRadius: BorderRadius.circular(24),
                                // border: Border.all(
                                //   color: brandDeepPurple.withAlpha(40),
                                //   width: 0.5,
                                // ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    (_story!.locationTag != null &&
                                            _story!.locationTag!.isNotEmpty)
                                        ? _story!.locationTag!.toUpperCase()
                                        : _story!.locationName.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles
                                        .editorialHeader13Tracking
                                        .copyWith(
                                          color: brandDeepPurple.withAlpha(200),
                                          letterSpacing: 2.5,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "${_story!.lat}, ${_story!.lng}",
                                    style: AppTextStyles
                                        .editorialHeader14Regular
                                        .copyWith(
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.bold,
                                          color: brandDeepPurple.withAlpha(150),
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Captured on ${DateFormat('MMMM dd, yyyy').format(_story!.createdAt)}",
                                    style: AppTextStyles
                                        .editorialHeader14Regular
                                        .copyWith(
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.bold,
                                          color: brandDeepPurple.withAlpha(150),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // FOOTPRINT BOX
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 5. CONSTRAINED HEADER (APP BAR CONTENT) - Moved to top for hit testing
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                    child: CustomAppBar(
                      title: "STORY",
                      leftButton: CustomAppBarButton(
                        customIcon: CupertinoIcons.back,
                        onPressed: () => context.go('/stories'),
                      ),
                      rightButton: Builder(
                        builder: (buttonContext) {
                          return CustomAppBarButton(
                            customIcon: CupertinoIcons.ellipsis,
                            onPressed: () => _showPopupMenu(buttonContext),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
