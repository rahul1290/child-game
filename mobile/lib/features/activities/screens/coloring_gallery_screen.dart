import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/voice_service.dart';
import '../../../presentation/state/app_state.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/character_widget.dart';
import 'activity_player_screen.dart';

class ColoringGalleryScreen extends ConsumerStatefulWidget {
  const ColoringGalleryScreen({super.key});

  @override
  ConsumerState<ColoringGalleryScreen> createState() => _ColoringGalleryScreenState();
}

class _ColoringGalleryScreenState extends ConsumerState<ColoringGalleryScreen> {
  List<ToddlerActivityModel> _coloringGames = [];
  LearningWorldModel? _colorWorld;
  bool _loading = true;

  static const _icons = <String, String>{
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(syncRepositoryProvider);
    final worlds = await repo.fetchLearningWorlds();
    final cw = worlds.where((w) => w.slug == 'color-world').firstOrNull ??
        const LearningWorldModel(
          id: 1,
          slug: 'color-world',
          nameEn: 'Color World',
          nameHi: 'रंगों की दुनिया',
          descriptionEn: 'Color cartoon characters & heroes!',
          descriptionHi: 'कार्टून चित्रों और हीरो में रंग भरें!',
          iconKey: 'palette',
          colorHex: '#F472B6',
          sortOrder: 1,
        );

    final colorActs = await repo.fetchActivitiesForWorld(worldSlug: 'color-world');
    final puzzleActs = await repo.fetchActivitiesForWorld(worldSlug: 'puzzle-world');
    final combined = [...colorActs, ...puzzleActs]
        .where((a) => a.activityType == 'color_filling')
        .toList();

    if (!mounted) return;
    setState(() {
      _colorWorld = cw;
      _coloringGames = combined;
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
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
                      Expanded(
                        child: Text(
                          isHi ? 'रंग भरो • कार्टून और हीरो 🎨' : 'Coloring Studio 🎨',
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
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.90,
                          ),
                          itemCount: _coloringGames.length,
                          itemBuilder: (context, idx) {
                            final act = _coloringGames[idx];
                            final tplKey = (act.configJson['template_key'] as String?) ?? 'butterfly';
                            final emoji = _icons[tplKey] ?? '🎨';

                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(26),
                                onTap: () {
                                  VoiceService.playSfx(MiloSfx.tap);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ActivityPlayerScreen(
                                        world: _colorWorld!,
                                        activities: _coloringGames,
                                        initialIndex: idx,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF472B6),
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(26),
                                      border: Border.all(color: const Color(0xFFF472B6), width: 2.5),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 68,
                                          height: 68,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFDF2F8),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(emoji, style: const TextStyle(fontSize: 40)),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          act.titleFor(session.languageCode),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  child: ActivityCharacterWidget(
                    languageCode: session.languageCode,
                    message: isHi
                        ? 'आयरन हीरो, सुपर हीरो, डायनासोर या तितली में रंग भरें!'
                        : 'Pick Iron Hero, Super Hero, Dino, Unicorn, or Butterfly to paint!',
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
