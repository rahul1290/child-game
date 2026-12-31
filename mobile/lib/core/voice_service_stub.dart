void initVoicePlatform() {}

List<Map<String, Object>> getAvailableVoicesPlatform() => const [];

void speakTextPlatform(
  String text,
  String locale, {
  double rate = 0.94,
  double pitch = 1.06,
  String? preferredVoiceName,
}) {}

void playAudioUrlPlatform(String url) {}

void playAnimalSoundPlatform(String soundKey) {}

void playSfxPlatform(String sfxName) {}
