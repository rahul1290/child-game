import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/app_state.dart';
import 'question_screen.dart';

class _InteractiveGameTile {
  final String? slug;
  final String emoji;
  final String titleEn;
  final String titleHi;
  final String descEn;
  final String descHi;
  final Color color;

  const _InteractiveGameTile({
    required this.slug,
    required this.emoji,
    required this.titleEn,
    required this.titleHi,
    required this.descEn,
    required this.descHi,
    required this.color,
  });
}

const _interactiveGames = [
  _InteractiveGameTile(
    slug: null,
    emoji: '🎮',
    titleEn: 'All Interactive Games',
    titleHi: 'सभी इंटरैक्टिव खेल',
    descEn: 'Play a fun mix of counting, puzzles & blocks!',
    descHi: 'गिनती, पहेलियाँ और ब्लॉक का मज़ेदार मिश्रण!',
    color: Color(0xFF4F46E5),
  ),
  _InteractiveGameTile(
    slug: 'object_counting',
    emoji: '🍎',
    titleEn: 'Object Counting',
    titleHi: 'वस्तु गिनती',
    descEn: 'Tap and count fruits, stars, and objects',
    descHi: 'फल, तारे और वस्तुओं को टैप करके गिनें',
    color: Color(0xFFEF4444),
  ),
  _InteractiveGameTile(
    slug: 'drag_drop',
    emoji: '🧺',
    titleEn: 'Drag & Drop Sorting',
    titleHi: 'खींचें और छोड़ें',
    descEn: 'Drag animals and fruits into matching baskets',
    descHi: 'जानवरों और फलों को सही टोकरी में रखें',
    color: Color(0xFF0EA5E9),
  ),
  _InteractiveGameTile(
    slug: 'sequence_puzzle',
    emoji: '🔢',
    titleEn: 'Sequence Puzzles',
    titleHi: 'क्रम पहेली',
    descEn: 'Arrange numbers and steps in the right order',
    descHi: 'संख्याओं और चरणों को सही क्रम में लगाएँ',
    color: Color(0xFF8B5CF6),
  ),
  _InteractiveGameTile(
    slug: 'math_blocks',
    emoji: '🧱',
    titleEn: 'Math Blocks',
    titleHi: 'गणित ब्लॉक',
    descEn: 'Build numbers with colorful math blocks',
    descHi: 'रंगीन ब्लॉक से जोड़ और घटाव हल करें',
    color: Color(0xFF10B981),
  ),
  _InteractiveGameTile(
    slug: 'interactive_matching',
    emoji: '🧩',
    titleEn: 'Shape & Pair Matching',
    titleHi: 'जोड़ी मिलान खेल',
    descEn: 'Match shapes and objects to their pairs',
    descHi: 'आकृतियों को उनके सही गुणों से मिलाएँ',
    color: Color(0xFFF59E0B),
  ),
  _InteractiveGameTile(
    slug: 'object_exploration',
    emoji: '🔍',
    titleEn: 'Spot & Explore',
    titleHi: 'खोजें और पहचानें',
    descEn: 'Find hidden target objects in the picture',
    descHi: 'चित्र में छिपी सही वस्तुओं को खोजें',
    color: Color(0xFFF97316),
  ),
  _InteractiveGameTile(
    slug: 'character_quiz',
    emoji: '🦉',
    titleEn: 'Milo Story Quiz',
    titleHi: 'माइलो कहानी खेल',
    descEn: 'Answer Milo’s interactive picture challenges',
    descHi: 'माइलो की मज़ेदार चित्र पहेलियों का उत्तर दें',
    color: Color(0xFFEC4899),
  ),
];

class InteractiveGamesScreen extends ConsumerWidget {
  const InteractiveGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final isHi = session.languageCode == 'hi';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(isHi ? 'इंटरैक्टिव खेल' : 'Interactive Games'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: _interactiveGames.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          final item = _interactiveGames[idx];
          final title = isHi ? item.titleHi : item.titleEn;
          final desc = isHi ? item.descHi : item.descEn;

          return InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QuestionScreen(
                  game: session.games.isNotEmpty ? session.games.last : null,
                  onlyInteractive: true,
                  interactionType: item.slug,
                  randomAllSubjects: item.slug == null,
                  titleOverride: title,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: item.color.withValues(alpha: 0.35), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: item.color.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          desc,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.play_circle_fill, size: 34, color: item.color),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
