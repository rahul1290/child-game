import 'package:flutter/material.dart';

class QuestionProgressBar extends StatelessWidget {
  final int currentIndex;
  final int totalQuestions;

  const QuestionProgressBar({
    super.key,
    required this.currentIndex,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalQuestions > 0 ? totalQuestions.clamp(1, 10) : 5;
    final filledCount = (currentIndex + 1).clamp(1, safeTotal);

    return Row(
      children: List.generate(safeTotal, (index) {
        final isCompleted = index < filledCount;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: 10,
            margin: EdgeInsets.only(right: index == safeTotal - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF15803D) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: (isCompleted
                          ? const Color(0xFF15803D)
                          : const Color(0xFF94A3B8))
                      .withValues(alpha: 0.16),
                  blurRadius: 3,
                  offset: const Offset(0, 1.5),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
