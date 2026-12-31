import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../character/milo_widget.dart';
import '../../core/voice_service.dart';
import '../state/app_state.dart';

class MiloSoundSettingsScreen extends ConsumerStatefulWidget {
  const MiloSoundSettingsScreen({super.key});

  @override
  ConsumerState<MiloSoundSettingsScreen> createState() =>
      _MiloSoundSettingsScreenState();
}

class _MiloSoundSettingsScreenState
    extends ConsumerState<MiloSoundSettingsScreen> {
  List<BrowserVoiceOption> _voices = const [];

  @override
  void initState() {
    super.initState();
    _refreshVoices();
  }

  void _refreshVoices() {
    setState(() {
      _voices = VoiceService.availableVoices();
    });
  }

  void _testMilo(String lang) {
    final msg = lang == 'hi'
        ? 'नमस्ते दोस्त! मैं माइलो हूँ! चलो साथ में खेलते हैं!'
        : 'Hi friend! I am Milo! Let us play and learn together!';
    VoiceService.playSfx(MiloSfx.wave);
    VoiceService.speak(msg, lang);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final lang = session.languageCode;
    final isHi = lang == 'hi';
    final style = VoiceService.voiceStyle;
    final selectedVoice = VoiceService.preferredVoiceName;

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
                              child: Icon(Icons.chevron_left_rounded,
                                  color: Color(0xFF0F172A), size: 28),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isHi ? 'माइलो की आवाज़ और ध्वनि' : 'Milo Voice & Sound',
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
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                    children: [
                      // Milo Sound Tester Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                MiloCharacterWidget(
                                  languageCode: lang,
                                  size: 68,
                                  showSpeechBubble: false,
                                  bareAvatar: true,
                                  onTap: () => _testMilo(lang),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isHi ? 'माइलो की आवाज़ चुनें' : 'Choose Milo’s Sound',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isHi
                                            ? 'पसंदीदा टोन या केवल मधुर संगीत चुनें'
                                            : 'Pick a natural voice or gentle chimes only',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: Color(0xFF475569),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: Material(
                                color: const Color(0xFF15803D),
                                borderRadius: BorderRadius.circular(24),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(24),
                                  onTap: () => _testMilo(lang),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.volume_up_rounded, color: Colors.white),
                                        const SizedBox(width: 8),
                                        Text(
                                          isHi ? 'माइलो की आवाज़ सुनें' : 'Test Milo Voice',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Sound Effects & Voice Toggles
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: const Color(0xFF15803D),
                              title: Text(
                                isHi ? 'बोली गई आवाज़' : 'Spoken Voice',
                                style: const TextStyle(fontWeight: FontWeight.w900),
                              ),
                              subtitle: Text(
                                isHi ? 'बंद करने पर केवल मधुर संगीत बजेगा' : 'Turn off to hear cute chimes only',
                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                              ),
                              value: VoiceService.speechEnabled,
                              onChanged: (v) async {
                                await VoiceService.setSpeechEnabled(v);
                                if (!v) {
                                  await VoiceService.setVoiceStyle(MiloVoiceStyle.chimesOnly);
                                } else if (VoiceService.voiceStyle == MiloVoiceStyle.chimesOnly) {
                                  await VoiceService.setVoiceStyle(MiloVoiceStyle.warmNatural);
                                }
                                setState(() {});
                              },
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: const Color(0xFF15803D),
                              title: Text(
                                isHi ? 'खेल की ध्वनियाँ (SFX)' : 'Playful Game Chimes',
                                style: const TextStyle(fontWeight: FontWeight.w900),
                              ),
                              subtitle: Text(
                                isHi ? 'सही उत्तर और टैप पर मधुर घंटी' : 'Warm marimba chimes on taps & rewards',
                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                              ),
                              value: VoiceService.sfxEnabled,
                              onChanged: (v) async {
                                await VoiceService.setSfxEnabled(v);
                                if (v) VoiceService.playSfx(MiloSfx.correct);
                                setState(() {});
                              },
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => VoiceService.playSfx(MiloSfx.correct),
                                    child: const Text('Correct ✨'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => VoiceService.playSfx(MiloSfx.celebrate),
                                    child: const Text('Celebrate 🎉'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Text(
                        isHi ? 'आवाज़ का अंदाज़' : 'Voice Style',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _StyleTile(
                        emoji: '🌤️',
                        title: isHi ? 'सहज और मधुर (अनुशंसित)' : 'Warm & Natural',
                        subtitle: isHi ? 'साफ़ और प्यारी आवाज़' : 'Clear, natural voice without distortion',
                        selected: style == MiloVoiceStyle.warmNatural,
                        onTap: () async {
                          await VoiceService.setVoiceStyle(MiloVoiceStyle.warmNatural);
                          setState(() {});
                          _testMilo(lang);
                        },
                      ),
                      _StyleTile(
                        emoji: '📖',
                        title: isHi ? 'शांत कहानी वाचक' : 'Gentle Storyteller',
                        subtitle: isHi ? 'धीमी और शांत लय' : 'Calm, slower storytelling pace',
                        selected: style == MiloVoiceStyle.gentleStory,
                        onTap: () async {
                          await VoiceService.setVoiceStyle(MiloVoiceStyle.gentleStory);
                          setState(() {});
                          _testMilo(lang);
                        },
                      ),
                      _StyleTile(
                        emoji: '🎈',
                        title: isHi ? 'चंचल और खुश' : 'Playful Cheerful',
                        subtitle: isHi ? 'थोड़ी ऊँची और उत्साही टोन' : 'Bright, peppy kid-game tone',
                        selected: style == MiloVoiceStyle.playful,
                        onTap: () async {
                          await VoiceService.setVoiceStyle(MiloVoiceStyle.playful);
                          setState(() {});
                          _testMilo(lang);
                        },
                      ),
                      _StyleTile(
                        emoji: '🎵',
                        title: isHi ? 'केवल मधुर संगीत (बिना बोली)' : 'Cute Chimes Only (No Speech)',
                        subtitle: isHi ? 'कोई रोबोटिक आवाज़ नहीं, केवल झंकार' : 'Only cozy xylophone & reward sounds',
                        selected: style == MiloVoiceStyle.chimesOnly,
                        onTap: () async {
                          await VoiceService.setVoiceStyle(MiloVoiceStyle.chimesOnly);
                          VoiceService.playSfx(MiloSfx.celebrate);
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isHi ? 'डिवाइस की आवाज़ें चुनें' : 'Available Browser Voices',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _refreshVoices,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(isHi ? 'ताज़ा करें' : 'Refresh'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _VoiceRow(
                        name: isHi ? 'स्वचालित सर्वश्रेष्ठ आवाज़' : 'Auto Best Natural Voice',
                        lang: lang == 'hi' ? 'hi-IN' : 'en-US',
                        isNatural: true,
                        selected: selectedVoice == null,
                        onTap: () async {
                          await VoiceService.setPreferredVoiceName(null);
                          setState(() {});
                          _testMilo(lang);
                        },
                      ),
                      if (_voices.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            isHi
                                ? 'ब्राउज़र की आवाज़ें लोड नहीं हुईं — ऊपर "ताज़ा करें" दबाएँ या Chrome/Edge का उपयोग करें।'
                                : 'Tap Refresh above after interacting with the page to list installed browser/OS voices (Microsoft Edge Natural voices & Chrome Google voices sound best!).',
                            style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                          ),
                        ),
                      ..._voices.map(
                        (v) => _VoiceRow(
                          name: v.name,
                          lang: v.lang,
                          isNatural: v.isNatural,
                          selected: selectedVoice == v.name,
                          onTap: () async {
                            await VoiceService.setPreferredVoiceName(v.name);
                            if (VoiceService.voiceStyle == MiloVoiceStyle.chimesOnly) {
                              await VoiceService.setVoiceStyle(MiloVoiceStyle.warmNatural);
                            }
                            setState(() {});
                            final sampleLang =
                                v.lang.toLowerCase().startsWith('hi') ? 'hi' : 'en';
                            _testMilo(sampleLang);
                          },
                        ),
                      ),
                    ],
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

class _StyleTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _StyleTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? const Color(0xFF15803D) : Colors.white,
          width: selected ? 2.5 : 1,
        ),
      ),
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 28)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
        ),
        trailing: Icon(
          selected ? Icons.check_circle_rounded : Icons.play_circle_outline_rounded,
          color: selected ? const Color(0xFF15803D) : const Color(0xFF64748B),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _VoiceRow extends StatelessWidget {
  final String name;
  final String lang;
  final bool isNatural;
  final bool selected;
  final VoidCallback onTap;

  const _VoiceRow({
    required this.name,
    required this.lang,
    required this.isNatural,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? const Color(0xFF15803D) : Colors.white,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        dense: true,
        title: Row(
          children: [
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
            if (isNatural) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Natural',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(lang, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        trailing: Icon(
          selected ? Icons.check_circle_rounded : Icons.volume_up_rounded,
          color: selected ? const Color(0xFF15803D) : const Color(0xFF475569),
          size: 22,
        ),
        onTap: onTap,
      ),
    );
  }
}
