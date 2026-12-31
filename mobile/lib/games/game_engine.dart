import '../core/json_parsers.dart';
import '../domain/models/app_models.dart';

/// Modular game engine selector allowing additional games to be added cleanly
/// without altering the normalized question database.
class GameEngine {
  static List<QuestionModel> filterQuestionsForGame({
    required GameConfigModel game,
    required List<QuestionModel> availableQuestions,
    int? subjectId,
  }) {
    final supportedTypes = List<String>.from(
      (game.configJson['supported_question_types'] as List?) ??
          ['mcq', 'true_false', 'fill_blank', 'matching', 'interactive'],
    );
    final maxCount = parseJsonNullableInt(game.configJson['questions_per_round']) ?? 5;

    final filtered = availableQuestions.where((q) {
      if (subjectId != null && q.subjectId != subjectId) return false;
      return supportedTypes.contains(q.questionType);
    }).toList();

    final pool = filtered.isNotEmpty ? filtered : availableQuestions;
    return pool.take(maxCount).toList();
  }

  static int calculateStars({
    required int totalQuestions,
    required int correctCount,
  }) {
    if (correctCount <= 0) return 0;
    final base = (correctCount / 2).ceil();
    if (totalQuestions > 0 && correctCount == totalQuestions) {
      return base + 1;
    }
    return base;
  }
}
