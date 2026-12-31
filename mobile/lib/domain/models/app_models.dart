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
      id: (json['id'] as num).toInt(),
      gradeNumber: (json['grade_number'] as num).toInt(),
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameHi: json['name_hi'] as String,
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
      id: (json['id'] as num).toInt(),
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameHi: json['name_hi'] as String,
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
      id: (json['id'] as num).toInt(),
      slug: json['slug'] as String,
      nameEn: json['name_en'] as String,
      nameHi: json['name_hi'] as String,
      descriptionEn: (json['description_en'] as String?) ?? '',
      descriptionHi: (json['description_hi'] as String?) ?? '',
      gameEngineType: json['game_engine_type'] as String,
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
      id: (json['id'] as num).toInt(),
      uuid: (json['uuid'] as String?) ?? '',
      classId: (json['class_id'] as num).toInt(),
      subjectId: (json['subject_id'] as num).toInt(),
      topicId: (json['topic_id'] as num?)?.toInt(),
      questionType: json['question_type'] as String,
      difficulty: (json['difficulty'] as String?) ?? 'easy',
      points: (json['points'] as num?)?.toInt() ?? 10,
      isInteractive: (json['is_interactive'] as bool?) ?? false,
      versionNumber: (json['version_number'] as num?)?.toInt() ?? 1,
      questionVersionId: (json['question_version_id'] as num?)?.toInt(),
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
      id: (json['id'] as num).toInt(),
      displayName: json['display_name'] as String,
      classId: (json['class_id'] as num).toInt(),
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      avatarKey: (json['avatar_key'] as String?) ?? 'milo_explorer',
      starsTotal: (json['stars_total'] as num?)?.toInt() ?? 0,
      xpTotal: (json['xp_total'] as num?)?.toInt() ?? 0,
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
