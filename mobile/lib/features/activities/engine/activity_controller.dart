import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/voice_service.dart';
import '../models/toddler_activity_models.dart';

class ActivitySessionUiState {
  final ToddlerActivityModel? currentActivity;
  final int attempts;
  final bool completed;
  final String? feedbackMessage;
  final int earnedStars;

  const ActivitySessionUiState({
    this.currentActivity,
    this.attempts = 0,
    this.completed = false,
    this.feedbackMessage,
    this.earnedStars = 0,
  });

  ActivitySessionUiState copyWith({
    ToddlerActivityModel? currentActivity,
    int? attempts,
    bool? completed,
    String? feedbackMessage,
    int? earnedStars,
  }) {
    return ActivitySessionUiState(
      currentActivity: currentActivity ?? this.currentActivity,
      attempts: attempts ?? this.attempts,
      completed: completed ?? this.completed,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      earnedStars: earnedStars ?? this.earnedStars,
    );
  }
}

class ActivitySessionController extends StateNotifier<ActivitySessionUiState> {
  ActivitySessionController() : super(const ActivitySessionUiState());

  void startActivity(ToddlerActivityModel activity, String languageCode) {
    state = ActivitySessionUiState(
      currentActivity: activity,
      attempts: 0,
      completed: false,
      feedbackMessage: null,
      earnedStars: 0,
    );
    VoiceService.playSfx(MiloSfx.wave);
    VoiceService.speak(activity.instructionFor(languageCode), languageCode);
  }

  void recordGentleRetry(String languageCode, {String? customMessage}) {
    VoiceService.playSfx(MiloSfx.tryAgain);
    final msg = customMessage ??
        (languageCode == 'hi'
            ? 'कोई बात नहीं! फिर से कोशिश करें!'
            : 'Nice try! Let us try one more time!');
    state = state.copyWith(
      attempts: state.attempts + 1,
      completed: false,
      feedbackMessage: msg,
    );
    VoiceService.speak(msg, languageCode);
  }

  void markCompleted(ToddlerActivityModel activity, String languageCode) {
    VoiceService.playSfx(MiloSfx.celebrate);
    final msg = activity.feedbackFor(languageCode);
    state = state.copyWith(
      attempts: state.attempts + 1,
      completed: true,
      feedbackMessage: msg,
      earnedStars: activity.starsReward,
    );
    VoiceService.speak(msg, languageCode);
  }
}

final activitySessionControllerProvider =
    StateNotifierProvider<ActivitySessionController, ActivitySessionUiState>(
  (ref) => ActivitySessionController(),
);
