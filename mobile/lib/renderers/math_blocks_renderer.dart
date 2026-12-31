import 'package:flutter/material.dart';
import '../core/json_parsers.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class MathBlocksRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const MathBlocksRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<MathBlocksRenderer> createState() => _MathBlocksRendererState();
}

class _MathBlocksRendererState extends State<MathBlocksRenderer> {
  int _selectedBlocks = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final cfg = widget.question.interactionConfig ?? {};
    final expr = Map<String, dynamic>.from((cfg['expression'] as Map?) ?? {});
    final left = parseJsonInt(expr['left']);
    final right = parseJsonInt(expr['right']);
    final op = (expr['operator'] as String?) ?? '+';
    final correctValue = parseJsonNullableInt((cfg['answer'] as Map?)?['correct_value']) ?? (left + right);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFC7D2FE), width: 2),
          ),
          child: Column(
            children: [
              Text(
                '$left  $op  $right  =  $_selectedBlocks',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4338CA)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(
                  _selectedBlocks,
                  (i) => Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    onPressed: _selectedBlocks > 0 ? () => setState(() => _selectedBlocks--) : null,
                    icon: const Icon(Icons.remove, size: 28),
                  ),
                  const SizedBox(width: 20),
                  IconButton.filled(
                    onPressed: () => setState(() => _selectedBlocks++),
                    icon: const Icon(Icons.add, size: 28),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: () {
            final isCorrect = _selectedBlocks == correctValue;
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'value': _selectedBlocks},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
