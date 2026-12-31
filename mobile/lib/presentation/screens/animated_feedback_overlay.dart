import 'package:flutter/material.dart';
import '../../core/localization.dart';

class AnimatedFeedbackOverlay extends StatelessWidget {
  final bool isCorrect;
  final String languageCode;
  final String? explanation;
  final VoidCallback onContinue;
  final bool isLastQuestion;

  const AnimatedFeedbackOverlay({
    super.key,
    required this.isCorrect,
    required this.languageCode,
    this.explanation,
    required this.onContinue,
    required this.isLastQuestion,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(languageCode);
    final bg = isCorrect ? const Color(0xFFECFDF5) : const Color(0xFFFFF7ED);
    final border = isCorrect ? const Color(0xFF10B981) : const Color(0xFFF97316);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(isCorrect ? '🎉' : '💪', style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isCorrect ? strings.wellDone : strings.tryAgain,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: border),
                ),
              ),
            ],
          ),
          if (explanation != null && explanation!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(explanation!, style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: border,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: onContinue,
            child: Text(
              isLastQuestion ? strings.finishRound : strings.nextQuestion,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
