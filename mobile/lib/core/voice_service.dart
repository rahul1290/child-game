import 'package:shared_preferences/shared_preferences.dart';

import 'voice_service_stub.dart'
    if (dart.library.js_interop) 'voice_service_web.dart'
    if (dart.library.io) 'voice_service_io.dart';

enum MiloSfx {
  tap,
  wave,
  correct,
  tryAgain,
  celebrate,
}

enum MiloVoiceStyle {
  warmNatural,
  gentleStory,
  playful,
  chimesOnly,
}

class BrowserVoiceOption {
  final String name;
  final String lang;
  final bool isNatural;

  const BrowserVoiceOption({
    required this.name,
    required this.lang,
    required this.isNatural,
  });
}

/// Non-blocking bilingual character voice, custom reaction audio, and warm
/// toy-marimba sound effects helper with user-selectable voice presets.
class VoiceService {
  static const _kStyleKey = 'klp_milo_voice_style';
  static const _kVoiceNameKey = 'klp_milo_voice_name';
  static const _kSpeechOnKey = 'klp_milo_speech_on';
  static const _kSfxOnKey = 'klp_milo_sfx_on';

  static MiloVoiceStyle _voiceStyle = MiloVoiceStyle.warmNatural;
  static String? _preferredVoiceName;
  static bool _speechEnabled = true;
  static bool _sfxEnabled = true;
  static final Map<String, String> _customEventAudio = {};

  static MiloVoiceStyle get voiceStyle => _voiceStyle;
  static String? get preferredVoiceName => _preferredVoiceName;
  static bool get speechEnabled => _speechEnabled && _voiceStyle != MiloVoiceStyle.chimesOnly;
  static bool get sfxEnabled => _sfxEnabled;

  static Future<void> init() async {
    initVoicePlatform();
    try {
      final prefs = await SharedPreferences.getInstance();
      final styleName = prefs.getString(_kStyleKey);
      _voiceStyle = MiloVoiceStyle.values.firstWhere(
        (e) => e.name == styleName,
        orElse: () => MiloVoiceStyle.warmNatural,
      );
      final savedVoice = prefs.getString(_kVoiceNameKey);
      _preferredVoiceName = (savedVoice != null && savedVoice.isNotEmpty) ? savedVoice : null;
      _speechEnabled = prefs.getBool(_kSpeechOnKey) ?? true;
      _sfxEnabled = prefs.getBool(_kSfxOnKey) ?? true;
    } catch (_) {}
  }

  static Future<void> setVoiceStyle(MiloVoiceStyle style) async {
    _voiceStyle = style;
    if (style != MiloVoiceStyle.chimesOnly && !_speechEnabled) {
      _speechEnabled = true;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kStyleKey, style.name);
      await prefs.setBool(_kSpeechOnKey, _speechEnabled);
    } catch (_) {}
  }

  static Future<void> setPreferredVoiceName(String? name) async {
    _preferredVoiceName = (name != null && name.isNotEmpty) ? name : null;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_preferredVoiceName == null) {
        await prefs.remove(_kVoiceNameKey);
      } else {
        await prefs.setString(_kVoiceNameKey, _preferredVoiceName!);
      }
    } catch (_) {}
  }

  static Future<void> setSpeechEnabled(bool enabled) async {
    _speechEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSpeechOnKey, enabled);
    } catch (_) {}
  }

  static Future<void> setSfxEnabled(bool enabled) async {
    _sfxEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSfxOnKey, enabled);
    } catch (_) {}
  }

  static void registerCharacterAudio(Map<String, String> eventLangToUrl) {
    _customEventAudio
      ..clear()
      ..addAll(eventLangToUrl);
  }

  static List<BrowserVoiceOption> availableVoices() {
    return getAvailableVoicesPlatform()
        .map(
          (m) => BrowserVoiceOption(
            name: (m['name'] as String?) ?? '',
            lang: (m['lang'] as String?) ?? '',
            isNatural: m['isNatural'] == true,
          ),
        )
        .where((v) => v.name.isNotEmpty)
        .toList();
  }

  static ({double rate, double pitch}) _tuningForStyle(MiloVoiceStyle style) {
    switch (style) {
      case MiloVoiceStyle.warmNatural:
        return (rate: 0.94, pitch: 1.06);
      case MiloVoiceStyle.gentleStory:
        return (rate: 0.88, pitch: 0.95);
      case MiloVoiceStyle.playful:
        return (rate: 0.98, pitch: 1.15);
      case MiloVoiceStyle.chimesOnly:
        return (rate: 0.94, pitch: 1.04);
    }
  }

  static void speak(String text, String languageCode) {
    if (!speechEnabled) return;
    final tuning = _tuningForStyle(_voiceStyle);
    speakTextPlatform(
      text,
      languageCode == 'hi' ? 'hi-IN' : 'en-US',
      rate: tuning.rate,
      pitch: tuning.pitch,
      preferredVoiceName: _preferredVoiceName,
    );
  }

  static void playReaction(String eventKey, String fallbackText, String languageCode) {
    final customUrl = _customEventAudio['${eventKey}_$languageCode'];
    if (customUrl != null && customUrl.isNotEmpty && speechEnabled) {
      playAudioUrlPlatform(customUrl);
      return;
    }
    speak(fallbackText, languageCode);
  }

  static void playAnimalSound(String soundKey, String fallbackPhrase, String languageCode) {
    if (_sfxEnabled) {
      playAnimalSoundPlatform(soundKey);
    }
    speak(fallbackPhrase, languageCode);
  }

  static void playSfx(MiloSfx sfx) {
    if (!_sfxEnabled) return;
    final key = switch (sfx) {
      MiloSfx.tap => 'tap',
      MiloSfx.wave => 'wave',
      MiloSfx.correct => 'correct',
      MiloSfx.tryAgain => 'try_again',
      MiloSfx.celebrate => 'celebrate',
    };
    playSfxPlatform(key);
  }
}
