import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../state/app_state.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      _CleanBackBtn(onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.chooseLanguage,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _PastelChoiceCard(
                    emoji: '🇬🇧',
                    title: 'English',
                    subtitle: 'Learn with Milo in English',
                    selected: session.languageCode == 'en',
                    onTap: () async {
                      VoiceService.playSfx(MiloSfx.tap);
                      await ref.read(appSessionProvider.notifier).setLanguage('en');
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 14),
                  _PastelChoiceCard(
                    emoji: '🇮🇳',
                    title: 'हिन्दी (Hindi)',
                    subtitle: 'माइलो के साथ हिन्दी में सीखें',
                    selected: session.languageCode == 'hi',
                    onTap: () async {
                      VoiceService.playSfx(MiloSfx.tap);
                      await ref.read(appSessionProvider.notifier).setLanguage('hi');
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                  const Spacer(),
                  CharacterWidget(languageCode: session.languageCode, size: 62),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CleanBackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _CleanBackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          onTap: onTap,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.chevron_left_rounded, color: Color(0xFF0F172A), size: 28),
          ),
        ),
      ),
    );
  }
}

class _PastelChoiceCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PastelChoiceCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF15803D) : const Color(0xFFC8DEF0),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? const Color(0xFF15803D) : Colors.white,
                width: selected ? 3 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF15803D), size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
