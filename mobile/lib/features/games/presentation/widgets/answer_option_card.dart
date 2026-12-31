import 'package:flutter/material.dart';
import '../../../../core/voice_service.dart';
import 'toddler_vector_art.dart';

enum AnswerCardVisualState {
  normal,
  selected,
  correct,
  incorrect,
}

/// Clean pastel white illustrated 3D answer card matching the toddler design
/// with crisp vector illustrations and top-right green check badge when solved.
class AnswerOptionCard extends StatelessWidget {
  final String? badgeKey;
  final String label;
  final String? assetKey;
  final AnswerCardVisualState visualState;
  final VoidCallback onTap;

  const AnswerOptionCard({
    super.key,
    this.badgeKey,
    required this.label,
    this.assetKey,
    this.visualState = AnswerCardVisualState.normal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.transparent;
    double borderWidth = 0;
    Color bgColor = Colors.white;
    Color lipColor = const Color(0xFFD5E4F0);

    switch (visualState) {
      case AnswerCardVisualState.correct:
        borderColor = const Color(0xFF15803D);
        borderWidth = 3;
        bgColor = Colors.white;
        lipColor = const Color(0xFF15803D);
        break;
      case AnswerCardVisualState.incorrect:
        borderColor = const Color(0xFFF97316);
        borderWidth = 2.5;
        bgColor = const Color(0xFFFFF7ED);
        lipColor = const Color(0xFFFDBA74);
        break;
      case AnswerCardVisualState.selected:
        borderColor = const Color(0xFF6366F1);
        borderWidth = 2.5;
        bgColor = const Color(0xFFEEF2FF);
        lipColor = const Color(0xFF818CF8);
        break;
      case AnswerCardVisualState.normal:
        borderColor = Colors.white;
        borderWidth = 2;
        break;
    }

    final hasVisual = ToddlerVectorArt.resolveArtId(assetKey, label) != null ||
        ToddlerVectorArt.fallbackEmoji(assetKey, label) != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          VoiceService.playSfx(MiloSfx.tap);
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: lipColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.07),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.only(bottom: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (hasVisual) ...[
                        ToddlerVectorArt(
                          assetKey: assetKey,
                          label: label,
                          size: 84,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ] else ...[
                        if (badgeKey != null) ...[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: visualState == AnswerCardVisualState.correct
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFE0F2FE),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                badgeKey!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: visualState == AnswerCardVisualState.correct
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF0369A1),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (visualState == AnswerCardVisualState.correct)
                  const Positioned(
                    top: -6,
                    right: -2,
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF15803D),
                      size: 32,
                    ),
                  ),
                if (visualState == AnswerCardVisualState.incorrect)
                  const Positioned(
                    top: -6,
                    right: -2,
                    child: Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFFF97316),
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
