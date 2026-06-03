import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/widgets/story_card.dart';

class StoryPreviewCard extends StatelessWidget {
  final String recipient;
  final String message;
  final StoryFeeling feeling;
  final String locationName;
  final bool useCustomLocationTag;
  final String customLocationText;
  final double lat;
  final double lng;

  const StoryPreviewCard({
    super.key,
    required this.recipient,
    required this.message,
    required this.feeling,
    required this.locationName,
    required this.useCustomLocationTag,
    required this.customLocationText,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    final tempStory = Story(
      id: "preview",
      recipient: recipient,
      message: message,
      feeling: feeling,
      locationName: locationName.isNotEmpty
          ? locationName
          : customLocationText,
      locationTag: useCustomLocationTag ? customLocationText : null,
      lat: lat,
      lng: lng,
      createdAt: DateTime.now(),
    );

    return StoryCard(
      story: tempStory,
      borderColor: AppColors.black.withAlpha(40),
      maxLines: null,
      overflow: TextOverflow.visible,
    );
  }
}
