import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../character/milo_controller.dart';
import '../../core/voice_service.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';
import 'question_screen.dart';

class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final isHi = session.languageCode == 'hi';
    final title = isHi ? 'दैनिक चुनौती' : 'Daily Challenge';

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFFE),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      _BackBtn(onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEDE9FE),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('📅', style: TextStyle(fontSize: 48)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isHi ? 'आज के 5 आसान खेल!' : 'Today’s 5-Question Challenge!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHi
                              ? 'माइलो के साथ 5 आसान और मज़ेदार पहेलियाँ खेलकर तारे जीतें!'
                              : 'Play 5 fun picture & counting puzzles with Milo to win stars!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: const Color(0xFF15803D),
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () {
                          VoiceService.playSfx(MiloSfx.tap);
                          ref.read(miloControllerProvider.notifier).onQuestionStart(
                                customEn: 'Daily Challenge time! Let us win stars!',
                                customHi: 'दैनिक चुनौती का समय! आइए तारे जीतें!',
                              );
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => QuestionScreen(
                                game: session.games.isNotEmpty ? session.games.last : null,
                                randomAllSubjects: true,
                                titleOverride: title,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFFACC15), size: 24),
                              const SizedBox(width: 8),
                              Text(
                                isHi ? 'चुनौती शुरू करें!' : 'Start Challenge!',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  CharacterWidget(languageCode: session.languageCode, size: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _BackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          onTap: onTap,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.chevron_left_rounded, color: Color(0xFF0F172A), size: 28),
          ),
        ),
      ),
    );
  }
}
