import 'package:flutter/material.dart';
import '../domain/models/app_models.dart';
import '../features/games/presentation/widgets/answer_option_card.dart';
import 'question_renderer.dart';

class McqRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;
  final Set<String> wrongOptionKeys;
  final String? correctOptionKey;

  const McqRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
    this.wrongOptionKeys = const {},
    this.correctOptionKey,
  });

  @override
  State<McqRenderer> createState() => _McqRendererState();
}

class _McqRendererState extends State<McqRenderer> {
  String? _selectedKey;

  @override
  Widget build(BuildContext context) {
    final options = widget.question.options;

    // Responsive 2-column grid when labels are short/visual, 1-column on narrow screens or long text
    final screenWidth = MediaQuery.of(context).size.width;
    final hasLongOption = options.any((opt) {
      final translations = opt['translations'] is Map
          ? Map<String, dynamic>.from(opt['translations'] as Map)
          : <String, dynamic>{};
      final label = (translations[widget.languageCode] as String?) ??
          (translations['en'] as String?) ??
          '';
      return label.length > 22;
    });
    final useTwoColumns = screenWidth >= 340 && options.length >= 2 && !hasLongOption;

    Widget buildCard(Map<String, dynamic> opt) {
      final key = opt['option_key'] as String;
      final translations = opt['translations'] is Map
          ? Map<String, dynamic>.from(opt['translations'] as Map)
          : <String, dynamic>{};
      final label = (translations[widget.languageCode] as String?) ??
          (translations['en'] as String?) ??
          key;

      AnswerCardVisualState state = AnswerCardVisualState.normal;
      if (widget.correctOptionKey == key) {
        state = AnswerCardVisualState.correct;
      } else if (widget.wrongOptionKeys.contains(key)) {
        state = AnswerCardVisualState.incorrect;
      } else if (_selectedKey == key) {
        state = AnswerCardVisualState.selected;
      }

      return AnswerOptionCard(
        badgeKey: key,
        label: label,
        visualState: state,
        onTap: () {
          if (widget.correctOptionKey != null) return;
          setState(() => _selectedKey = key);
          final isCorrect = opt['is_correct'] == true;
          widget.onAnswered(QuestionEvaluationResult(
            isCorrect: isCorrect,
            submittedAnswer: {'selected_option_key': key},
            pointsAwarded: isCorrect ? widget.question.points : 0,
          ));
        },
      );
    }

    if (!useTwoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: options
            .map((opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: buildCard(opt),
                ))
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options
              .map((opt) => SizedBox(width: itemWidth, child: buildCard(opt)))
              .toList(),
        );
      },
    );
  }
}
