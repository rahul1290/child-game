import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../character/milo_widget.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../state/app_state.dart';

class ResultsScreen extends ConsumerWidget {
  final int totalQuestions;
  final int correctCount;
  final int score;
  final int starsEarned;

  const ResultsScreen({
    super.key,
    required this.totalQuestions,
    required this.correctCount,
    required this.score,
    required this.starsEarned,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);

    return Scaffold(
      backgroundColor: const Color(0xFFFEF0C7),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 124,
                    height: 124,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: MiloCharacterWidget(
                        languageCode: session.languageCode,
                        size: 88,
                        showSpeechBubble: false,
                        bareAvatar: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.wellDone,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '⭐ $starsEarned ${strings.stars}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$correctCount / $totalQuestions Correct',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${strings.score}: $score XP',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF475569),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: const Color(0xFF15803D),
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () {
                          VoiceService.playSfx(MiloSfx.tap);
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              strings.backHome,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
