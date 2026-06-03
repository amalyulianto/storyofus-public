import 'dart:ui';

import 'package:pointofu_flutter/core/theme/app_colors.dart';

enum StoryFeeling {
  happy('😊', 'happy', 'assets/images/emoji_happy.png', AppColors.happyBg, true),
  fun('😅', 'fun', 'assets/images/emoji_fun.png', AppColors.funBg, true),
  sad('😔', 'sad', 'assets/images/emoji_sad.png', AppColors.sadBg, true),
  angry('😡', 'angry', 'assets/images/emoji_angry.png', AppColors.angryBg, true),
  love('❤️', 'love', 'assets/images/emoji_love.png', Color(0xFFFFF0F5), true),
  cool('😎', 'cool', 'assets/images/emoji_cool.png', Color(0xFFE0FFFF), true),
  cry('😭', 'cry', 'assets/images/emoji_cry.png', Color(0xFFECEFF1), true),
  hum('🤔', 'hum', 'assets/images/emoji_hum.png', Color(0xFFF9FBE7), true),
  ok('👌', 'ok', 'assets/images/emoji_ok.png', Color(0xFFE8F5E9), true),
  sick('🤢', 'sick', 'assets/images/emoji_sick.png', Color(0xFFF1F8E9), true),
  wow('😲', 'wow', 'assets/images/emoji_wow.png', Color(0xFFFFF8E1), true),
  
  // Legacy / Fallback feelings (keeps old DB records working perfectly!)
  hopeful('😇', 'hopeful', 'assets/images/emoji_happy.png', AppColors.hopefulBg, false),
  bad('😣', 'bad', 'assets/images/emoji_sad.png', AppColors.badBg, false),
  notSure('❓', 'not sure', 'assets/images/emoji_hum.png', AppColors.notSureBg, false),
  unknown('❓', 'unknown', 'assets/images/emoji_hum.png', AppColors.unknownBg, false);

  final String emoji;
  final String label;
  final String emojiAssetPath;
  final Color backgroundColor;
  final bool isSelectable;

  const StoryFeeling(
    this.emoji,
    this.label,
    this.emojiAssetPath,
    this.backgroundColor,
    this.isSelectable,
  );

  String get mascotAssetPath {
    switch (this) {
      case StoryFeeling.fun:
        return 'assets/images/pou_fun.png';
      case StoryFeeling.hopeful:
        return 'assets/images/pou_hopeful.png';
      case StoryFeeling.sad:
        return 'assets/images/pou_sad.png';
      case StoryFeeling.bad:
        return 'assets/images/pou_bad.png';
      case StoryFeeling.angry:
        return 'assets/images/pou_angry.png';
      default:
        return 'assets/images/pou_header.png';
    }
  }

  static StoryFeeling fromEmoji(String? emoji) {
    if (emoji == null) return StoryFeeling.unknown;
    return StoryFeeling.values.firstWhere(
      (e) => e.emoji == emoji,
      orElse: () => StoryFeeling.unknown,
    );
  }

  static StoryFeeling fromString(String? value) {
    if (value == null) return StoryFeeling.unknown;
    final normalized = value.toLowerCase().trim();
    return StoryFeeling.values.firstWhere(
      (e) => e.label == normalized || e.emoji == normalized,
      orElse: () => StoryFeeling.unknown,
    );
  }
}

class Story {
  final String id;
  final String recipient;
  final String message;
  final StoryFeeling feeling;
  final String locationName;
  final String? locationTag;
  final double lat;
  final double lng;
  final DateTime createdAt;

  Story({
    required this.id,
    required this.recipient,
    required this.message,
    required this.feeling,
    required this.locationName,
    this.locationTag,
    required this.lat,
    required this.lng,
    required this.createdAt,
  });
  factory Story.fromMap(Map<String, dynamic> map) {
    return Story(
      id: map['id'].toString(),
      recipient: map['recipient_name'] ?? 'Anonymous',
      message: map['content'] ?? '',
      feeling: StoryFeeling.fromEmoji(map['emoji']),
      locationName: map['location_name'] ?? 'Unknown',
      locationTag: map['location_tag'], // nullable
      lat: (map['coordinate']['lat'] as num).toDouble(),
      lng: (map['coordinate']['lng'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
