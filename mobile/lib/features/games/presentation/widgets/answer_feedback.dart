import 'package:flutter/material.dart';
import '../../../../character/milo_widget.dart';
import '../../../../core/localization.dart';

class AnswerFeedback extends StatelessWidget {
  final bool isCorrect;
  final String languageCode;
  final String? explanation;
  final String? hintText;
  final bool canProceed;
  final bool isLastQuestion;
  final VoidCallback onNext;

  const AnswerFeedback({
    super.key,
    required this.isCorrect,
    required this.languageCode,
    this.explanation,
    this.hintText,
    required this.canProceed,
    required this.isLastQuestion,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isHi = languageCode == 'hi';
    final strings = AppStrings(languageCode);
    final title = isCorrect
        ? (isHi ? 'बहुत बढ़िया! आपका जवाब सही है!' : 'You got it!')
        : (isHi ? 'कोई बात नहीं! एक बार फिर कोशिश करें।' : 'Good try!');

    final accentColor = isCorrect ? const Color(0xFF15803D) : const Color(0xFFEA580C);
    final btnColor = isCorrect ? const Color(0xFF15803D) : const Color(0xFFF59E0B);
    final btnLabel = isLastQuestion
        ? (isHi ? 'तारे देखें' : 'See my stars')
        : strings.nextQuestion;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          MiloCharacterWidget(
            languageCode: languageCode,
            size: 62,
            showSpeechBubble: false,
            bareAvatar: true,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: accentColor,
            ),
          ),
          if (!isCorrect && hintText != null && hintText!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${isHi ? "संकेत" : "Hint"}: $hintText',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9A3412),
              ),
            ),
          ],
          if (isCorrect && explanation != null && explanation!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              explanation!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
          ],
          if (canProceed) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: btnColor,
                borderRadius: BorderRadius.circular(28),
                elevation: 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: onNext,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: (isCorrect
                                  ? const Color(0xFF14532D)
                                  : const Color(0xFFB45309))
                              .withValues(alpha: 0.35),
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isLastQuestion)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(Icons.star_rounded, color: Color(0xFFFACC15), size: 22),
                          ),
                        Text(
                          btnLabel,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (!isLastQuestion)
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
