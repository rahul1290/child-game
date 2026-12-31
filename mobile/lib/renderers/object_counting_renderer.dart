import 'package:flutter/material.dart';
import '../core/json_parsers.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class ObjectCountingRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const ObjectCountingRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<ObjectCountingRenderer> createState() => _ObjectCountingRendererState();
}

class _ObjectCountingRendererState extends State<ObjectCountingRenderer> {
  final List<String> _tappedIds = [];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final cfg = widget.question.interactionConfig ?? {};
    final objects = ((cfg['objects'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final correctValue = parseJsonNullableInt((cfg['answer'] as Map?)?['correct_value']) ?? objects.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFCD34D), width: 2),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: objects.map((obj) {
              final id = obj['id'] as String;
              final tappedIndex = _tappedIds.indexOf(id);
              final tapped = tappedIndex >= 0;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (tapped) {
                      _tappedIds.remove(id);
                    } else {
                      _tappedIds.add(id);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: tapped ? const Color(0xFFECFDF5) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: tapped ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      width: 2.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        emojiForAssetKey(obj['asset_key'] as String?),
                        style: const TextStyle(fontSize: 34),
                      ),
                      if (tapped)
                        Positioned(
                          top: 4,
                          right: 6,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: const Color(0xFF10B981),
                            child: Text(
                              '${tappedIndex + 1}',
                              style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            widget.languageCode == 'hi'
                ? 'गिनती: ${_tappedIds.length}'
                : 'Counted: ${_tappedIds.length}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF4F46E5)),
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: () {
            final isCorrect = _tappedIds.length == correctValue;
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'value': _tappedIds.length},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
