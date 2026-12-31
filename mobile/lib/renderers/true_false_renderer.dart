import 'package:flutter/material.dart';
import '../domain/models/app_models.dart';
import '../features/games/presentation/widgets/answer_option_card.dart';
import 'question_renderer.dart';

class TrueFalseRenderer extends StatelessWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;
  final Set<String> wrongValues;
  final String? correctValue;

  const TrueFalseRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
    this.wrongValues = const {},
    this.correctValue,
  });

  void _select(bool value) {
    if (correctValue != null) return;
    final expected = question.canonicalAnswer?['correct_value'] == true;
    final isCorrect = expected == value;
    onAnswered(QuestionEvaluationResult(
      isCorrect: isCorrect,
      submittedAnswer: {'selected_value': value},
      pointsAwarded: isCorrect ? question.points : 0,
    ));
  }

  AnswerCardVisualState _stateFor(String valStr) {
    if (correctValue == valStr) return AnswerCardVisualState.correct;
    if (wrongValues.contains(valStr)) return AnswerCardVisualState.incorrect;
    return AnswerCardVisualState.normal;
  }

  @override
  Widget build(BuildContext context) {
    final trueLabel = languageCode == 'hi' ? 'सही (True)' : 'True';
    final falseLabel = languageCode == 'hi' ? 'गलत (False)' : 'False';

    return Row(
      children: [
        Expanded(
          child: AnswerOptionCard(
            badgeKey: '✓',
            label: trueLabel,
            visualState: _stateFor('true'),
            onTap: () => _select(true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AnswerOptionCard(
            badgeKey: '✕',
            label: falseLabel,
            visualState: _stateFor('false'),
            onTap: () => _select(false),
          ),
        ),
      ],
    );
  }
}
