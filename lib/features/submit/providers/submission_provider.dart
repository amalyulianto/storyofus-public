import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:profanity_filter/profanity_filter.dart';
import 'package:pointofu_flutter/core/data/story_repository.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';

enum SubmissionStatus { typing, confirming, success }

class SubmitFormData {
  final String recipient;
  final String message;
  final StoryFeeling feeling;
  final String locationName;
  final bool useCustomLocationTag;
  final String customLocationText;
  final double lat;
  final double lng;

  SubmitFormData({
    required this.recipient,
    required this.message,
    required this.feeling,
    required this.locationName,
    required this.useCustomLocationTag,
    required this.customLocationText,
    required this.lat,
    required this.lng,
  });
}

class SubmissionState {
  final SubmissionStatus status;
  final SubmitFormData? submittedData;
  final bool isLoading;
  final String? errorMessage;

  SubmissionState({
    required this.status,
    this.submittedData,
    this.isLoading = false,
    this.errorMessage,
  });

  SubmissionState copyWith({
    SubmissionStatus? status,
    SubmitFormData? submittedData,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SubmissionState(
      status: status ?? this.status,
      submittedData: submittedData ?? this.submittedData,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class SubmissionNotifier extends Notifier<SubmissionState> {
  late final StoryRepository _storyRepository;

  @override
  SubmissionState build() {
    _storyRepository = StoryRepository();
    return SubmissionState(status: SubmissionStatus.typing);
  }

  void setTyping() {
    state = state.copyWith(status: SubmissionStatus.typing);
  }

  void setConfirming(SubmitFormData data) {
    state = state.copyWith(
      status: SubmissionStatus.confirming,
      submittedData: data,
    );
  }

  void reset() {
    state = SubmissionState(status: SubmissionStatus.typing);
  }

  Future<bool> submitStory() async {
    final data = state.submittedData;
    if (data == null) return false;

    // 1. Profanity Filtering & Content Validation
    final filter = ProfanityFilter();
    final checkStrings = [
      data.recipient,
      data.message,
      data.customLocationText,
    ];

    for (final text in checkStrings) {
      if (text.isEmpty) continue;

      if (filter.hasProfanity(text)) {
        state = state.copyWith(
          errorMessage: "Please keep the story clean and respectful.",
        );
        return false;
      }

      final badChars = RegExp(
        r'[\u200B-\u200D\uFEFF\u202A-\u202E]|[\u0300-\u036F]{3,}',
      );
      if (badChars.hasMatch(text)) {
        state = state.copyWith(
          errorMessage: "Invalid special characters detected.",
        );
        return false;
      }
    }

    // 2. Spam Rate Limiting
    final box = Hive.box('stories_cache');
    final lastSubmission = box.get('last_submission_time') as int?;
    if (lastSubmission != null) {
      final lastDate = DateTime.fromMillisecondsSinceEpoch(lastSubmission);
      final difference = DateTime.now().difference(lastDate);
      if (difference.inMinutes < 3) {
        final remaining = 3 - difference.inMinutes;
        state = state.copyWith(
          errorMessage: "Please wait $remaining minute(s) before submitting again to prevent spam.",
        );
        return false;
      }
    }

    // Trigger haptics
    HapticFeedback.mediumImpact();
    state = state.copyWith(isLoading: true);

    try {
      await _storyRepository.saveStory(
        recipient: data.recipient,
        message: data.message,
        emoji: data.feeling.emoji,
        placeName: data.locationName.isNotEmpty
            ? data.locationName
            : data.customLocationText,
        locationTag: data.useCustomLocationTag &&
                data.customLocationText.trim().isNotEmpty
            ? data.customLocationText.trim()
            : null,
        lat: data.lat,
        lng: data.lng,
      );

      box.put('last_submission_time', DateTime.now().millisecondsSinceEpoch);
      state = state.copyWith(
        status: SubmissionStatus.success,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: "Error: ${e.toString()}",
      );
      return false;
    }
  }
}

final submissionProvider = NotifierProvider<SubmissionNotifier, SubmissionState>(() {
  return SubmissionNotifier();
});
