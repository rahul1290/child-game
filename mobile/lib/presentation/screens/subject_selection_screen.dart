import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';
import 'question_screen.dart';

class SubjectSelectionScreen extends ConsumerWidget {
  const SubjectSelectionScreen({super.key});

  static Map<String, Map<String, dynamic>> get _toddlerWorlds => {
        'math': {
          'en': '123 Counting',
          'hi': 'गिनती 123',
          'emoji': '🔢',
          'tint': const Color(0xFFBAE6FD),
        },
        'english': {
          'en': 'ABC & Words',
          'hi': 'अक्षर ABC',
          'emoji': '🔤',
          'tint': const Color(0xFFFBCFE8),
        },
        'hindi': {
          'en': 'Hindi Swar',
          'hi': 'हिन्दी स्वर अ-आ',
          'emoji': '🪔',
          'tint': const Color(0xFFFED7AA),
        },
        'science': {
          'en': 'Animals & Nature',
          'hi': 'जानवर और फल',
          'emoji': '🦁',
          'tint': const Color(0xFFA7F3D0),
        },
        'logic': {
          'en': 'Colors & Shapes',
          'hi': 'रंग और आकार',
          'emoji': '🎨',
          'tint': const Color(0xFFE9D5FF),
        },
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);
    final isHi = session.languageCode == 'hi';

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFFE),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                  child: Row(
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
                            onTap: () => Navigator.of(context).pop(),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(Icons.chevron_left_rounded, color: Color(0xFF0F172A), size: 28),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.chooseSubject,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
                    children: [
                      ...session.subjects.map((s) {
                        final world = _toddlerWorlds[s.code];
                        final title = world != null
                            ? (isHi ? world['hi'] as String : world['en'] as String)
                            : s.localizedName(session.languageCode);
                        final emoji = (world?['emoji'] as String?) ?? '✨';
                        final tint = (world?['tint'] as Color?) ?? const Color(0xFFBAE6FD);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                VoiceService.playSfx(MiloSfx.tap);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => QuestionScreen(
                                      game: session.games.isNotEmpty ? session.games.last : null,
                                      subjectId: s.id,
                                      titleOverride: title,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.only(bottom: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFC8DEF0),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: tint,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(emoji, style: const TextStyle(fontSize: 30)),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.play_circle_filled_rounded,
                                        size: 38,
                                        color: Color(0xFF15803D),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                  child: CharacterWidget(languageCode: session.languageCode, size: 58),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
