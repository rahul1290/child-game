import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/voice_service.dart';
import '../../../presentation/state/app_state.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/character_widget.dart';
import 'activity_player_screen.dart';

class WorldActivitiesScreen extends ConsumerStatefulWidget {
  final LearningWorldModel world;
  final String? ageGroup;

  const WorldActivitiesScreen({
    super.key,
    required this.world,
    this.ageGroup,
  });

  @override
  ConsumerState<WorldActivitiesScreen> createState() => _WorldActivitiesScreenState();
}

class _WorldActivitiesScreenState extends ConsumerState<WorldActivitiesScreen> {
  List<ToddlerActivityModel> _activities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final acts = await ref.read(syncRepositoryProvider).fetchActivitiesForWorld(
          worldSlug: widget.world.slug,
          ageGroup: widget.ageGroup,
        );
    if (!mounted) return;
    setState(() {
      _activities = acts;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final isHi = session.languageCode == 'hi';

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFFE),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                  child: Row(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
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
                      Text(widget.world.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.world.localizedName(session.languageCode),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _activities.isEmpty
                          ? Center(
                              child: Text(
                                isHi ? 'अभी इस उम्र के लिए खेल नहीं हैं।' : 'No activities for this age yet.',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
                              itemCount: _activities.length,
                              itemBuilder: (context, idx) {
                                final act = _activities[idx];
                                const templateIcons = <String, String>{
                                  'iron_hero': '🦾',
                                  'super_kid': '🦸',
                                  'robot_buddy': '🤖',
                                  'dino_buddy': '🦖',
                                  'unicorn': '🦄',
                                  'castle': '🏰',
                                  'butterfly': '🦋',
                                  'flower': '🌸',
                                  'fish': '🐟',
                                  'rocket': '🚀',
                                };
                                final tplKey = act.configJson['template_key']?.toString();
                                final leadingEmoji = act.activityType == 'color_filling' && tplKey != null
                                    ? (templateIcons[tplKey] ?? widget.world.emoji)
                                    : widget.world.emoji;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: widget.world.accentColor.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    leading: CircleAvatar(
                                      radius: 26,
                                      backgroundColor: widget.world.accentColor.withValues(alpha: 0.18),
                                      child: Text(leadingEmoji, style: const TextStyle(fontSize: 26)),
                                    ),
                                    title: Text(
                                      act.titleFor(session.languageCode),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${act.ageGroup} ${isHi ? "साल" : "yrs"} • ⭐ ${act.starsReward}',
                                      style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
                                    ),
                                    trailing: const Icon(
                                      Icons.play_circle_filled_rounded,
                                      color: Color(0xFF15803D),
                                      size: 40,
                                    ),
                                    onTap: () {
                                      VoiceService.playSfx(MiloSfx.tap);
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ActivityPlayerScreen(
                                            world: widget.world,
                                            activities: _activities,
                                            initialIndex: idx,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                  child: ActivityCharacterWidget(
                    languageCode: session.languageCode,
                    message: widget.world.localizedDescription(session.languageCode),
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
