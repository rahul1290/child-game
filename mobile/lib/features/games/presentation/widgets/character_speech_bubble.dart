import 'package:flutter/material.dart';

class CharacterSpeechBubble extends StatelessWidget {
  final String characterName;
  final String message;
  final Color accentColor;
  final VoidCallback? onReplayAudio;

  const CharacterSpeechBubble({
    super.key,
    required this.characterName,
    required this.message,
    required this.accentColor,
    this.onReplayAudio,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentColor.withValues(alpha: 0.45), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0EA5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    characterName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          if (onReplayAudio != null) ...[
            const SizedBox(width: 6),
            IconButton(
              onPressed: onReplayAudio,
              tooltip: 'Listen',
              icon: Icon(Icons.volume_up_rounded, color: accentColor, size: 24),
            ),
          ],
        ],
      ),
    );
  }
}
