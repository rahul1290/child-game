import '../../core/json_parsers.dart';

class SchoolClassModel {
  final int id;
  final int gradeNumber;
  final String code;
  final String nameEn;
  final String nameHi;

  const SchoolClassModel({
    required this.id,
    required this.gradeNumber,
    required this.code,
    required this.nameEn,
    required this.nameHi,
  });

  String localizedName(String lang) => lang == 'hi' ? nameHi : nameEn;

  factory SchoolClassModel.fromJson(Map<String, dynamic> json) {
    return SchoolClassModel(
      id: parseJsonInt(json['id']),
      gradeNumber: parseJsonInt(json['grade_number'], 1),
      code: json['code']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      nameHi: json['name_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'grade_number': gradeNumber,
        'code': code,
        'name_en': nameEn,
        'name_hi': nameHi,
      };
}

class SubjectModel {
  final int id;
  final String code;
  final String nameEn;
  final String nameHi;
  final String colorHex;
  final String iconKey;

  const SubjectModel({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameHi,
    required this.colorHex,
    required this.iconKey,
  });

  String localizedName(String lang) => lang == 'hi' ? nameHi : nameEn;

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: parseJsonInt(json['id']),
      code: json['code']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      nameHi: json['name_hi']?.toString() ?? '',
      colorHex: (json['color_hex'] as String?) ?? '#4F46E5',
      iconKey: (json['icon_key'] as String?) ?? 'book',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'code': code,
        'name_en': nameEn,
        'name_hi': nameHi,
        'color_hex': colorHex,
        'icon_key': iconKey,
      };
}

class GameConfigModel {
  final int id;
  final String slug;
  final String nameEn;
  final String nameHi;
  final String descriptionEn;
  final String descriptionHi;
  final String gameEngineType;
  final Map<String, dynamic> configJson;

  const GameConfigModel({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameHi,
    required this.descriptionEn,
    required this.descriptionHi,
    required this.gameEngineType,
    required this.configJson,
  });

  String localizedName(String lang) => lang == 'hi' ? nameHi : nameEn;
  String localizedDescription(String lang) => lang == 'hi' ? descriptionHi : descriptionEn;

  factory GameConfigModel.fromJson(Map<String, dynamic> json) {
    return GameConfigModel(
      id: parseJsonInt(json['id']),
      slug: json['slug']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      nameHi: json['name_hi']?.toString() ?? '',
      descriptionEn: (json['description_en'] as String?) ?? '',
      descriptionHi: (json['description_hi'] as String?) ?? '',
      gameEngineType: json['game_engine_type']?.toString() ?? '',
      configJson: Map<String, dynamic>.from((json['config_json'] as Map?) ?? {}),
    );
  }
}

class QuestionModel {
  final int id;
  final String uuid;
  final int classId;
  final int subjectId;
  final int? topicId;
  final String questionType;
  final String difficulty;
  final int points;
  final bool isInteractive;
  final int versionNumber;
  final int? questionVersionId;
  final Map<String, dynamic>? canonicalAnswer;
  final Map<String, dynamic> translations;
  final List<Map<String, dynamic>> options;
  final List<Map<String, dynamic>> matches;
  final List<Map<String, dynamic>> blanks;
  final Map<String, dynamic>? interaction;
  final Map<String, dynamic>? characterSetting;

  const QuestionModel({
    required this.id,
    required this.uuid,
    required this.classId,
    required this.subjectId,
    this.topicId,
    required this.questionType,
    required this.difficulty,
    required this.points,
    required this.isInteractive,
    required this.versionNumber,
    this.questionVersionId,
    this.canonicalAnswer,
    required this.translations,
    required this.options,
    required this.matches,
    required this.blanks,
    this.interaction,
    this.characterSetting,
  });

  String textFor(String lang) {
    final t = translations[lang] as Map<String, dynamic>? ??
        translations['en'] as Map<String, dynamic>?;
    return (t?['question_text'] as String?) ?? '';
  }

  String? hintFor(String lang) {
    final t = translations[lang] as Map<String, dynamic>? ??
        translations['en'] as Map<String, dynamic>?;
    return t?['hint_text'] as String?;
  }

  String? explanationFor(String lang) {
    final t = translations[lang] as Map<String, dynamic>? ??
        translations['en'] as Map<String, dynamic>?;
    return t?['explanation_text'] as String?;
  }

  String? get interactionType => interaction?['interaction_type'] as String?;
  Map<String, dynamic>? get interactionConfig =>
      interaction?['config_json'] as Map<String, dynamic>?;

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: parseJsonInt(json['id']),
      uuid: (json['uuid'] as String?) ?? '',
      classId: parseJsonInt(json['class_id'], 1),
      subjectId: parseJsonInt(json['subject_id'], 1),
      topicId: parseJsonNullableInt(json['topic_id']),
      questionType: json['question_type']?.toString() ?? 'mcq',
      difficulty: (json['difficulty'] as String?) ?? 'easy',
      points: parseJsonInt(json['points'], 10),
      isInteractive: parseJsonBool(json['is_interactive'], false),
      versionNumber: parseJsonInt(json['version_number'], 1),
      questionVersionId: parseJsonNullableInt(json['question_version_id']),
      canonicalAnswer: json['canonical_answer'] is Map
          ? Map<String, dynamic>.from(json['canonical_answer'] as Map)
          : null,
      translations: Map<String, dynamic>.from((json['translations'] as Map?) ?? {}),
      options: ((json['options'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      matches: ((json['matches'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      blanks: ((json['blanks'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      interaction: json['interaction'] is Map
          ? Map<String, dynamic>.from(json['interaction'] as Map)
          : null,
      characterSetting: json['character_setting'] is Map
          ? Map<String, dynamic>.from(json['character_setting'] as Map)
          : null,
    );
  }
}

class StudentProfileModel {
  final int id;
  final String displayName;
  final int classId;
  final String preferredLanguage;
  final String avatarKey;
  final int starsTotal;
  final int xpTotal;

  const StudentProfileModel({
    required this.id,
    required this.displayName,
    required this.classId,
    required this.preferredLanguage,
    required this.avatarKey,
    required this.starsTotal,
    required this.xpTotal,
  });

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id: parseJsonInt(json['id'], 1),
      displayName: json['display_name']?.toString() ?? 'Explorer',
      classId: parseJsonInt(json['class_id'], 1),
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      avatarKey: (json['avatar_key'] as String?) ?? 'milo_explorer',
      starsTotal: parseJsonInt(json['stars_total'], 0),
      xpTotal: parseJsonInt(json['xp_total'], 0),
    );
  }
}

class QuestionEvaluationResult {
  final bool isCorrect;
  final Map<String, dynamic> submittedAnswer;
  final int pointsAwarded;

  const QuestionEvaluationResult({
    required this.isCorrect,
    required this.submittedAnswer,
    required this.pointsAwarded,
  });
}
