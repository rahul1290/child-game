import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

FlutterTts? _tts;
AudioPlayer? _sfxPlayer;
AudioPlayer? _urlPlayer;

bool _initialized = false;
Future<void>? _initFuture;
final List<Map<String, String>> _rawVoices = [];
final List<Map<String, Object>> _formattedVoices = [];
final Map<String, Uint8List> _wavCache = {};

Future<void> _ensureInitialized() {
  if (_initialized) return Future.value();
  return _initFuture ??= _doInit();
}

Future<void> _doInit() async {
  try {
    final tts = _tts ??= FlutterTts();
    await tts.setVolume(1.0);
    await tts.awaitSpeakCompletion(false);
    try {
      await tts.setSharedInstance(true);
    } catch (_) {}

    // Configure SFX player so short chimes never steal audio focus from Milo TTS.
    try {
      final sfx = _sfxPlayer ??= AudioPlayer();
      await sfx.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
      await sfx.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}

    _urlPlayer ??= AudioPlayer();
    await _loadVoices();
  } catch (_) {}
  _initialized = true;
}

bool _isNaturalVoiceName(String name) {
  final lower = name.toLowerCase();
  return lower.contains('natural') ||
      lower.contains('neural') ||
      lower.contains('network') ||
      lower.contains('wavenet') ||
      lower.contains('google') ||
      lower.contains('siri') ||
      lower.contains('enhanced');
}

Future<void> _loadVoices() async {
  try {
    final tts = _tts;
    if (tts == null) return;
    final raw = await tts.getVoices;
    if (raw is! List) return;
    _rawVoices.clear();
    _formattedVoices.clear();

    for (final entry in raw) {
      if (entry is! Map) continue;
      final name = entry['name']?.toString() ?? '';
      final locale = entry['locale']?.toString() ?? '';
      if (name.isEmpty || locale.isEmpty) continue;

      final lowerLoc = locale.toLowerCase();
      final lowerName = name.toLowerCase();
      if (lowerLoc.startsWith('en') ||
          lowerLoc.startsWith('hi') ||
          lowerName.contains('hindi')) {
        _rawVoices.add({'name': name, 'locale': locale});
        _formattedVoices.add({
          'name': name,
          'lang': locale,
          'isNatural': _isNaturalVoiceName(name),
        });
      }
    }

    _formattedVoices.sort((a, b) {
      final natA = a['isNatural'] == true ? 0 : 1;
      final natB = b['isNatural'] == true ? 0 : 1;
      if (natA != natB) return natA.compareTo(natB);
      return (a['name'] as String).compareTo(b['name'] as String);
    });
  } catch (_) {}
}

void initVoicePlatform() {
  unawaited(_ensureInitialized());
}

List<Map<String, Object>> getAvailableVoicesPlatform() {
  return List<Map<String, Object>>.unmodifiable(_formattedVoices);
}

void speakTextPlatform(
  String text,
  String locale, {
  double rate = 0.94,
  double pitch = 1.06,
  String? preferredVoiceName,
}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return;
  unawaited(_speakAsync(trimmed, locale, rate, pitch, preferredVoiceName));
}

Future<void> _speakAsync(
  String text,
  String locale,
  double rate,
  double pitch,
  String? preferredVoiceName,
) async {
  try {
    await _ensureInitialized();
    if (_rawVoices.isEmpty) {
      await _loadVoices();
    }

    try {
      await _urlPlayer?.stop();
    } catch (_) {}
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {}

    // Pick preferred voice if available, else match Hindi/English locale.
    Map<String, String>? chosen;
    if (preferredVoiceName != null && preferredVoiceName.isNotEmpty) {
      for (final v in _rawVoices) {
        if (v['name'] == preferredVoiceName) {
          chosen = v;
          break;
        }
      }
    }

    final isHindi = locale.toLowerCase().startsWith('hi');
    if (chosen == null && _rawVoices.isNotEmpty) {
      final preferredLocs = isHindi ? ['hi-in', 'hi_in', 'hi'] : ['en-in', 'en_in', 'en-us', 'en_us', 'en'];
      for (final pref in preferredLocs) {
        for (final v in _rawVoices) {
          final vLoc = v['locale']!.toLowerCase();
          if (vLoc == pref || vLoc.startsWith(pref)) {
            if (!v['name']!.toLowerCase().contains('network')) {
              chosen = v;
              break;
            }
            chosen ??= v;
          }
        }
        if (chosen != null) break;
      }
    }

    if (chosen != null) {
      try {
        await tts.setVoice({'name': chosen['name']!, 'locale': chosen['locale']!});
      } catch (_) {
        await tts.setLanguage(locale);
      }
    } else {
      await tts.setLanguage(locale);
    }

    // Android flutter_tts uses 0.5 as normal ~1.0x rate (vs 1.0 on Web Speech API).
    final ttsRate = (rate * 0.52).clamp(0.36, 0.72);
    await tts.setSpeechRate(ttsRate);
    await tts.setPitch(pitch.clamp(0.75, 1.35));
    await tts.setVolume(1.0);
    await tts.speak(text);
  } catch (_) {}
}

void playAudioUrlPlatform(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return;
  unawaited(_playUrlAsync(trimmed));
}

Future<void> _playUrlAsync(String url) async {
  try {
    await _ensureInitialized();
    try {
      await _tts?.stop();
    } catch (_) {}
    final player = _urlPlayer ??= AudioPlayer();
    await player.stop();
    await player.setVolume(1.0);
    await player.play(UrlSource(url));
  } catch (_) {}
}

void playSfxPlatform(String sfxName) {
  unawaited(_playWavKeyAsync('sfx_$sfxName'));
}

void playAnimalSoundPlatform(String soundKey) {
  unawaited(_playWavKeyAsync('animal_${soundKey.toLowerCase()}'));
}

Future<void> _playWavKeyAsync(String cacheKey) async {
  try {
    await _ensureInitialized();
    final player = _sfxPlayer;
    if (player == null) return;
    final bytes = _wavCache.putIfAbsent(cacheKey, () => _buildWavForKey(cacheKey));
    await player.stop();
    await player.setVolume(0.85);
    await player.play(BytesSource(bytes));
  } catch (_) {}
}

class _ToneSpec {
  final double startSec;
  final double durationSec;
  final double startFreq;
  final double endFreq;
  final double peakGain;

  const _ToneSpec(
    this.startSec,
    this.durationSec,
    this.startFreq,
    this.endFreq, {
    this.peakGain = 0.25,
  });
}

Uint8List _buildWavForKey(String cacheKey) {
  final List<_ToneSpec> tones;
  switch (cacheKey) {
    case 'sfx_tap':
      tones = const [_ToneSpec(0.0, 0.085, 523.25, 783.99, peakGain: 0.26)];
      break;
    case 'sfx_wave':
      tones = const [
        _ToneSpec(0.0, 0.095, 659.25, 783.99, peakGain: 0.26),
        _ToneSpec(0.09, 0.14, 783.99, 1046.50, peakGain: 0.28),
      ];
      break;
    case 'sfx_correct':
      tones = const [
        _ToneSpec(0.0, 0.16, 523.25, 523.25, peakGain: 0.28),
        _ToneSpec(0.075, 0.16, 659.25, 659.25, peakGain: 0.28),
        _ToneSpec(0.15, 0.18, 783.99, 783.99, peakGain: 0.30),
        _ToneSpec(0.225, 0.32, 1046.50, 1046.50, peakGain: 0.32),
      ];
      break;
    case 'sfx_try_again':
      tones = const [
        _ToneSpec(0.0, 0.13, 392.00, 349.23, peakGain: 0.22),
        _ToneSpec(0.12, 0.18, 349.23, 329.63, peakGain: 0.20),
      ];
      break;
    case 'sfx_celebrate':
      tones = const [
        _ToneSpec(0.0, 0.14, 523.25, 523.25, peakGain: 0.28),
        _ToneSpec(0.08, 0.14, 659.25, 659.25, peakGain: 0.28),
        _ToneSpec(0.16, 0.15, 783.99, 783.99, peakGain: 0.30),
        _ToneSpec(0.24, 0.16, 880.00, 880.00, peakGain: 0.30),
        _ToneSpec(0.33, 0.40, 1046.50, 1046.50, peakGain: 0.34),
      ];
      break;
    case 'animal_cow':
      tones = const [
        _ToneSpec(0.0, 0.50, 175.0, 140.0, peakGain: 0.35),
        _ToneSpec(0.34, 0.42, 155.0, 125.0, peakGain: 0.28),
      ];
      break;
    case 'animal_lion':
      tones = const [
        _ToneSpec(0.0, 0.48, 130.0, 92.0, peakGain: 0.38),
        _ToneSpec(0.15, 0.42, 145.0, 98.0, peakGain: 0.32),
      ];
      break;
    case 'animal_bird':
    case 'animal_duck':
      tones = const [
        _ToneSpec(0.0, 0.10, 980.0, 1280.0, peakGain: 0.28),
        _ToneSpec(0.13, 0.11, 1046.0, 1360.0, peakGain: 0.28),
        _ToneSpec(0.28, 0.12, 1174.0, 1480.0, peakGain: 0.26),
      ];
      break;
    default:
      tones = const [
        _ToneSpec(0.0, 0.16, 440.0, 620.0, peakGain: 0.28),
        _ToneSpec(0.18, 0.18, 560.0, 420.0, peakGain: 0.26),
      ];
      break;
  }
  return _synthesizeWav(tones);
}

Uint8List _synthesizeWav(List<_ToneSpec> tones, {int sampleRate = 22050}) {
  double totalSec = 0.05;
  for (final t in tones) {
    final end = t.startSec + t.durationSec;
    if (end > totalSec) totalSec = end;
  }
  final numSamples = (totalSec * sampleRate).ceil() + 128;
  final mix = Float64List(numSamples);

  for (final tone in tones) {
    final startIdx = (tone.startSec * sampleRate).floor();
    final lenSamples = (tone.durationSec * sampleRate).floor();
    if (lenSamples <= 0) continue;

    final attackSamples = math.max(1, (0.008 * sampleRate).floor());
    double phase = 0.0;
    double overPhase = 0.0;

    for (int i = 0; i < lenSamples; i++) {
      final outIdx = startIdx + i;
      if (outIdx >= numSamples) break;
      final progress = i / lenSamples;
      final freq = tone.startFreq + (tone.endFreq - tone.startFreq) * progress;
      phase += 2.0 * math.pi * freq / sampleRate;
      overPhase += 2.0 * math.pi * (freq * 2.0) / sampleRate;

      final attackEnv = i < attackSamples ? (i / attackSamples) : 1.0;
      final decayEnv = math.exp(-3.4 * progress) * (1.0 - progress * 0.25);
      final env = attackEnv * decayEnv;

      final sample = (math.sin(phase) + 0.22 * math.sin(overPhase)) * tone.peakGain * env;
      mix[outIdx] += sample;
    }
  }

  final dataBytes = numSamples * 2;
  final buffer = ByteData(44 + dataBytes);

  // RIFF header
  buffer.setUint32(0, 0x52494646, Endian.big); // "RIFF"
  buffer.setUint32(4, 36 + dataBytes, Endian.little);
  buffer.setUint32(8, 0x57415645, Endian.big); // "WAVE"
  buffer.setUint32(12, 0x666d7420, Endian.big); // "fmt "
  buffer.setUint32(16, 16, Endian.little); // PCM chunk size
  buffer.setUint16(20, 1, Endian.little); // PCM format
  buffer.setUint16(22, 1, Endian.little); // mono
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, sampleRate * 2, Endian.little); // byte rate
  buffer.setUint16(32, 2, Endian.little); // block align
  buffer.setUint16(34, 16, Endian.little); // bits per sample
  buffer.setUint32(36, 0x64617461, Endian.big); // "data"
  buffer.setUint32(40, dataBytes, Endian.little);

  for (int i = 0; i < numSamples; i++) {
    final clamped = mix[i].clamp(-0.95, 0.95);
    buffer.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
  }

  return buffer.buffer.asUint8List();
}
