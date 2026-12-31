import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/voice_service.dart';
import '../../../presentation/state/app_state.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/character_widget.dart';
import 'world_activities_screen.dart';

class LearningWorldsScreen extends ConsumerStatefulWidget {
  const LearningWorldsScreen({super.key});

  @override
  ConsumerState<LearningWorldsScreen> createState() => _LearningWorldsScreenState();
}

class _LearningWorldsScreenState extends ConsumerState<LearningWorldsScreen> {
  List<LearningWorldModel> _worlds = [];
  String? _selectedAge;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final repo = ref.read(syncRepositoryProvider);
    final worlds = await repo.fetchLearningWorlds(ageGroup: _selectedAge);
    await repo.syncToddlerPack(
      ageGroup: _selectedAge,
      languageCode: ref.read(appSessionProvider).languageCode,
    );
    if (!mounted) return;
    setState(() {
      _worlds = worlds;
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
                          isHi ? '6 मज़ेदार खेल दुनिया' : '6 Learning Worlds',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Toddler Age Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  child: Row(
                    children: [
                      _AgeChip(
                        label: isHi ? 'सभी उम्र' : 'All Ages',
                        selected: _selectedAge == null,
                        onTap: () {
                          setState(() => _selectedAge = null);
                          _load();
                        },
                      ),
                      const SizedBox(width: 8),
                      for (final age in ['2-3', '3-4', '4-5']) ...[
                        _AgeChip(
                          label: isHi ? '$age साल' : '$age Years',
                          selected: _selectedAge == age,
                          onTap: () {
                            setState(() => _selectedAge = age);
                            _load();
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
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
                          itemCount: _worlds.length,
                          itemBuilder: (context, idx) {
                            final world = _worlds[idx];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(26),
                                onTap: () {
                                  VoiceService.playSfx(MiloSfx.tap);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => WorldActivitiesScreen(
                                        world: world,
                                        ageGroup: _selectedAge,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  decoration: BoxDecoration(
                                    color: world.accentColor.withValues(alpha: 0.8),
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(26),
                                      border: Border.all(color: world.accentColor, width: 2.5),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 66,
                                          height: 66,
                                          decoration: BoxDecoration(
                                            color: world.accentColor.withValues(alpha: 0.18),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(world.emoji, style: const TextStyle(fontSize: 38)),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          world.localizedName(session.languageCode),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: world.accentColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            isHi
                                                ? '${world.publishedCount} खेल'
                                                : '${world.publishedCount} Activities',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: world.accentColor,
                                            ),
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
                        ? 'कोई भी खेल दुनिया चुनें और मज़े से सीखें!'
                        : 'Pick any Learning World to play with Milo!',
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

class _AgeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AgeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: selected ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      selected: selected,
      selectedColor: const Color(0xFF15803D),
      backgroundColor: Colors.white,
      onSelected: (_) => onTap(),
    );
  }
}
