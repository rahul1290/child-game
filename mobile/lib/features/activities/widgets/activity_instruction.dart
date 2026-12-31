import 'package:flutter/material.dart';

class ActivityInstruction extends StatelessWidget {
  final String instruction;
  final VoidCallback onReplayAudio;
  final VoidCallback? onHintTap;

  const ActivityInstruction({
    super.key,
    required this.instruction,
    required this.onReplayAudio,
    this.onHintTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: const Color(0xFFE0F2FE),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onReplayAudio,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.volume_up_rounded, color: Color(0xFF0284C7), size: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: const TextStyle(
                fontSize: 17,
                height: 1.28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          if (onHintTap != null) ...[
            const SizedBox(width: 8),
            Material(
              color: const Color(0xFFFEF3C7),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onHintTap,
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFD97706), size: 22),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
