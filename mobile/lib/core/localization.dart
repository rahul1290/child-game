class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isHindi => lang == 'hi';

  String get appTitle => isHindi ? 'माइलो बाल संसार' : 'Kids Learning Adventure';
  String get welcomeMilo =>
      isHindi ? 'नमस्ते प्यारे दोस्त! मैं माइलो हूँ!' : 'Hi little friend! I am Milo!';
  String get chooseLanguage => isHindi ? 'भाषा चुनें' : 'Choose Language';
  String get chooseClass => isHindi ? 'आयु स्तर' : 'Age Level';
  String get chooseSubject => isHindi ? 'खेल दुनिया' : 'Play Worlds';
  String get chooseGame => isHindi ? 'खेल चुनें' : 'Pick a Game';
  String get playNow => isHindi ? 'चलो खेलें!' : 'Play Now';
  String get checkAnswer => isHindi ? 'जाँच करें' : 'Check!';
  String get hint => isHindi ? 'संकेत' : 'Hint';
  String get nextQuestion => isHindi ? 'आगे बढ़ें' : 'Next!';
  String get finishRound => isHindi ? 'तारे देखें!' : 'See Stars!';
  String get rewards => isHindi ? 'मेरे तारे' : 'My Rewards';
  String get progress => isHindi ? 'मेरी प्रगति' : 'My Growth';
  String get settings => isHindi ? 'सेटिंग्स' : 'Settings';
  String get offlineStatus => isHindi ? 'ऑफ़लाइन स्थिति' : 'Offline Pack';
  String get syncNow => isHindi ? 'अभी सिंक करें' : 'Sync';
  String get playOfflineReady =>
      isHindi ? 'खेलने के लिए तैयार!' : 'Ready to Play!';
  String get stars => isHindi ? 'तारे' : 'Stars';
  String get score => isHindi ? 'अंक' : 'Points';
  String get wellDone => isHindi ? 'बहुत बढ़िया!' : 'Yay! Great Job!';
  String get tryAgain => isHindi ? 'फिर से कोशिश करें!' : 'Let us try again!';
  String get playAgain => isHindi ? 'फिर खेलें' : 'Play Again';
  String get backHome => isHindi ? 'होम जाएँ' : 'Back Home';
  String get parentSetupTitle =>
      isHindi ? 'अभिभावक सेटअप' : 'Parent Setup';
  String get studentProfilesTitle =>
      isHindi ? 'कौन खेल रहा है?' : 'Who is Playing?';

  String ageLevelLabel(int gradeNumber) {
    switch (gradeNumber) {
      case 1:
        return isHindi ? 'नन्हे कदम (2–3)' : 'Ages 2–3';
      case 2:
        return isHindi ? 'नर्सरी (3–4)' : 'Ages 3–4';
      case 3:
        return isHindi ? 'एल.के.जी. (4–5)' : 'Ages 4–5';
      default:
        return isHindi ? 'यू.के.जी. (5–6)' : 'Ages 5–6';
    }
  }
}
