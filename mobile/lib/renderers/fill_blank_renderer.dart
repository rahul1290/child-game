import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class FillBlankRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const FillBlankRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<FillBlankRenderer> createState() => _FillBlankRendererState();
}

class _FillBlankRendererState extends State<FillBlankRenderer> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    final given = _controller.text.trim();
    final blanks = widget.question.blanks;
    bool isCorrect = false;
    String blankKey = 'blank_1';

    if (blanks.isNotEmpty) {
      final b = blanks.first;
      blankKey = (b['blank_key'] as String?) ?? 'blank_1';
      final caseSensitive = b['case_sensitive'] == true;
      final accepted = (b['accepted_answers'] as List?) ?? [];
      for (final a in accepted) {
        final expected = ((a is Map ? a['accepted_answer'] : a) as String).trim();
        if (caseSensitive
            ? given == expected
            : given.toLowerCase() == expected.toLowerCase()) {
          isCorrect = true;
          break;
        }
      }
    }

    widget.onAnswered(QuestionEvaluationResult(
      isCorrect: isCorrect,
      submittedAnswer: {
        'blanks': {blankKey: given},
      },
      pointsAwarded: isCorrect ? widget.question.points : 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: widget.languageCode == 'hi' ? 'अपना उत्तर लिखें...' : 'Type your answer...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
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
          onPressed: _check,
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
