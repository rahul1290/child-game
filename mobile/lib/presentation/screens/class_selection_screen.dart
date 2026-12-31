import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';

class ClassSelectionScreen extends ConsumerWidget {
  const ClassSelectionScreen({super.key});

  static const _toddlerLevels = [
    {'id': 1, 'emoji': '🐣', 'titleEn': 'Little Cubs', 'titleHi': 'नन्हे कदम', 'ageEn': '2–3 Years', 'ageHi': '2–3 साल', 'tint': Color(0xFFFEF08A)},
    {'id': 2, 'emoji': '🧸', 'titleEn': 'Nursery', 'titleHi': 'नर्सरी', 'ageEn': '3–4 Years', 'ageHi': '3–4 साल', 'tint': Color(0xFFBAE6FD)},
    {'id': 3, 'emoji': '🎈', 'titleEn': 'Pre-K / LKG', 'titleHi': 'एल.के.जी.', 'ageEn': '4–5 Years', 'ageHi': '4–5 साल', 'tint': Color(0xFFA7F3D0)},
    {'id': 4, 'emoji': '🚀', 'titleEn': 'Kindergarten', 'titleHi': 'यू.के.जी.', 'ageEn': '5–6 Years', 'ageHi': '5–6 साल', 'tint': Color(0xFFE9D5FF)},
  ];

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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                children: [
                  Row(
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
                          strings.chooseClass,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: _toddlerLevels.length,
                      itemBuilder: (context, idx) {
                        final lvl = _toddlerLevels[idx];
                        final id = lvl['id'] as int;
                        final selected = session.selectedClassId == id;
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () async {
                              VoiceService.playSfx(MiloSfx.tap);
                              await ref.read(appSessionProvider.notifier).setClassId(id);
                              if (context.mounted) Navigator.of(context).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: selected ? const Color(0xFF15803D) : const Color(0xFFC8DEF0),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: selected ? const Color(0xFF15803D) : Colors.white,
                                    width: selected ? 3 : 1,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 66,
                                            height: 66,
                                            decoration: BoxDecoration(
                                              color: lvl['tint'] as Color,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(lvl['emoji'] as String, style: const TextStyle(fontSize: 38)),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            isHi ? (lvl['titleHi'] as String) : (lvl['titleEn'] as String),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              isHi ? (lvl['ageHi'] as String) : (lvl['ageEn'] as String),
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF475569),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      const Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Icon(Icons.check_circle_rounded, color: Color(0xFF15803D), size: 26),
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
