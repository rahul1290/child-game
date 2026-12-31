import 'dart:js_interop';

@JS('speechSynthesis')
external _SpeechSynthesis? get _speechSynthesis;

@JS('AudioContext')
external JSObject? get _audioContextGlobal;

@JS('webkitAudioContext')
external JSObject? get _webkitAudioContextGlobal;

@JS('AudioContext')
extension type _AudioContext._(JSObject _) implements JSObject {
  external factory _AudioContext();
  external double get currentTime;
  external String get state;
  external void resume();
  external _AudioNode get destination;
  external _OscillatorNode createOscillator();
  external _GainNode createGain();
}

@JS('webkitAudioContext')
extension type _WebkitAudioContext._(JSObject _) implements JSObject {
  external factory _WebkitAudioContext();
}

@JS('Audio')
extension type _HtmlAudio._(JSObject _) implements JSObject {
  external factory _HtmlAudio([String src]);
  external set currentTime(double value);
  external void play();
  external void pause();
}

extension type _AudioParam._(JSObject _) implements JSObject {
  external void setValueAtTime(double value, double startTime);
  external void exponentialRampToValueAtTime(double value, double endTime);
  external void linearRampToValueAtTime(double value, double endTime);
}

extension type _AudioNode._(JSObject _) implements JSObject {
  external void connect(_AudioNode destination);
}

extension type _OscillatorNode._(JSObject _) implements _AudioNode {
  external set type(String value);
  external _AudioParam get frequency;
  external void start([double when]);
  external void stop([double when]);
}

extension type _GainNode._(JSObject _) implements _AudioNode {
  external _AudioParam get gain;
}

extension type _SpeechSynthesisVoice._(JSObject _) implements JSObject {
  external String get name;
  external String get lang;
}

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set lang(String value);
  external set rate(double value);
  external set pitch(double value);
  external set volume(double value);
  external set voice(_SpeechSynthesisVoice? value);
}

extension type _SpeechSynthesis._(JSObject _) implements JSObject {
  external void cancel();
  external void speak(_Utterance utterance);
  external JSArray<_SpeechSynthesisVoice> getVoices();
}

_AudioContext? _cachedCtx;
_HtmlAudio? _activeAudio;

void initVoicePlatform() {
  try {
    _speechSynthesis?.getVoices();
  } catch (_) {}
}

_AudioContext? _ensureAudioContext() {
  try {
    if (_cachedCtx == null) {
      if (_audioContextGlobal != null) {
        _cachedCtx = _AudioContext();
      } else if (_webkitAudioContextGlobal != null) {
        _cachedCtx = _AudioContext._(_WebkitAudioContext());
      }
    }
    final ctx = _cachedCtx;
    if (ctx != null && ctx.state == 'suspended') {
      ctx.resume();
    }
    return ctx;
  } catch (_) {
    return null;
  }
}

/// Plays a cozy, warm toy-marimba note (fundamental sine + soft octave bell).
void _playMarimbaNote(
  _AudioContext ctx,
  double startTime,
  double freqStart,
  double freqEnd,
  double durationSec, {
  double peakGain = 0.13,
}) {
  // Fundamental warm tone
  final osc = ctx.createOscillator();
  final gain = ctx.createGain();
  osc.type = 'sine';
  osc.frequency.setValueAtTime(freqStart, startTime);
  if ((freqEnd - freqStart).abs() > 0.5) {
    osc.frequency.exponentialRampToValueAtTime(freqEnd, startTime + durationSec);
  }
  gain.gain.setValueAtTime(0.0001, startTime);
  gain.gain.linearRampToValueAtTime(peakGain, startTime + 0.012);
  gain.gain.exponentialRampToValueAtTime(0.0001, startTime + durationSec);
  osc.connect(gain);
  gain.connect(ctx.destination);
  osc.start(startTime);
  osc.stop(startTime + durationSec + 0.03);

  // Subtle soft octave shimmer for toy xylophone warmth
  final overtone = ctx.createOscillator();
  final overGain = ctx.createGain();
  overtone.type = 'sine';
  overtone.frequency.setValueAtTime(freqStart * 2.0, startTime);
  overGain.gain.setValueAtTime(0.0001, startTime);
  overGain.gain.linearRampToValueAtTime(peakGain * 0.22, startTime + 0.010);
  overGain.gain.exponentialRampToValueAtTime(0.0001, startTime + durationSec * 0.55);
  overtone.connect(overGain);
  overGain.connect(ctx.destination);
  overtone.start(startTime);
  overtone.stop(startTime + durationSec * 0.6);
}

void playSfxPlatform(String sfxName) {
  try {
    final ctx = _ensureAudioContext();
    if (ctx == null) return;
    final now = ctx.currentTime;

    switch (sfxName) {
      case 'tap':
        // Soft wooden marimba bubble pop
        _playMarimbaNote(ctx, now, 523.25, 783.99, 0.085, peakGain: 0.11);
        break;
      case 'wave':
        // Gentle friendly owl hoot-chirp (G5 -> C6)
        _playMarimbaNote(ctx, now, 659.25, 783.99, 0.095, peakGain: 0.11);
        _playMarimbaNote(ctx, now + 0.09, 783.99, 1046.50, 0.14, peakGain: 0.12);
        break;
      case 'correct':
        // Warm xylophone sparkle chord: C5 -> E5 -> G5 -> C6
        _playMarimbaNote(ctx, now, 523.25, 523.25, 0.16, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.075, 659.25, 659.25, 0.16, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.15, 783.99, 783.99, 0.18, peakGain: 0.14);
        _playMarimbaNote(ctx, now + 0.225, 1046.50, 1046.50, 0.32, peakGain: 0.15);
        break;
      case 'try_again':
        // Warm, soft woodblock double-tap (non-punishing)
        _playMarimbaNote(ctx, now, 392.00, 349.23, 0.13, peakGain: 0.09);
        _playMarimbaNote(ctx, now + 0.12, 349.23, 329.63, 0.18, peakGain: 0.08);
        break;
      case 'celebrate':
        // Joyful marimba celebration arpeggio + C6 shimmer
        _playMarimbaNote(ctx, now, 523.25, 523.25, 0.14, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.08, 659.25, 659.25, 0.14, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.16, 783.99, 783.99, 0.15, peakGain: 0.14);
        _playMarimbaNote(ctx, now + 0.24, 880.00, 880.00, 0.16, peakGain: 0.14);
        _playMarimbaNote(ctx, now + 0.33, 1046.50, 1046.50, 0.42, peakGain: 0.16);
        _playMarimbaNote(ctx, now + 0.35, 1318.51, 1318.51, 0.38, peakGain: 0.09);
        break;
    }
  } catch (_) {}
}

void playAnimalSoundPlatform(String soundKey) {
  try {
    final ctx = _ensureAudioContext();
    if (ctx == null) return;
    final now = ctx.currentTime;
    switch (soundKey.toLowerCase()) {
      case 'cow':
        // Low warm descending moo
        _playMarimbaNote(ctx, now, 175.0, 140.0, 0.55, peakGain: 0.16);
        _playMarimbaNote(ctx, now + 0.35, 155.0, 125.0, 0.45, peakGain: 0.12);
        break;
      case 'lion':
        // Deep rumble roar
        _playMarimbaNote(ctx, now, 130.0, 92.0, 0.50, peakGain: 0.18);
        _playMarimbaNote(ctx, now + 0.15, 145.0, 98.0, 0.45, peakGain: 0.15);
        break;
      case 'bird':
      case 'duck':
        // Cheerful high chirps
        _playMarimbaNote(ctx, now, 980.0, 1280.0, 0.10, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.13, 1046.0, 1360.0, 0.11, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.28, 1174.0, 1480.0, 0.12, peakGain: 0.12);
        break;
      default:
        // Friendly playful meow / bark bounce
        _playMarimbaNote(ctx, now, 440.0, 620.0, 0.16, peakGain: 0.13);
        _playMarimbaNote(ctx, now + 0.18, 560.0, 420.0, 0.18, peakGain: 0.12);
        break;
    }
  } catch (_) {}
}

void playAudioUrlPlatform(String url) {
  try {
    _speechSynthesis?.cancel();
    _activeAudio?.pause();
    final audio = _HtmlAudio(url);
    audio.currentTime = 0;
    audio.play();
    _activeAudio = audio;
  } catch (_) {}
}

bool _isNaturalVoiceName(String name) {
  final lower = name.toLowerCase();
  return lower.contains('natural') ||
      lower.contains('online') ||
      lower.contains('neural') ||
      lower.contains('google');
}

List<Map<String, Object>> getAvailableVoicesPlatform() {
  try {
    final synth = _speechSynthesis;
    if (synth == null) return const [];
    final voices = synth.getVoices().toDart;
    final items = <Map<String, Object>>[];
    for (final v in voices) {
      final lang = v.lang.toLowerCase();
      final name = v.name;
      if (lang.startsWith('en') || lang.startsWith('hi') || name.toLowerCase().contains('hindi')) {
        items.add({
          'name': name,
          'lang': v.lang,
          'isNatural': _isNaturalVoiceName(name),
        });
      }
    }
    items.sort((a, b) {
      final natA = a['isNatural'] == true ? 0 : 1;
      final natB = b['isNatural'] == true ? 0 : 1;
      if (natA != natB) return natA.compareTo(natB);
      return (a['name'] as String).compareTo(b['name'] as String);
    });
    return items;
  } catch (_) {
    return const [];
  }
}

_SpeechSynthesisVoice? _pickWarmVoice(
  _SpeechSynthesis synth,
  String targetLocale,
  String? preferredVoiceName,
) {
  final voices = synth.getVoices().toDart;
  if (voices.isEmpty) return null;

  if (preferredVoiceName != null && preferredVoiceName.isNotEmpty) {
    for (final v in voices) {
      if (v.name == preferredVoiceName) return v;
    }
  }

  final isHindi = targetLocale.toLowerCase().startsWith('hi');
  final langPrefix = isHindi ? 'hi' : 'en';
  final exactTarget = targetLocale.toLowerCase();

  _SpeechSynthesisVoice? bestVoice;
  var bestScore = -9999;

  for (final v in voices) {
    final vLang = v.lang.toLowerCase();
    final vName = v.name.toLowerCase();
    if (!vLang.startsWith(langPrefix) && !(isHindi && vName.contains('hindi'))) {
      continue;
    }

    var score = 0;
    if (vLang == exactTarget) {
      score += 12;
    } else if (vLang == 'en-in' || vLang == 'en-gb') {
      score += 8;
    } else {
      score += 4;
    }

    if (vName.contains('online') || vName.contains('natural') || vName.contains('neural')) {
      score += 42;
    }
    if (vName.contains('google')) score += 36;
    const warmKeywords = [
      'swara',
      'aria',
      'jenny',
      'emma',
      'neerja',
      'heera',
      'kalpana',
      'zira',
      'samantha',
      'female',
      'हिन्दी',
    ];
    for (final kw in warmKeywords) {
      if (vName.contains(kw)) {
        score += 16;
        break;
      }
    }
    const flatMaleKeywords = ['david', 'mark', 'george', 'hemant', 'ravi'];
    for (final kw in flatMaleKeywords) {
      if (vName.contains(kw)) {
        score -= 22;
        break;
      }
    }

    if (score > bestScore) {
      bestScore = score;
      bestVoice = v;
    }
  }

  return bestVoice;
}

void speakTextPlatform(
  String text,
  String locale, {
  double rate = 0.94,
  double pitch = 1.06,
  String? preferredVoiceName,
}) {
  try {
    final synth = _speechSynthesis;
    if (synth == null || text.trim().isEmpty) return;
    _activeAudio?.pause();
    synth.cancel();
    final utterance = _Utterance(text);
    utterance.lang = locale;
    final bestVoice = _pickWarmVoice(synth, locale, preferredVoiceName);
    if (bestVoice != null) {
      utterance.voice = bestVoice;
    }
    utterance.rate = rate;
    utterance.pitch = pitch;
    utterance.volume = 1.0;
    synth.speak(utterance);
  } catch (_) {}
}
