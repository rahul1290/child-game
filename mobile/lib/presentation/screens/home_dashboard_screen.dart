import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../character/milo_widget.dart';
import '../../core/localization.dart';
import '../../features/activities/screens/coloring_gallery_screen.dart';
import '../../features/activities/screens/learning_worlds_screen.dart';
import '../state/app_state.dart';
import '../widgets/kids_game_ui.dart';
import 'class_selection_screen.dart';
import 'language_selection_screen.dart';
import 'milo_sound_settings_screen.dart';
import 'question_screen.dart';
import 'rewards_screen.dart';
import 'settings_screen.dart';
import 'subject_selection_screen.dart';

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _skyController;

  @override
  void initState() {
    super.initState();
    _skyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _skyController.dispose();
    super.dispose();
  }

  Future<void> _openParentProtectedSettings(BuildContext context, bool isHi) async {
    final unlocked = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          isHi ? 'अभिभावक जांच 👨‍👩‍👧' : 'Grown-Up Check 👨‍👩‍👧',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          isHi
              ? 'सेटिंग्स खोलने के लिए उत्तर चुनें: 2 + 3 = ?'
              : 'Parents only: What is 2 + 3 = ?',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          for (final ans in [3, 5, 7])
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(ans == 5),
              child: Text('$ans', style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
        ],
      ),
    );
    if (unlocked == true && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);
    final student = session.activeStudent;
    final isHi = session.languageCode == 'hi';

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                // Scenic Animated Header + Title + Milo
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: 224,
                      width: double.infinity,
                      child: AnimatedBuilder(
                        animation: _skyController,
                        builder: (context, _) => CustomPaint(
                          painter: SkyMeadowPainter(cloudPhase: _skyController.value),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(width: 40),
                              Expanded(
                                child: CartoonOutlinedText(
                                  strings.appTitle,
                                  fontSize: 23,
                                  fillColor: const Color(0xFFFEF08A),
                                  strokeColor: const Color(0xFF4C1D95),
                                  strokeWidth: 5.5,
                                ),
                              ),
                              Row(
                                children: [
                                  _CircleTopButton(
                                    icon: Icons.volume_up_rounded,
                                    color: const Color(0xFF15803D),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const MiloSoundSettingsScreen()),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _CircleTopButton(
                                    icon: Icons.translate,
                                    color: const Color(0xFF6366F1),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _CircleTopButton(
                                    icon: Icons.settings,
                                    color: const Color(0xFF475569),
                                    onTap: () => _openParentProtectedSettings(context, isHi),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          MiloCharacterWidget(
                            languageCode: session.languageCode,
                            size: 86,
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      right: 14,
                      bottom: 24,
                      child: IgnorePointer(
                        child: Text('🏫', style: TextStyle(fontSize: 28)),
                      ),
                    ),
                  ],
                ),

                // Wooden Explorer & Stats Banner
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: WoodenStatsBanner(
                      studentName: student?.displayName ?? 'Little Cub',
                      classLabel: strings.ageLevelLabel(session.selectedClassId),
                      stars: student?.starsTotal ?? 0,
                      xp: student?.xpTotal ?? 0,
                      onSelectClass: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ClassSelectionScreen()),
                      ),
                    ),
                  ),
                ),

                // Playable Dashboard Area
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    children: [
                      // Prominent Glossy 3D Play Now Button
                      Row(
                        children: [
                          const Text('✨', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Glossy3DButton(
                              gradientColors: const [Color(0xFFFDE047), Color(0xFFF59E0B)],
                              bevelColor: const Color(0xFFD97706),
                              borderRadius: 32,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => QuestionScreen(
                                    game: session.games.isNotEmpty ? session.games.last : null,
                                    randomAllSubjects: true,
                                    titleOverride: strings.playNow,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEA580C),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2.5),
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                                  ),
                                  const SizedBox(width: 12),
                                  CartoonOutlinedText(
                                    strings.playNow,
                                    fontSize: 25,
                                    fillColor: Colors.white,
                                    strokeColor: const Color(0xFF9A3412),
                                    strokeWidth: 4.5,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('✨', style: TextStyle(fontSize: 22)),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Direct Toddler 6 Learning Worlds & Coloring Studio Quick Launchers
                      Row(
                        children: [
                          Expanded(
                            child: Glossy3DButton(
                              gradientColors: const [Color(0xFFBAE6FD), Color(0xFF38BDF8)],
                              bevelColor: const Color(0xFF0284C7),
                              borderRadius: 24,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const LearningWorldsScreen()),
                              ),
                              child: Column(
                                children: [
                                  const Text('🎨 🔢 🦁 🧩', style: TextStyle(fontSize: 18)),
                                  const SizedBox(height: 3),
                                  Text(
                                    isHi ? '6 खेल दुनिया' : '6 Worlds',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Glossy3DButton(
                              gradientColors: const [Color(0xFFFBCFE8), Color(0xFFF472B6)],
                              bevelColor: const Color(0xFFDB2777),
                              borderRadius: 24,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const ColoringGalleryScreen()),
                              ),
                              child: Column(
                                children: [
                                  const Text('🦾 🦸 🦄 🦋', style: TextStyle(fontSize: 18)),
                                  const SizedBox(height: 3),
                                  Text(
                                    isHi ? 'रंग भरो' : 'Color Fill',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Clean 3-Card Quick Row
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.92,
                        children: [
                          GlossyTileCard(
                            emoji: '📚',
                            title: strings.chooseSubject,
                            gradientColors: const [Color(0xFFBAE6FD), Color(0xFF60A5FA)],
                            bevelColor: const Color(0xFF2563EB),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const SubjectSelectionScreen()),
                            ),
                          ),
                          GlossyTileCard(
                            emoji: '🏆',
                            title: strings.rewards,
                            gradientColors: const [Color(0xFFFEF08A), Color(0xFFFACC15)],
                            bevelColor: const Color(0xFFCA8A04),
                            showBadge: (student?.starsTotal ?? 0) > 0,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const RewardsScreen()),
                            ),
                          ),
                          GlossyTileCard(
                            emoji: '🎓',
                            title: strings.chooseClass,
                            gradientColors: const [Color(0xFFFBCFE8), Color(0xFFF472B6)],
                            bevelColor: const Color(0xFFDB2777),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ClassSelectionScreen()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const MeadowCrittersFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleTopButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleTopButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}
