import 'dart:convert';
import 'package:flutter/material.dart';

class LearningWorldModel {
  final int id;
  final String slug;
  final String nameEn;
  final String nameHi;
  final String descriptionEn;
  final String descriptionHi;
  final String iconKey;
  final String colorHex;
  final int sortOrder;
  final int publishedCount;

  const LearningWorldModel({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameHi,
    required this.descriptionEn,
    required this.descriptionHi,
    required this.iconKey,
    required this.colorHex,
    required this.sortOrder,
    this.publishedCount = 0,
  });

  factory LearningWorldModel.fromJson(Map<String, dynamic> json) {
    return LearningWorldModel(
      id: (json['id'] as num).toInt(),
      slug: (json['slug'] as String?) ?? 'color-world',
      nameEn: (json['name_en'] as String?) ?? 'Learning World',
      nameHi: (json['name_hi'] as String?) ?? 'सीखने की दुनिया',
      descriptionEn: (json['description_en'] as String?) ?? '',
      descriptionHi: (json['description_hi'] as String?) ?? '',
      iconKey: (json['icon_key'] as String?) ?? 'sparkles',
      colorHex: (json['color_hex'] as String?) ?? '#38BDF8',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      publishedCount: (json['published_activities_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name_en': nameEn,
        'name_hi': nameHi,
        'description_en': descriptionEn,
        'description_hi': descriptionHi,
        'icon_key': iconKey,
        'color_hex': colorHex,
        'sort_order': sortOrder,
        'published_activities_count': publishedCount,
      };

  String localizedName(String lang) => lang == 'hi' ? nameHi : nameEn;
  String localizedDescription(String lang) => lang == 'hi' ? descriptionHi : descriptionEn;

  Color get accentColor {
    final hex = colorHex.replaceFirst('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return const Color(0xFF38BDF8);
  }

  String get emoji {
    switch (slug) {
      case 'color-world':
        return '🎨';
      case 'number-world':
        return '🔢';
      case 'shape-world':
        return '⭐';
      case 'animal-world':
        return '🦁';
      case 'my-world':
        return '🍎';
      case 'puzzle-world':
        return '🧩';
      default:
        return '✨';
    }
  }
}

class ToddlerActivityModel {
  final int id;
  final String uuid;
  final int learningWorldId;
  final String learningWorldSlug;
  final int activityTypeId;
  final String activityType;
  final String ageGroup;
  final String difficulty;
  final int starsReward;
  final String? stickerKey;
  final int versionNumber;
  final Map<String, dynamic> translations;
  final Map<String, dynamic> configJson;
  final Map<String, dynamic> miloSettings;
  final Map<String, dynamic> answerJson;

  const ToddlerActivityModel({
    required this.id,
    required this.uuid,
    required this.learningWorldId,
    required this.learningWorldSlug,
    required this.activityTypeId,
    required this.activityType,
    required this.ageGroup,
    required this.difficulty,
    required this.starsReward,
    this.stickerKey,
    required this.versionNumber,
    required this.translations,
    required this.configJson,
    required this.miloSettings,
    required this.answerJson,
  });

  factory ToddlerActivityModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> parseMap(dynamic val) {
      if (val is Map<String, dynamic>) return val;
      if (val is Map) return Map<String, dynamic>.from(val);
      if (val is String && val.isNotEmpty) {
        try {
          return Map<String, dynamic>.from(jsonDecode(val) as Map);
        } catch (_) {}
      }
      return <String, dynamic>{};
    }

    return ToddlerActivityModel(
      id: (json['id'] as num).toInt(),
      uuid: (json['uuid'] as String?) ?? 'act-${json['id']}',
      learningWorldId: (json['learning_world_id'] as num?)?.toInt() ?? 1,
      learningWorldSlug: (json['learning_world_slug'] as String?) ?? 'color-world',
      activityTypeId: (json['activity_type_id'] as num?)?.toInt() ?? 1,
      activityType: (json['activity_type'] as String?) ?? 'object_counting',
      ageGroup: (json['age_group'] as String?) ?? '2-3',
      difficulty: (json['difficulty'] as String?) ?? 'easy',
      starsReward: (json['stars_reward'] as num?)?.toInt() ?? 2,
      stickerKey: json['sticker_key'] as String?,
      versionNumber: (json['version_number'] as num?)?.toInt() ?? 1,
      translations: parseMap(json['translations']),
      configJson: parseMap(json['config_json']),
      miloSettings: parseMap(json['milo_settings']),
      answerJson: parseMap(json['answer_json']),
    );
  }

  Map<String, dynamic> _tr(String lang) {
    final target = translations[lang];
    if (target is Map) return Map<String, dynamic>.from(target);
    final fallback = translations['en'];
    if (fallback is Map) return Map<String, dynamic>.from(fallback);
    return <String, dynamic>{};
  }

  String titleFor(String lang) => (_tr(lang)['title'] as String?) ?? 'Activity #$id';
  String instructionFor(String lang) =>
      (_tr(lang)['instruction_text'] as String?) ?? 'Let us play!';
  String? hintFor(String lang) => _tr(lang)['hint_text'] as String?;
  String feedbackFor(String lang) =>
      (_tr(lang)['positive_feedback'] as String?) ??
      (lang == 'hi' ? 'बहुत बढ़िया! आपने कर दिखाया!' : 'Wonderful! You did it!');
}

class ActivityEvaluationResult {
  final bool isComplete;
  final bool isGentleRetry;
  final String? feedbackEn;
  final String? feedbackHi;
  final Map<String, dynamic> savedState;

  const ActivityEvaluationResult({
    required this.isComplete,
    this.isGentleRetry = false,
    this.feedbackEn,
    this.feedbackHi,
    this.savedState = const {},
  });
}
