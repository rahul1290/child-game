import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class MatchingRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const MatchingRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<MatchingRenderer> createState() => _MatchingRendererState();
}

class _MatchingRendererState extends State<MatchingRenderer> {
  String? _selectedLeft;
  final Map<String, String> _selectedPairs = {};

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final matches = widget.question.matches;
    final reversedMatches = matches.reversed.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: matches.map((m) {
                  final key = m['pair_key'] as String;
                  final trans = Map<String, dynamic>.from((m['translations'] as Map?) ?? {});
                  final loc = Map<String, dynamic>.from(
                      (trans[widget.languageCode] as Map?) ?? (trans['en'] as Map?) ?? {});
                  final text = (loc['left_text'] as String?) ?? key;
                  final isPicked = _selectedLeft == key;
                  final paired = _selectedPairs.containsKey(key);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => setState(() => _selectedLeft = key),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isPicked
                              ? const Color(0xFFEEF2FF)
                              : paired
                                  ? const Color(0xFFECFDF5)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isPicked ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1),
                            width: 2,
                          ),
                        ),
                        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: reversedMatches.map((m) {
                  final key = m['pair_key'] as String;
                  final trans = Map<String, dynamic>.from((m['translations'] as Map?) ?? {});
                  final loc = Map<String, dynamic>.from(
                      (trans[widget.languageCode] as Map?) ?? (trans['en'] as Map?) ?? {});
                  final text = (loc['right_text'] as String?) ?? key;
                  final used = _selectedPairs.values.contains(key);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        if (_selectedLeft != null) {
                          setState(() {
                            _selectedPairs[_selectedLeft!] = key;
                            _selectedLeft = null;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: used ? const Color(0xFFECFDF5) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
                        ),
                        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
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
            final isCorrect = matches.isNotEmpty &&
                _selectedPairs.length == matches.length &&
                matches.every((m) => _selectedPairs[m['pair_key']] == m['pair_key']);
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'pairs': Map<String, dynamic>.from(_selectedPairs)},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
