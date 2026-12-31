import 'package:flutter/material.dart';

class ActivityHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final int starBalance;
  final VoidCallback onBack;

  const ActivityHeader({
    super.key,
    required this.title,
    this.currentStep = 1,
    this.totalSteps = 1,
    required this.starBalance,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalSteps > 0 ? totalSteps.clamp(1, 8) : 1;
    final filled = currentStep.clamp(1, safeTotal);

    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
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
                width: 46,
                height: 46,
                child: Icon(Icons.chevron_left_rounded, color: Color(0xFF0F172A), size: 30),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              if (safeTotal > 1) ...[
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(safeTotal, (i) {
                    final active = i < filled;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      width: active ? 22 : 12,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF15803D) : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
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
    );
  }
}
