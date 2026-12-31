import 'package:flutter/material.dart';
import '../../../../core/localization.dart';
import '../../../../presentation/widgets/kids_game_ui.dart';

class NextQuestionButton extends StatelessWidget {
  final String languageCode;
  final bool isLastQuestion;
  final bool isSuccess;
  final VoidCallback onTap;

  const NextQuestionButton({
    super.key,
    required this.languageCode,
    required this.isLastQuestion,
    this.isSuccess = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(languageCode);
    final label = isLastQuestion ? strings.finishRound : strings.nextQuestion;

    return Glossy3DButton(
      gradientColors: isSuccess
          ? const [Color(0xFF34D399), Color(0xFF10B981)]
          : const [Color(0xFFFDE047), Color(0xFFF59E0B)],
      bevelColor: isSuccess ? const Color(0xFF059669) : const Color(0xFFD97706),
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CartoonOutlinedText(
            label,
            fontSize: 20,
            strokeColor: isSuccess ? const Color(0xFF065F46) : const Color(0xFF9A3412),
            strokeWidth: 4,
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 24),
        ],
      ),
    );
  }
}
