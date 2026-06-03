import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class StoryCard extends StatefulWidget {
  final Story story;
  final VoidCallback? onTap;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool hasScrollbar;
  final String? customLocationTrailing;
  final Color? borderColor;
  final Color? backgroundColor;

  const StoryCard({
    super.key,
    required this.story,
    this.onTap,
    this.maxLines = 4,
    this.overflow = TextOverflow.fade,
    this.hasScrollbar = false,
    this.customLocationTrailing,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    const Color brandDeepPurple = AppColors.brandDeepPurple;
    const Color lightBorder = AppColors.lightBorder;

    // Format date as MMM dd, yyyy (e.g. Dec 19, 2026)
    final String formattedDate = DateFormat(
      'MMM dd, yyyy',
    ).format(widget.story.createdAt);

    // Dynamic address/location formatting matching the mockup's cozy styling
    String displayAddress =
        widget.story.locationTag ?? widget.story.locationName;
    if (displayAddress.toLowerCase() == "tugu jogja") {
      displayAddress = "Jl. Jend. Sudirman, Gowongan, Kec. Jetis, Yogyakarta";
    } else if (displayAddress.toLowerCase() == "alun-alun kidul") {
      displayAddress = "Jl. Alun-Alun Kidul, Patehan, Kraton, Yogyakarta";
    } else if (displayAddress.toLowerCase() == "prawirotaman") {
      displayAddress =
          "Jl. Prawirotaman No.211, Brontokusuman, Mergangsan, Yogyakarta";
    } else if (displayAddress.toLowerCase() == "ugm") {
      displayAddress =
          "Jl. Pancasila No.1, Bulaksumur, Caturtunggal, Sleman, Yogyakarta";
    }

    final innerContent = Stack(
      children: [
        // Card Content Layout (Column on top of illustration)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP ROW: Yellow Smiley Badge & "To Jokowi"
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    widget.story.feeling.emojiAssetPath,
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.editorialHeader14Regular.copyWith(
                        color: brandDeepPurple.withAlpha(200),
                      ),
                      children: [
                        const TextSpan(text: 'To '),
                        TextSpan(
                          text: widget.story.recipient,
                          style: AppTextStyles.editorialHeader14Bold,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              // 2. MIDDLE ROW: Story message (padded on the right to prevent overlapping foreground text)
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 16.0,
                        right: 16.0,
                        top: 12.0,
                        bottom: 12.0,
                      ),
                      child: Text(
                        '“${widget.story.message}”',
                        style: AppTextStyles.editorialHeader18Bold,
                        maxLines: widget.maxLines,
                        overflow: widget.overflow,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 100,
                    child: Image.asset(
                      widget.story.feeling.mascotAssetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              // 3. BOTTOM ROW: Map Pin + Location tag & Formatted Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: AppColors.brandPurple, // premium purple pin
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: Text(
                              displayAddress,
                              style: AppTextStyles.editorialHeader11Regular,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.customLocationTrailing ?? 'Sent on $formattedDate',
                    style: AppTextStyles.inter11Medium.copyWith(
                      fontSize: 10,
                      color: brandDeepPurple.withAlpha(200),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16.0),
        transform: Matrix4.diagonal3Values(
          _isHovering ? 1.015 : 1.0,
          _isHovering ? 1.015 : 1.0,
          1.0,
        ),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                widget.borderColor ??
                (_isHovering ? AppColors.brandPurple : lightBorder),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: brandDeepPurple.withAlpha(_isHovering ? 10 : 3),
              blurRadius: _isHovering ? 12 : 5,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: CustomClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: widget.onTap != null
              ? InkWell(
                  onTap: widget.onTap,
                  splashColor: AppColors.brandLavender.withAlpha(80),
                  highlightColor: AppColors.transparent,
                  child: innerContent,
                )
              : innerContent,
        ),
      ),
    );
  }
}

// Ensure compatibility: since RRect clipping can be custom, we wrap standard ClipRRect
class CustomClipRRect extends StatelessWidget {
  final BorderRadius borderRadius;
  final Widget child;

  const CustomClipRRect({
    super.key,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
}
