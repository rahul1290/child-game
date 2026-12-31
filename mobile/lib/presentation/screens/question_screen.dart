import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../character/milo_controller.dart';
import '../../core/json_parsers.dart';
import '../../core/localization.dart';
import '../../core/voice_service.dart';
import '../../domain/models/app_models.dart';
import '../../features/games/presentation/widgets/answer_feedback.dart';
import '../../features/games/presentation/widgets/celebration_animation.dart';
import '../../features/games/presentation/widgets/character_widget.dart';
import '../../features/games/presentation/widgets/question_board.dart';
import '../../features/games/presentation/widgets/question_header.dart';
import '../../games/game_engine.dart';
import '../../renderers/renderer_factory.dart';
import '../state/app_state.dart';
import 'results_screen.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  final GameConfigModel? game;
  final int? subjectId;
  final String? titleOverride;
  final bool randomAllSubjects;
  final bool onlyInteractive;
  final String? interactionType;

  const QuestionScreen({
    super.key,
    this.game,
    this.subjectId,
    this.titleOverride,
    this.randomAllSubjects = false,
    this.onlyInteractive = false,
    this.interactionType,
  });

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen> {
  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int _score = 0;
  bool _loading = true;
  String? _loadError;
  bool _evaluating = false;

  // Per-question interaction & 3-state feedback tracking
  QuestionEvaluationResult? _currentResult;
  bool _isSolved = false;
  int _attemptsForCurrent = 0;
  final Set<String> _wrongKeys = {};
  String? _correctKey;
  String? _serverExplanation;
  final List<Map<String, dynamic>> _recordedAnswers = [];
  DateTime _questionStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    final session = ref.read(appSessionProvider);
    final api = ref.read(apiClientProvider);

    try {
      final subjParam = widget.subjectId != null ? '&subject_id=${widget.subjectId}' : '';
      final interactiveParam = widget.onlyInteractive ? '&is_interactive=1' : '';
      final typeParam = widget.interactionType != null ? '&interaction_type=${widget.interactionType}' : '';
      final randomParam = (widget.randomAllSubjects || (widget.subjectId == null && !widget.onlyInteractive))
          ? '&random=1&limit=5'
          : '&limit=15';
      final res = await api.get(
        '/mobile/play-questions?class_id=${session.selectedClassId}$subjParam$interactiveParam$typeParam&language=${session.languageCode}$randomParam&toddler_mode=1',
      );
      final rawList = (res['data'] as List?) ?? [];
      final fetched = rawList
          .map((e) => QuestionModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      final roundQuestions = (widget.randomAllSubjects || (widget.subjectId == null && !widget.onlyInteractive))
          ? fetched.take(5).toList()
          : fetched;

      if (mounted) {
        setState(() {
          _questions = roundQuestions;
          _loading = false;
          _questionStart = DateTime.now();
        });
        ref.read(miloControllerProvider.notifier).onQuestionStart();
        if (roundQuestions.isNotEmpty) {
          VoiceService.speak(roundQuestions.first.textFor(session.languageCode), session.languageCode);
        }
      }
    } catch (e) {
      // Offline SQLite fallback when offline
      try {
        final offline = await ref.read(localDatabaseProvider).getOfflineQuestions(
              classId: session.selectedClassId,
              subjectId: widget.subjectId,
            );
        if (offline.isNotEmpty && mounted) {
          setState(() {
            _questions = offline.take(5).toList();
            _loading = false;
            _questionStart = DateTime.now();
          });
          ref.read(miloControllerProvider.notifier).onQuestionStart();
          return;
        }
      } catch (_) {}

      if (mounted) {
        ref.read(miloControllerProvider.notifier).onIncorrectAnswer();
        setState(() {
          _loading = false;
          _loadError = e.toString();
        });
      }
    }
  }

  String? _extractSelectionKey(Map<String, dynamic> submittedAnswer) {
    if (submittedAnswer.containsKey('selected_option_key')) {
      return submittedAnswer['selected_option_key']?.toString();
    }
    if (submittedAnswer.containsKey('selected_choice_id')) {
      return submittedAnswer['selected_choice_id']?.toString();
    }
    if (submittedAnswer.containsKey('selected_value')) {
      return submittedAnswer['selected_value']?.toString();
    }
    return null;
  }

  void _replayQuestionVoice() {
    final session = ref.read(appSessionProvider);
    final q = _questions[_currentIndex];
    final text = q.textFor(session.languageCode);
    ref.read(miloControllerProvider.notifier).onQuestionStart(
          customEn: session.languageCode == 'en' ? text : null,
          customHi: session.languageCode == 'hi' ? text : null,
        );
    VoiceService.playSfx(MiloSfx.wave);
    VoiceService.speak(text, session.languageCode);
  }

  Future<void> _onAnswered(QuestionEvaluationResult localResult) async {
    if (_evaluating || _isSolved) return;
    final milo = ref.read(miloControllerProvider.notifier);
    milo.onAnswerSubmitted();
    setState(() => _evaluating = true);

    final q = _questions[_currentIndex];
    final session = ref.read(appSessionProvider);
    final elapsedMs = DateTime.now().difference(_questionStart).inMilliseconds;

    bool isCorrect = localResult.isCorrect;
    int pointsAwarded = localResult.pointsAwarded;
    String? explanation = q.explanationFor(session.languageCode);

    try {
      final evalRes = await ref.read(apiClientProvider).post('/mobile/evaluate-answer', {
        'question_id': q.id,
        'submitted_answer': localResult.submittedAnswer,
      });
      final data = evalRes['data'] as Map<String, dynamic>;
      isCorrect = parseJsonBool(data['is_correct'], false);
      pointsAwarded = parseJsonNullableInt(data['points_awarded']) ?? (isCorrect ? q.points : 0);
      final expMap = data['explanation'] as Map<String, dynamic>?;
      explanation = (expMap?[session.languageCode] as String?) ??
          (expMap?['en'] as String?) ??
          explanation;
    } catch (_) {
      // Offline / local fallback evaluation
    }

    final tappedKey = _extractSelectionKey(localResult.submittedAnswer);

    // Record first attempt for accurate session scoring
    if (_attemptsForCurrent == 0) {
      _recordedAnswers.add({
        'question_id': q.id,
        'question_version_id': q.questionVersionId,
        'submitted_answer': localResult.submittedAnswer,
        'time_spent_ms': elapsedMs,
        'answered_at': DateTime.now().toIso8601String(),
      });
      if (isCorrect) {
        _correctCount++;
        _score += pointsAwarded;
      }
    }

    _attemptsForCurrent++;

    if (isCorrect) {
      milo.onCorrectAnswer();
      VoiceService.playSfx(MiloSfx.correct);
      VoiceService.playReaction(
        'correct',
        ref.read(miloControllerProvider).messageFor(session.languageCode),
        session.languageCode,
      );
    } else {
      milo.onIncorrectAnswer();
      VoiceService.playSfx(MiloSfx.tryAgain);
      VoiceService.playReaction(
        'incorrect',
        ref.read(miloControllerProvider).messageFor(session.languageCode),
        session.languageCode,
      );
    }

    if (mounted) {
      setState(() {
        _evaluating = false;
        _serverExplanation = explanation;
        _isSolved = isCorrect;
        if (tappedKey != null) {
          if (isCorrect) {
            _correctKey = tappedKey;
          } else {
            _wrongKeys.add(tappedKey);
          }
        }
        _currentResult = QuestionEvaluationResult(
          isCorrect: isCorrect,
          submittedAnswer: localResult.submittedAnswer,
          pointsAwarded: pointsAwarded,
        );
      });
    }
  }

  Future<void> _next() async {
    if (_currentIndex + 1 < _questions.length) {
      final session = ref.read(appSessionProvider);
      final nextIndex = _currentIndex + 1;
      setState(() {
        _currentIndex = nextIndex;
        _currentResult = null;
        _isSolved = false;
        _attemptsForCurrent = 0;
        _wrongKeys.clear();
        _correctKey = null;
        _serverExplanation = null;
        _questionStart = DateTime.now();
      });
      ref.read(miloControllerProvider.notifier).onQuestionStart();
      VoiceService.speak(_questions[nextIndex].textFor(session.languageCode), session.languageCode);
      return;
    }

    final session = ref.read(appSessionProvider);
    final starsEarned = GameEngine.calculateStars(
      totalQuestions: _questions.length,
      correctCount: _correctCount,
    );
    final sessionUuid = const Uuid().v4();

    await ref.read(localDatabaseProvider).saveOfflineSessionAndProgress(
          sessionUuid: sessionUuid,
          studentProfileId: session.activeStudent?.id ?? 1,
          gameId: widget.game?.id ?? (session.games.isNotEmpty ? session.games.first.id : 1),
          classId: session.selectedClassId,
          subjectId: widget.subjectId ?? (_questions.isNotEmpty ? _questions.first.subjectId : null),
          languageCode: session.languageCode,
          totalQuestions: _questions.length,
          correctCount: _correctCount,
          score: _score,
          starsEarned: starsEarned,
          answers: _recordedAnswers,
        );

    await ref.read(appSessionProvider.notifier).addLocalStarsAndXp(starsEarned, _score);
    ref.read(miloControllerProvider.notifier).onLevelComplete(starsEarned);
    VoiceService.playSfx(MiloSfx.celebrate);
    VoiceService.playReaction(
      'level_complete',
      ref.read(miloControllerProvider).messageFor(session.languageCode),
      session.languageCode,
    );

    ref.read(syncRepositoryProvider).syncPendingOfflineSessions();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          totalQuestions: _questions.length,
          correctCount: _correctCount,
          score: _score,
          starsEarned: starsEarned,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);
    final headerTitle = widget.titleOverride ??
        widget.game?.localizedName(session.languageCode) ??
        strings.playNow;

    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFFBF0),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError != null || _questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFFBF0),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    QuestionHeader(
                      title: headerTitle,
                      currentNumber: 0,
                      totalQuestions: 0,
                      starBalance: session.activeStudent?.starsTotal ?? 0,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    CharacterWidget(languageCode: session.languageCode, size: 84),
                    const SizedBox(height: 16),
                    Text(
                      _loadError ?? 'No questions available for this selection yet.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadQuestions,
                      child: const Text('Retry'),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final hint = question.hintFor(session.languageCode);
    final starBalance = (session.activeStudent?.starsTotal ?? 0) + _correctCount;
    final canProceed = _isSolved || _attemptsForCurrent >= 2;
    final bgColor = _currentResult == null
        ? const Color(0xFFDCEFFE)
        : (_isSolved ? const Color(0xFFFEF0C7) : const Color(0xFFFFEDD5));

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        color: bgColor,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: QuestionHeader(
                      title: headerTitle,
                      currentNumber: _currentIndex + 1,
                      totalQuestions: _questions.length,
                      starBalance: starBalance,
                      showTitleChip: false,
                      showInlineProgress: true,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: ListView(
                        key: ValueKey('question_page_${question.id}_$_currentIndex'),
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                        children: [
                          QuestionBoard(
                            questionText: question.textFor(session.languageCode),
                            difficulty: question.difficulty,
                            hasHint: hint != null && hint.isNotEmpty,
                            onShowHint: hint != null && hint.isNotEmpty
                                ? () {
                                    VoiceService.playSfx(MiloSfx.wave);
                                    VoiceService.speak(hint, session.languageCode);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(hint)),
                                    );
                                  }
                                : null,
                            onReplayAudio: _replayQuestionVoice,
                          ),
                          const SizedBox(height: 18),
                          QuestionRendererFactory.build(
                            question: question,
                            languageCode: session.languageCode,
                            onAnswered: _onAnswered,
                            wrongOptionKeys: _wrongKeys,
                            correctOptionKey: _correctKey,
                          ),
                          if (_evaluating) ...[
                            const SizedBox(height: 14),
                            const Center(child: CircularProgressIndicator()),
                          ],
                          if (_isSolved) ...[
                            const SizedBox(height: 8),
                            CelebrationAnimation(active: _isSolved),
                          ],
                        ],
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _currentResult == null
                        ? Padding(
                            key: const ValueKey('milo_prompt_bar'),
                            padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                            child: CharacterWidget(
                              languageCode: session.languageCode,
                              size: 62,
                              onSpeakTap: _replayQuestionVoice,
                            ),
                          )
                        : Padding(
                            key: const ValueKey('milo_feedback_panel'),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                            child: AnswerFeedback(
                              isCorrect: _currentResult!.isCorrect,
                              languageCode: session.languageCode,
                              explanation: _serverExplanation,
                              hintText: hint,
                              canProceed: canProceed,
                              isLastQuestion: _currentIndex + 1 >= _questions.length,
                              onNext: _next,
                            ),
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
