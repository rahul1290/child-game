import 'package:flutter/material.dart';
import '../domain/models/app_models.dart';
import 'character_quiz_renderer.dart';
import 'drag_drop_renderer.dart';
import 'exploration_renderer.dart';
import 'fill_blank_renderer.dart';
import 'matching_renderer.dart';
import 'math_blocks_renderer.dart';
import 'mcq_renderer.dart';
import 'object_counting_renderer.dart';
import 'question_renderer.dart';
import 'sequence_renderer.dart';
import 'true_false_renderer.dart';

/// Factory mapping standard and interactive question types to dedicated Flutter renderers.
class QuestionRendererFactory {
  static Widget build({
    required QuestionModel question,
    required String languageCode,
    required OnQuestionAnswered onAnswered,
    Set<String> wrongOptionKeys = const {},
    String? correctOptionKey,
  }) {
    if (question.questionType == 'interactive' || question.isInteractive) {
      switch (question.interactionType) {
        case 'object_counting':
          return ObjectCountingRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'drag_drop':
          return DragDropRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'sequence_puzzle':
          return SequenceRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'interactive_matching':
          // Interactive matching reuses dedicated matching UI backed by interaction config
          final cfg = question.interactionConfig ?? {};
          final leftItems = ((cfg['left_items'] as List?) ?? []).cast<Map>();
          final rightItems = ((cfg['right_items'] as List?) ?? []).cast<Map>();
          final pairs = Map<String, dynamic>.from(((cfg['answer'] as Map?)?['pairs'] as Map?) ?? {});
          final convertedMatches = leftItems.map((l) {
            final lId = l['id'] as String;
            final rId = pairs[lId] as String?;
            final rItem = rightItems.firstWhere((r) => r['id'] == rId, orElse: () => {});
            return {
              'pair_key': lId,
              'translations': {
                'en': {'left_text': l['label_en'] ?? lId, 'right_text': rItem['label_en'] ?? ''},
                'hi': {'left_text': l['label_hi'] ?? l['label_en'] ?? lId, 'right_text': rItem['label_hi'] ?? rItem['label_en'] ?? ''},
              },
            };
          }).toList();
          final adapted = QuestionModel(
            id: question.id,
            uuid: question.uuid,
            classId: question.classId,
            subjectId: question.subjectId,
            questionType: 'matching',
            difficulty: question.difficulty,
            points: question.points,
            isInteractive: false,
            versionNumber: question.versionNumber,
            translations: question.translations,
            options: question.options,
            matches: convertedMatches,
            blanks: question.blanks,
          );
          return MatchingRenderer(
            key: ValueKey('q_${question.id}'),
            question: adapted,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'object_exploration':
          return ExplorationRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'math_blocks':
          return MathBlocksRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
          );
        case 'character_quiz':
          return CharacterQuizRenderer(
            key: ValueKey('q_${question.id}'),
            question: question,
            languageCode: languageCode,
            onAnswered: onAnswered,
            wrongChoiceIds: wrongOptionKeys,
            correctChoiceId: correctOptionKey,
          );
      }
    }

    switch (question.questionType) {
      case 'mcq':
        return McqRenderer(
          key: ValueKey('q_${question.id}'),
          question: question,
          languageCode: languageCode,
          onAnswered: onAnswered,
          wrongOptionKeys: wrongOptionKeys,
          correctOptionKey: correctOptionKey,
        );
      case 'true_false':
        return TrueFalseRenderer(
          key: ValueKey('q_${question.id}'),
          question: question,
          languageCode: languageCode,
          onAnswered: onAnswered,
          wrongValues: wrongOptionKeys,
          correctValue: correctOptionKey,
        );
      case 'fill_blank':
        return FillBlankRenderer(
          key: ValueKey('q_${question.id}'),
          question: question,
          languageCode: languageCode,
          onAnswered: onAnswered,
        );
      case 'matching':
        return MatchingRenderer(
          key: ValueKey('q_${question.id}'),
          question: question,
          languageCode: languageCode,
          onAnswered: onAnswered,
        );
      default:
        return McqRenderer(
          key: ValueKey('q_${question.id}'),
          question: question,
          languageCode: languageCode,
          onAnswered: onAnswered,
        );
    }
  }
}
