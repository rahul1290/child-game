import 'package:flutter/material.dart';
import '../domain/models/app_models.dart';
import '../features/games/presentation/widgets/answer_option_card.dart';
import 'question_renderer.dart';

class CharacterQuizRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;
  final Set<String> wrongChoiceIds;
  final String? correctChoiceId;

  const CharacterQuizRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
    this.wrongChoiceIds = const {},
    this.correctChoiceId,
  });

  @override
  State<CharacterQuizRenderer> createState() => _CharacterQuizRendererState();
}

class _CharacterQuizRendererState extends State<CharacterQuizRenderer> {
  String? _selectedChoiceId;

  @override
  Widget build(BuildContext context) {
    final cfg = widget.question.interactionConfig ?? {};
    final choices = ((cfg['choices'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final expectedChoiceId = (cfg['answer'] as Map?)?['correct_choice_id'] as String?;

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 280 && choices.length >= 2;
        final itemWidth = useTwoColumns ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: choices.map((ch) {
            final id = ch['id'] as String;
            final label = widget.languageCode == 'hi'
                ? ((ch['label_hi'] as String?) ?? (ch['label_en'] as String?) ?? id)
                : ((ch['label_en'] as String?) ?? id);

            AnswerCardVisualState state = AnswerCardVisualState.normal;
            if (widget.correctChoiceId == id) {
              state = AnswerCardVisualState.correct;
            } else if (widget.wrongChoiceIds.contains(id)) {
              state = AnswerCardVisualState.incorrect;
            } else if (_selectedChoiceId == id) {
              state = AnswerCardVisualState.selected;
            }

            return SizedBox(
              width: itemWidth,
              child: AnswerOptionCard(
                label: label,
                assetKey: ch['asset_key'] as String?,
                visualState: state,
                onTap: () {
                  if (widget.correctChoiceId != null) return;
                  setState(() => _selectedChoiceId = id);
                  final isCorrect = id == expectedChoiceId;
                  widget.onAnswered(QuestionEvaluationResult(
                    isCorrect: isCorrect,
                    submittedAnswer: {'selected_choice_id': id},
                    pointsAwarded: isCorrect ? widget.question.points : 0,
                  ));
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
