import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';
import 'class_selection_screen.dart';
import 'language_selection_screen.dart';
import 'milo_sound_settings_screen.dart';
import 'parent_setup_screen.dart';
import 'student_profile_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);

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
                          strings.settings,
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
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                    children: [
                      _SettingCard(
                        emoji: '🔊',
                        title: session.languageCode == 'hi'
                            ? 'माइलो की आवाज़ और ध्वनि'
                            : 'Milo Voice & Sound',
                        subtitle: VoiceService.preferredVoiceName ??
                            (VoiceService.speechEnabled ? 'Warm & Natural' : 'Chimes Only'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const MiloSoundSettingsScreen()),
                        ),
                      ),
                      _SettingCard(
                        emoji: '🌐',
                        title: strings.chooseLanguage,
                        subtitle: session.languageCode == 'hi' ? 'हिन्दी' : 'English',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
                        ),
                      ),
                      _SettingCard(
                        emoji: '🎓',
                        title: strings.chooseClass,
                        subtitle: strings.ageLevelLabel(session.selectedClassId),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ClassSelectionScreen()),
                        ),
                      ),
                      _SettingCard(
                        emoji: '🎒',
                        title: strings.studentProfilesTitle,
                        subtitle: session.activeStudent?.displayName ?? 'Little Cub',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const StudentProfileScreen()),
                        ),
                      ),
                      _SettingCard(
                        emoji: '👨‍👩‍👧',
                        title: strings.parentSetupTitle,
                        subtitle: 'Connect parent account',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ParentSetupScreen()),
                        ),
                      ),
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

class _SettingCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        leading: Text(emoji, style: const TextStyle(fontSize: 30)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 24, color: Color(0xFF64748B)),
        onTap: onTap,
      ),
    );
  }
}
