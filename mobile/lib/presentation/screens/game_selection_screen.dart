import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../state/app_state.dart';
import 'question_screen.dart';

class GameSelectionScreen extends ConsumerWidget {
  final int? subjectId;
  const GameSelectionScreen({super.key, this.subjectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(strings.chooseGame)),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: session.games.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, idx) {
          final game = session.games[idx];
          final emoji = game.slug == 'math_challenge' ? '🧮' : '🧭';
          return InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QuestionScreen(game: game, subjectId: subjectId),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: game.slug == 'math_challenge'
                      ? [const Color(0xFF4F46E5), const Color(0xFF6366F1)]
                      : [const Color(0xFF0EA5E9), const Color(0xFF10B981)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 48)),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.localizedName(session.languageCode),
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          game.localizedDescription(session.languageCode),
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
