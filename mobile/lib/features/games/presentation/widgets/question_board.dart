import 'package:flutter/material.dart';
import 'toddler_vector_art.dart';

class QuestionBoard extends StatelessWidget {
  final String questionText;
  final String difficulty;
  final VoidCallback? onReplayAudio;
  final VoidCallback? onShowHint;
  final bool hasHint;

  const QuestionBoard({
    super.key,
    required this.questionText,
    required this.difficulty,
    this.onReplayAudio,
    this.onShowHint,
    this.hasHint = false,
  });

  List<TextSpan> _buildHighlightedSpans(String text) {
    final words = text.split(' ');
    const highlightTargets = <String>{
      'red',
      'blue',
      'green',
      'yellow',
      'trunk',
      'count',
      'match',
      'order',
      'biggest',
      'smallest',
      'largest',
      'लाल',
      'नीला',
      'हरा',
      'पीला',
      'गिनें',
      'मिलाएँ',
      'क्रम',
      'सूँड़',
    };

    final spans = <TextSpan>[];
    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      final cleaned = w.toLowerCase().replaceAll(RegExp(r'[^\w\u0900-\u097F]'), '');
      final isHighlighted =
          highlightTargets.contains(cleaned) || RegExp(r'^\d+$').hasMatch(cleaned);
      spans.add(
        TextSpan(
          text: i == words.length - 1 ? w : '$w ',
          style: TextStyle(
            color: isHighlighted ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }
    return spans;
  }

  /// Extracts a showcase illustration card if the prompt references a central anchor object
  /// (e.g. "What rhymes with cat?" -> Cat showcase card).
  ({String artKey, String label})? _extractShowcase(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('rhyme') || lower.contains('sounds like') || lower.contains('तुक')) {
      for (final entry in const {
        'cat': 'Cat',
        'bat': 'Bat',
        'sun': 'Sun',
        'dog': 'Dog',
        'star': 'Star',
      }.entries) {
        if (lower.contains(entry.key)) {
          return (artKey: entry.key, label: entry.value);
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final showcase = _extractShowcase(questionText);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 27,
                height: 1.24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
              children: _buildHighlightedSpans(questionText),
            ),
          ),
        ),
        if (showcase != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF94A3B8).withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                ToddlerVectorArt(
                  assetKey: showcase.artKey,
                  label: showcase.label,
                  size: 104,
                ),
                const SizedBox(height: 10),
                Text(
                  showcase.label,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (onReplayAudio != null || (hasHint && onShowHint != null)) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onReplayAudio != null)
                _CircleToolButton(
                  icon: Icons.volume_up_rounded,
                  tooltip: 'Listen',
                  onTap: onReplayAudio!,
                ),
              if (onReplayAudio != null && hasHint && onShowHint != null)
                const SizedBox(width: 14),
              if (hasHint && onShowHint != null)
                _CircleToolButton(
                  icon: Icons.lightbulb_outline_rounded,
                  tooltip: 'Hint',
                  onTap: onShowHint!,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CircleToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleToolButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.10),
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
          onTap: onTap,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(icon, color: const Color(0xFF0F172A), size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
