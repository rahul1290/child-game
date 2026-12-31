import 'package:flutter/material.dart';
import 'question_progress_bar.dart';

class QuestionHeader extends StatelessWidget {
  final String title;
  final int currentNumber;
  final int totalQuestions;
  final int starBalance;
  final VoidCallback onBack;
  final bool showTitleChip;
  final bool showInlineProgress;

  const QuestionHeader({
    super.key,
    required this.title,
    required this.currentNumber,
    required this.totalQuestions,
    required this.starBalance,
    required this.onBack,
    this.showTitleChip = true,
    this.showInlineProgress = true,
  });

  @override
  Widget build(BuildContext context) {
    final safeIndex = (currentNumber - 1).clamp(0, totalQuestions > 0 ? totalQuestions - 1 : 0);

    return Column(
      children: [
        Row(
          children: [
            // Circular white back button with subtle soft shadow
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: Color(0xFF1E293B),
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (showInlineProgress)
              Expanded(
                child: QuestionProgressBar(
                  currentIndex: safeIndex,
                  totalQuestions: totalQuestions,
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 12),
            // Star balance counter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 22),
                  const SizedBox(width: 4),
                  Text(
                    '$starBalance',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (showTitleChip && title.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF475569),
                ),
              ),
              if (totalQuestions > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$currentNumber/$totalQuestions',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
