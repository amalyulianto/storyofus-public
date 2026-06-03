import 'package:flutter/cupertino.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/submit/widgets/info_box.dart';
import 'package:pointofu_flutter/features/submit/widgets/story_preview_card.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_button.dart';

class SubmitPreviewView extends StatelessWidget {
  final String recipient;
  final String message;
  final StoryFeeling feeling;
  final String locationName;
  final bool useCustomLocationTag;
  final String customLocationText;
  final double lat;
  final double lng;
  final bool isLoadingAddress;
  final VoidCallback onEdit;
  final VoidCallback onSend;

  const SubmitPreviewView({
    super.key,
    required this.recipient,
    required this.message,
    required this.feeling,
    required this.locationName,
    required this.useCustomLocationTag,
    required this.customLocationText,
    required this.lat,
    required this.lng,
    required this.isLoadingAddress,
    required this.onEdit,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              "Review on your story",
              textAlign: TextAlign.center,
              style: AppTextStyles.playfair16Italic.copyWith(
                color: AppColors.brandDeepPurple.withAlpha(200),
              ),
            ),
          ),
        ),
        const SubmitInfoBox(),
        const SizedBox(height: 12),
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              "STORY PREVIEW",
              style: AppTextStyles.editorialHeader13Tracking,
            ),
          ),
        ),
        StoryPreviewCard(
          recipient: recipient,
          message: message,
          feeling: feeling,
          locationName: locationName,
          useCustomLocationTag: useCustomLocationTag,
          customLocationText: customLocationText,
          lat: lat,
          lng: lng,
        ),
        const SizedBox(height: 48),
        Row(
          children: [
            Expanded(
              child: SubmitAppButton(
                label: "Edit",
                icon: CupertinoIcons.pencil,
                isSecondary: true,
                onPressed: isLoadingAddress ? null : onEdit,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: SubmitAppButton(
                label: "Send Story",
                icon: CupertinoIcons.paperplane,
                backgroundColor: AppColors.brandPurple,
                isLoading: isLoadingAddress,
                onPressed: onSend,
              ),
            ),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}
