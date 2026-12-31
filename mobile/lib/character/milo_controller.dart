import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MiloState {
  idle,
  wave,
  talking,
  thinking,
  happy,
  encouraging,
  celebrating,
}

class MiloUiState {
  final MiloState animationState;
  final String messageEn;
  final String messageHi;

  const MiloUiState({
    required this.animationState,
    required this.messageEn,
    required this.messageHi,
  });

  String messageFor(String lang) => lang == 'hi' ? messageHi : messageEn;
}

class MiloController extends StateNotifier<MiloUiState> {
  MiloController()
      : super(const MiloUiState(
          animationState: MiloState.wave,
          messageEn: 'Hi friend! I am Milo! Ready to learn and play?',
          messageHi: 'नमस्ते दोस्त! मैं माइलो हूँ! सीखने और खेलने के लिए तैयार?',
        ));

  void onAppOpen() {
    state = const MiloUiState(
      animationState: MiloState.wave,
      messageEn: 'Hi friend! I am Milo! Let us explore together!',
      messageHi: 'नमस्ते दोस्त! मैं माइलो हूँ! आइए साथ में सीखें!',
    );
  }

  void onQuestionStart({String? customEn, String? customHi}) {
    state = MiloUiState(
      animationState: MiloState.talking,
      messageEn: customEn ?? 'Listen, then tap one!',
      messageHi: customHi ?? 'ध्यान से सुनें और चुनें!',
    );
  }

  void onAnswerSubmitted() {
    state = const MiloUiState(
      animationState: MiloState.thinking,
      messageEn: 'Hmm... checking your answer!',
      messageHi: 'हम्म... आपका उत्तर जाँच रहे हैं!',
    );
  }

  void onCorrectAnswer() {
    state = const MiloUiState(
      animationState: MiloState.happy,
      messageEn: 'Fantastic! You got it right!',
      messageHi: 'बहुत बढ़िया! आपका जवाब सही है!',
    );
  }

  void onIncorrectAnswer() {
    state = const MiloUiState(
      animationState: MiloState.encouraging,
      messageEn: 'Good try! Let us think again.',
      messageHi: 'कोई बात नहीं! एक बार फिर कोशिश करें।',
    );
  }

  void onLevelComplete(int starsEarned) {
    state = MiloUiState(
      animationState: MiloState.celebrating,
      messageEn: 'Amazing! You earned $starsEarned star(s)!',
      messageHi: 'शानदार! आपने $starsEarned तारे जीते!',
    );
  }

  void setIdle() {
    state = const MiloUiState(
      animationState: MiloState.idle,
      messageEn: 'Tap a game to begin!',
      messageHi: 'शुरू करने के लिए कोई खेल चुनें!',
    );
  }
}

final miloControllerProvider = StateNotifierProvider<MiloController, MiloUiState>(
  (ref) => MiloController(),
);
