import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../character/milo_controller.dart';
import '../../../core/voice_service.dart';
import '../../../presentation/state/app_state.dart';
import '../engine/activity_controller.dart';
import '../engine/activity_registry.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_header.dart';
import '../widgets/activity_instruction.dart';
import '../widgets/character_widget.dart';
import '../widgets/reward_animation.dart';

class ActivityPlayerScreen extends ConsumerStatefulWidget {
  final LearningWorldModel world;
  final List<ToddlerActivityModel> activities;
  final int initialIndex;

  const ActivityPlayerScreen({
    super.key,
    required this.world,
    required this.activities,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<ActivityPlayerScreen> createState() => _ActivityPlayerScreenState();
}

class _ActivityPlayerScreenState extends ConsumerState<ActivityPlayerScreen> {
  late int _index;
  DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.activities.length - 1);
    Future.microtask(_startCurrent);
  }

  void _startCurrent() {
    final act = widget.activities[_index];
    final lang = ref.read(appSessionProvider).languageCode;
    _startedAt = DateTime.now();
    ref.read(miloControllerProvider.notifier).onQuestionStart(
          customEn: act.instructionFor('en'),
          customHi: act.instructionFor('hi'),
        );
    ref.read(activitySessionControllerProvider.notifier).startActivity(act, lang);
  }

  Future<void> _onActivityResult(ActivityEvaluationResult result) async {
    final act = widget.activities[_index];
    final lang = ref.read(appSessionProvider).languageCode;

    if (result.isComplete) {
      ref.read(miloControllerProvider.notifier).onCorrectAnswer();
      ref.read(activitySessionControllerProvider.notifier).markCompleted(act, lang);

      // Persist offline completion + sticker immediately and attempt non-blocking sync
      final stars = act.starsReward > 0 ? act.starsReward : 2;
      await ref.read(localDatabaseProvider).saveOfflineActivityCompletion(
            activity: act,
            starsEarned: stars,
          );
      await ref.read(appSessionProvider.notifier).addLocalStarsAndXp(stars, stars * 10);

      try {
        await ref.read(apiClientProvider).post('/mobile/activities/sessions', {
          'session_uuid': const Uuid().v4(),
          'student_profile_id': ref.read(appSessionProvider).activeStudent?.id ?? 1,
          'activity_id': act.id,
          'age_group': act.ageGroup,
          'language_code': lang,
          'stars_earned': stars,
          'duration_ms': DateTime.now().difference(_startedAt).inMilliseconds,
          'completed_payload_json': result.savedState,
        });
      } catch (_) {
        // Offline play always continues smoothly
      }
    } else if (result.isGentleRetry) {
      ref.read(miloControllerProvider.notifier).onIncorrectAnswer();
      final msg = lang == 'hi' ? result.feedbackHi : result.feedbackEn;
      ref.read(activitySessionControllerProvider.notifier).recordGentleRetry(
            lang,
            customMessage: msg,
          );
    }
  }

  void _nextActivity() {
    VoiceService.playSfx(MiloSfx.tap);
    if (_index + 1 < widget.activities.length) {
      setState(() => _index++);
      _startCurrent();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final uiState = ref.watch(activitySessionControllerProvider);
    final lang = session.languageCode;
    final isHi = lang == 'hi';
    final act = widget.activities[_index];
    final hint = act.hintFor(lang);

    final bgColor = uiState.completed ? const Color(0xFFFEF0C7) : const Color(0xFFDCEFFE);

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        color: bgColor,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: ActivityHeader(
                      title: act.titleFor(lang),
                      currentStep: _index + 1,
                      totalSteps: widget.activities.length,
                      starBalance: session.activeStudent?.starsTotal ?? 0,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      children: [
                        ActivityInstruction(
                          instruction: act.instructionFor(lang),
                          onReplayAudio: () {
                            VoiceService.playSfx(MiloSfx.wave);
                            VoiceService.speak(act.instructionFor(lang), lang);
                          },
                          onHintTap: hint != null && hint.isNotEmpty
                              ? () {
                                  VoiceService.playSfx(MiloSfx.wave);
                                  VoiceService.speak(hint, lang);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hint)));
                                }
                              : null,
                        ),
                        const SizedBox(height: 14),
                        ActivityRegistry.build(
                          activity: act,
                          languageCode: lang,
                          onResult: _onActivityResult,
                        ),
                        const SizedBox(height: 14),
                        ActivityRewardAnimation(
                          visible: uiState.completed,
                          starsEarned: uiState.earnedStars,
                          message: uiState.feedbackMessage ?? act.feedbackFor(lang),
                          nextLabel: _index + 1 < widget.activities.length
                              ? (isHi ? 'अगला खेल →' : 'Next Activity →')
                              : (isHi ? 'सभी खेल पूरे हुए! 🌟' : 'All Done! Back to World 🌟'),
                          onNext: _nextActivity,
                        ),
                      ],
                    ),
                  ),
                  if (!uiState.completed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: ActivityCharacterWidget(
                        languageCode: lang,
                        message: uiState.feedbackMessage ??
                            (isHi ? 'चलो साथ में खेलते हैं!' : 'Tap and play with Milo!'),
                        onTap: () {
                          VoiceService.playSfx(MiloSfx.wave);
                          VoiceService.speak(act.instructionFor(lang), lang);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
