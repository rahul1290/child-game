import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final isHi = session.languageCode == 'hi';
    final stars = session.activeStudent?.starsTotal ?? 0;
    final xp = session.activeStudent?.xpTotal ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFFE),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
                          isHi ? 'उपलब्धियाँ' : 'Achievements',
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
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: ref.read(localDatabaseProvider).getLocalRewards(),
                    builder: (context, snap) {
                      final unlockedKeys = (snap.data ?? []).map((e) => e['reward_key'] as String).toSet();
                      final milestones = [
                        {
                          'key': 'first_star',
                          'emoji': '⭐',
                          'title': isHi ? 'पहला तारा' : 'First Star Explorer',
                          'desc': isHi ? 'अपना पहला तारा जीतें' : 'Earn your very first star',
                          'unlocked': unlockedKeys.contains('first_star') || stars >= 1,
                        },
                        {
                          'key': 'perfect_round',
                          'emoji': '🏆',
                          'title': isHi ? 'परफेक्ट राउंड' : 'Milo Perfect Round',
                          'desc': isHi ? 'एक राउंड के सभी उत्तर सही दें' : 'Answer every question correctly in a round',
                          'unlocked': unlockedKeys.contains('perfect_round'),
                        },
                        {
                          'key': 'star_collector',
                          'emoji': '🌟',
                          'title': isHi ? 'तारा संग्रहकर्ता' : 'Super Star Collector',
                          'desc': isHi ? '10 कुल तारे इकट्ठा करें' : 'Collect 10 total stars ($stars / 10)',
                          'unlocked': stars >= 10,
                        },
                        {
                          'key': 'xp_master',
                          'emoji': '🚀',
                          'title': isHi ? 'XP चैंपियन' : 'XP Adventure Champion',
                          'desc': isHi ? '100 XP प्राप्त करें' : 'Reach 100 XP ($xp / 100)',
                          'unlocked': xp >= 100,
                        },
                      ];

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                        children: [
                          ...milestones.map((m) {
                            final unlocked = m['unlocked'] == true;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: unlocked ? const Color(0xFF15803D) : Colors.white,
                                  width: unlocked ? 2.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Opacity(
                                    opacity: unlocked ? 1.0 : 0.4,
                                    child: Text(m['emoji'] as String, style: const TextStyle(fontSize: 36)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m['title'] as String,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          m['desc'] as String,
                                          style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    unlocked ? Icons.check_circle_rounded : Icons.lock_outline,
                                    color: unlocked ? const Color(0xFF15803D) : const Color(0xFF94A3B8),
                                    size: 28,
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      );
                    },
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
