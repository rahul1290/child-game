import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class SequenceRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const SequenceRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<SequenceRenderer> createState() => _SequenceRendererState();
}

class _SequenceRendererState extends State<SequenceRenderer> {
  final List<String> _pickedOrder = [];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final cfg = widget.question.interactionConfig ?? {};
    final items = ((cfg['items'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final expectedOrder = List<String>.from(
      ((cfg['answer'] as Map?)?['correct_order'] as List?) ?? [],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: items.map((item) {
            final id = item['id'] as String;
            final label = widget.languageCode == 'hi'
                ? ((item['label_hi'] as String?) ?? (item['label_en'] as String?) ?? id)
                : ((item['label_en'] as String?) ?? id);
            final index = _pickedOrder.indexOf(id);
            final picked = index >= 0;

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (picked) {
                    _pickedOrder.remove(id);
                  } else {
                    _pickedOrder.add(id);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: picked ? const Color(0xFFEEF2FF) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: picked ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1),
                    width: 2.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (picked)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: const Color(0xFF4F46E5),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: () {
            bool isCorrect = expectedOrder.isNotEmpty && _pickedOrder.length == expectedOrder.length;
            if (isCorrect) {
              for (int i = 0; i < expectedOrder.length; i++) {
                if (_pickedOrder[i] != expectedOrder[i]) {
                  isCorrect = false;
                  break;
                }
              }
            }
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'order': List<String>.from(_pickedOrder)},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
