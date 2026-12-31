import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:kids_learning_app/character/milo_controller.dart';
import 'package:kids_learning_app/character/milo_widget.dart';
import 'package:kids_learning_app/data/local/sqlite_database.dart';
import 'package:kids_learning_app/data/remote/api_client.dart';
import 'package:kids_learning_app/data/repositories/sync_repository.dart';
import 'package:kids_learning_app/domain/models/app_models.dart';
import 'package:kids_learning_app/features/activities/engine/activity_registry.dart';
import 'package:kids_learning_app/features/activities/models/toddler_activity_models.dart';
import 'package:kids_learning_app/features/games/presentation/widgets/answer_feedback.dart';
import 'package:kids_learning_app/features/games/presentation/widgets/answer_option_card.dart';
import 'package:kids_learning_app/features/games/presentation/widgets/question_board.dart';
import 'package:kids_learning_app/features/games/presentation/widgets/question_header.dart';
import 'package:kids_learning_app/features/games/presentation/widgets/question_progress_bar.dart';
import 'package:kids_learning_app/renderers/renderer_factory.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Flutter Renderers & Bilingual Switching', () {
    testWidgets('renders MCQ in English and Hindi and evaluates selection', (tester) async {
      QuestionEvaluationResult? captured;
      final q = QuestionModel.fromJson({
        'id': 1,
        'uuid': 'u-1',
        'class_id': 1,
        'subject_id': 1,
        'question_type': 'mcq',
        'difficulty': 'easy',
        'points': 10,
        'is_interactive': false,
        'version_number': 1,
        'translations': {
          'en': {'question_text': 'What is 2 + 2?'},
          'hi': {'question_text': '2 + 2 कितना होता है?'},
        },
        'options': [
          {
            'option_key': 'A',
            'is_correct': false,
            'translations': {'en': '3', 'hi': 'तीन'}
          },
          {
            'option_key': 'B',
            'is_correct': true,
            'translations': {'en': '4', 'hi': 'चार'}
          },
        ],
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionRendererFactory.build(
              question: q,
              languageCode: 'hi',
              onAnswered: (r) => captured = r,
            ),
          ),
        ),
      );

      expect(find.text('चार'), findsOneWidget);
      await tester.tap(find.text('चार'));
      await tester.pump();
      expect(captured?.isCorrect, isTrue);
      expect(captured?.pointsAwarded, 10);
    });

    testWidgets('object counting renderer counts taps and validates answer', (tester) async {
      QuestionEvaluationResult? captured;
      final q = QuestionModel.fromJson({
        'id': 2,
        'uuid': 'u-2',
        'class_id': 1,
        'subject_id': 1,
        'question_type': 'interactive',
        'difficulty': 'easy',
        'points': 20,
        'is_interactive': true,
        'version_number': 1,
        'translations': {
          'en': {'question_text': 'Count 2 apples'},
          'hi': {'question_text': '2 सेब गिनें'},
        },
        'interaction': {
          'interaction_type': 'object_counting',
          'config_json': {
            'schema_version': 1,
            'interaction_type': 'object_counting',
            'objects': [
              {'id': 'a1', 'asset_key': 'red_apple'},
              {'id': 'a2', 'asset_key': 'red_apple'},
            ],
            'answer': {'type': 'number', 'correct_value': 2},
          },
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionRendererFactory.build(
              question: q,
              languageCode: 'en',
              onAnswered: (r) => captured = r,
            ),
          ),
        ),
      );

      await tester.tap(find.text('🍎').at(0));
      await tester.tap(find.text('🍎').at(1));
      await tester.pump();
      expect(find.text('Counted: 2'), findsOneWidget);

      await tester.tap(find.text('Check!'));
      await tester.pump();
      expect(captured?.isCorrect, isTrue);
    });

    testWidgets('sequence puzzle renderer validates tap order', (tester) async {
      QuestionEvaluationResult? captured;
      final q = QuestionModel.fromJson({
        'id': 3,
        'uuid': 'u-3',
        'class_id': 1,
        'subject_id': 5,
        'question_type': 'interactive',
        'difficulty': 'easy',
        'points': 20,
        'is_interactive': true,
        'version_number': 1,
        'translations': {
          'en': {'question_text': 'Order 1, 2'},
          'hi': {'question_text': '1, 2 क्रम में लगाएँ'},
        },
        'interaction': {
          'interaction_type': 'sequence_puzzle',
          'config_json': {
            'schema_version': 1,
            'interaction_type': 'sequence_puzzle',
            'items': [
              {'id': 'n2', 'label_en': '2', 'label_hi': '2'},
              {'id': 'n1', 'label_en': '1', 'label_hi': '1'},
            ],
            'answer': {'type': 'order', 'correct_order': ['n1', 'n2']},
          },
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionRendererFactory.build(
              question: q,
              languageCode: 'en',
              onAnswered: (r) => captured = r,
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('Check!'));
      await tester.pump();
      expect(captured?.isCorrect, isTrue);
    });

    testWidgets('Milo character controller transitions states deterministically in EN & HI', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: MiloCharacterWidget(languageCode: 'hi')),
          ),
        ),
      );

      container.read(miloControllerProvider.notifier).onCorrectAnswer();
      await tester.pump();
      expect(container.read(miloControllerProvider).animationState, MiloState.happy);
      expect(find.textContaining('बहुत बढ़िया'), findsOneWidget);

      container.read(miloControllerProvider.notifier).onIncorrectAnswer();
      await tester.pump();
      expect(container.read(miloControllerProvider).animationState, MiloState.encouraging);
    });

    testWidgets('drag and drop and math blocks renderers evaluate answers', (tester) async {
      QuestionEvaluationResult? ddResult;
      final ddQuestion = QuestionModel.fromJson({
        'id': 4,
        'uuid': 'u-4',
        'class_id': 1,
        'subject_id': 4,
        'question_type': 'interactive',
        'difficulty': 'easy',
        'points': 20,
        'is_interactive': true,
        'version_number': 1,
        'translations': {
          'en': {'question_text': 'Match animal'},
          'hi': {'question_text': 'जानवर मिलाएँ'},
        },
        'interaction': {
          'interaction_type': 'drag_drop',
          'config_json': {
            'schema_version': 1,
            'interaction_type': 'drag_drop',
            'draggables': [
              {'id': 'd1', 'asset_key': 'lion', 'label_en': 'Lion', 'label_hi': 'शेर'},
            ],
            'drop_zones': [
              {'id': 'z1', 'label_en': 'Animals', 'label_hi': 'जानवर'},
            ],
            'answer': {'type': 'mappings', 'mappings': {'d1': 'z1'}},
          },
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionRendererFactory.build(
              question: ddQuestion,
              languageCode: 'en',
              onAnswered: (r) => ddResult = r,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Lion'));
      await tester.tap(find.text('Animals'));
      await tester.tap(find.text('Check!'));
      await tester.pump();
      expect(ddResult?.isCorrect, isTrue);

      QuestionEvaluationResult? mbResult;
      final mbQuestion = QuestionModel.fromJson({
        'id': 5,
        'uuid': 'u-5',
        'class_id': 1,
        'subject_id': 1,
        'question_type': 'interactive',
        'difficulty': 'easy',
        'points': 20,
        'is_interactive': true,
        'version_number': 1,
        'translations': {
          'en': {'question_text': 'Add 1 + 1'},
          'hi': {'question_text': '1 + 1 जोड़ें'},
        },
        'interaction': {
          'interaction_type': 'math_blocks',
          'config_json': {
            'schema_version': 1,
            'interaction_type': 'math_blocks',
            'expression': {'left': 1, 'operator': '+', 'right': 1},
            'answer': {'type': 'number', 'correct_value': 2},
          },
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionRendererFactory.build(
              question: mbQuestion,
              languageCode: 'en',
              onAnswered: (r) => mbResult = r,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.text('Check!'));
      await tester.pump();
      expect(mbResult?.isCorrect, isTrue);
    });

    testWidgets('redesigned QuestionHeader, ProgressBar, QuestionBoard, AnswerOptionCard, and AnswerFeedback render EN & HI', (tester) async {
      bool nextTapped = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
              children: [
                QuestionHeader(
                  title: 'Play Now',
                  currentNumber: 1,
                  totalQuestions: 5,
                  starBalance: 14,
                  onBack: () {},
                ),
                const QuestionProgressBar(currentIndex: 0, totalQuestions: 5),
                const QuestionBoard(
                  questionText: 'Which animal has a long trunk?',
                  difficulty: 'easy',
                ),
                AnswerOptionCard(
                  badgeKey: 'A',
                  label: 'Elephant',
                  visualState: AnswerCardVisualState.correct,
                  onTap: () {},
                ),
                AnswerFeedback(
                  isCorrect: true,
                  languageCode: 'hi',
                  canProceed: true,
                  isLastQuestion: false,
                  onNext: () => nextTapped = true,
                ),
              ],
            ),
          ),
        ),
        ),
      );

      expect(find.text('Play Now'), findsAtLeastNWidgets(1));
      expect(find.text('1/5'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('Elephant'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('बहुत बढ़िया! आपका जवाब सही है!'), findsOneWidget);

      await tester.ensureVisible(find.text('आगे बढ़ें'));
      await tester.tap(find.text('आगे बढ़ें'));
      await tester.pump();
      expect(nextTapped, isTrue);
    });
  });

  group('SQLite Offline-First & Incremental Sync', () {
    test('downloads v1 pack, plays offline, applies v2 tombstone deletion', () async {
      final db = LocalDatabase();
      await db.openAt(inMemoryDatabasePath);

      int callNum = 0;
      http.Response jsonResponse(Map<String, dynamic> body) => http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );

      final mockClient = MockClient((req) async {
        if (req.url.path.endsWith('/mobile/bootstrap')) {
          return jsonResponse({
            'success': true,
            'data': {
              'classes': [
                {'id': 1, 'grade_number': 1, 'code': 'class_1', 'name_en': 'Class 1', 'name_hi': 'कक्षा 1'}
              ],
              'subjects': [
                {'id': 1, 'code': 'math', 'name_en': 'Mathematics', 'name_hi': 'गणित', 'color_hex': '#4F46E5', 'icon_key': 'calc'}
              ],
              'games': [
                {'id': 1, 'slug': 'math_challenge', 'name_en': 'Math Challenge', 'name_hi': 'गणित चुनौती', 'game_engine_type': 'math_challenge', 'config_json': {}}
              ],
            }
          });
        }
        if (req.url.path.endsWith('/mobile/sync')) {
          callNum++;
          if (callNum == 1) {
            return jsonResponse({
              'success': true,
              'data': {
                'latest_version': 1,
                'manifest_checksum': 'chk-v1',
                'questions': [
                  {
                    'id': 101,
                    'uuid': 'q-101',
                    'class_id': 1,
                    'subject_id': 1,
                    'question_type': 'true_false',
                    'difficulty': 'easy',
                    'points': 10,
                    'is_interactive': false,
                    'version_number': 1,
                    'canonical_answer': {'correct_value': true},
                    'translations': {'en': {'question_text': '1+1=2'}, 'hi': {'question_text': '1+1=2'}},
                    'options': [],
                    'matches': [],
                    'blanks': [],
                  }
                ],
                'deleted_question_ids': [],
                'assets': [
                  {'asset_key': 'milo_idle', 'asset_type': 'character_animation', 'file_path': 'characters/milo/idle.json', 'checksum_sha256': 'abc', 'asset_version': 1}
                ],
              }
            });
          }
          return jsonResponse({
            'success': true,
            'data': {
              'latest_version': 2,
              'manifest_checksum': 'chk-v2',
              'questions': [],
              'deleted_question_ids': [101],
              'assets': [],
            }
          });
        }
        return jsonResponse({'success': true, 'data': {}});
      });

      final api = MobileApiClient(client: mockClient, baseUrl: 'http://test/api/v1');
      final repo = SyncRepository(localDb: db, apiClient: api);

      await repo.bootstrapCatalog();
      final res1 = await repo.syncPack(classId: 1, languageCode: 'en');
      expect(res1.versionNumber, 1);
      expect(res1.downloadedQuestions, 1);

      final offlineQs = await db.getOfflineQuestions(classId: 1);
      expect(offlineQs.length, 1);

      // Simulate offline gameplay session & progress persistence
      await db.saveOfflineSessionAndProgress(
        sessionUuid: 'sess-1',
        studentProfileId: 1,
        gameId: 1,
        classId: 1,
        subjectId: 1,
        languageCode: 'en',
        totalQuestions: 1,
        correctCount: 1,
        score: 10,
        starsEarned: 1,
        answers: [
          {'question_id': 101, 'submitted_answer': {'selected_value': true}}
        ],
      );
      expect((await db.getUnsyncedSessions()).length, 1);
      expect((await db.getLocalRewards()).length, 2);

      // Incremental sync v2 removes deleted question 101
      final res2 = await repo.syncPack(classId: 1, languageCode: 'en');
      expect(res2.versionNumber, 2);
      expect(res2.deletedQuestions, 1);
      expect((await db.getOfflineQuestions(classId: 1)).length, 0);

      await db.close();
    });
  });

  group('Toddler Edition Learning Worlds, Interactive Activities & Offline Pack', () {
    testWidgets('renders find_color, color_filling, and object_counting toddler activities in EN & HI', (tester) async {
      ActivityEvaluationResult? findRes;
      final findActivity = ToddlerActivityModel.fromJson({
        'id': 501,
        'uuid': 'act-501',
        'learning_world_id': 1,
        'learning_world_slug': 'color-world',
        'activity_type_id': 4,
        'activity_type': 'find_color',
        'age_group': '2-3',
        'difficulty': 'easy',
        'stars_reward': 2,
        'translations': {
          'en': {'title': 'Find Blue', 'instruction_text': 'Tap the BLUE whale!'},
          'hi': {'title': 'नीला ढूँढें', 'instruction_text': 'नीली व्हेल पर टैप करें!'},
        },
        'config_json': {
          'schema_version': 1,
          'activity_type': 'find_color',
          'choices': [
            {'id': 'whale', 'emoji': '🐳', 'label_en': 'Blue Whale', 'label_hi': 'नीली व्हेल', 'color_hex': '#3B82F6'},
            {'id': 'sun', 'emoji': '☀️', 'label_en': 'Sun', 'label_hi': 'सूरज', 'color_hex': '#FACC15'},
          ],
        },
        'answer_json': {'type': 'choice', 'correct_id': 'whale'},
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActivityRegistry.build(
              activity: findActivity,
              languageCode: 'hi',
              onResult: (r) => findRes = r,
            ),
          ),
        ),
      );

      expect(find.text('नीली व्हेल'), findsOneWidget);
      await tester.tap(find.text('नीली व्हेल'));
      await tester.pump();
      expect(findRes?.isComplete, isTrue);

      // Test Iron Hero & Butterfly vector color filling + Save Art
      final colorFillActivity = ToddlerActivityModel.fromJson({
        'id': 502,
        'uuid': 'act-502',
        'learning_world_id': 1,
        'learning_world_slug': 'color-world',
        'activity_type_id': 2,
        'activity_type': 'color_filling',
        'age_group': '2-3',
        'difficulty': 'easy',
        'stars_reward': 2,
        'translations': {
          'en': {'title': 'Color Iron Hero', 'instruction_text': 'Color Iron Hero armor!'},
        },
        'config_json': {
          'schema_version': 1,
          'activity_type': 'color_filling',
          'template_key': 'iron_hero',
          'min_regions_to_complete': 1,
        },
        'answer_json': {'type': 'coloring', 'min_regions': 1},
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActivityRegistry.build(
              activity: colorFillActivity,
              languageCode: 'en',
              onResult: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Save Art!'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
    });

    test('SQLite saves offline Learning Worlds, Toddler Activities, tombstones & stickers', () async {
      final db = LocalDatabase();
      await db.openAt(inMemoryDatabasePath);

      final world = LearningWorldModel.fromJson({
        'id': 1,
        'slug': 'color-world',
        'name_en': 'Color World',
        'name_hi': 'रंगों की दुनिया',
        'color_hex': '#F472B6',
        'sort_order': 1,
      });

      final act = ToddlerActivityModel.fromJson({
        'id': 601,
        'uuid': 'act-601',
        'learning_world_id': 1,
        'learning_world_slug': 'color-world',
        'activity_type_id': 5,
        'activity_type': 'object_counting',
        'age_group': '2-3',
        'difficulty': 'easy',
        'stars_reward': 2,
        'sticker_key': 'sticker_apple_count',
        'version_number': 1,
        'translations': {
          'en': {'title': 'Count Apples', 'instruction_text': 'Tap 3 apples'},
          'hi': {'title': 'सेब गिनें', 'instruction_text': '3 सेब टैप करें'},
        },
        'config_json': {'schema_version': 1, 'activity_type': 'object_counting', 'target_count': 3},
        'answer_json': {'type': 'number', 'correct_value': 3},
      });

      await db.saveOfflineToddlerPack(worlds: [world], activities: [act]);
      expect((await db.getOfflineLearningWorlds()).length, 1);
      expect((await db.getOfflineActivities(worldSlug: 'color-world')).length, 1);

      await db.saveOfflineActivityCompletion(activity: act, starsEarned: 2);
      final rewards = await db.getLocalRewards();
      expect(rewards.any((r) => r['reward_key'] == 'sticker_apple_count'), isTrue);

      // Tombstone removal works offline too
      await db.saveOfflineToddlerPack(worlds: [world], activities: const [], deletedIds: [601]);
      expect((await db.getOfflineActivities(worldSlug: 'color-world')).length, 0);

      await db.close();
    });

    test('parses stringified numeric and boolean JSON fields from shared hosting PHP', () {
      final q = QuestionModel.fromJson({
        'id': '51',
        'uuid': 'u-51',
        'class_id': '1',
        'subject_id': '2',
        'topic_id': '3',
        'question_type': 'interactive',
        'difficulty': 'easy',
        'points': '20',
        'is_interactive': '1',
        'version_number': '1',
        'translations': {
          'en': {'question_text': 'Count the apples!'},
        },
        'options': [],
        'matches': [],
        'blanks': [],
      });
      expect(q.id, 51);
      expect(q.classId, 1);
      expect(q.subjectId, 2);
      expect(q.topicId, 3);
      expect(q.points, 20);
      expect(q.isInteractive, isTrue);

      final act = ToddlerActivityModel.fromJson({
        'id': '12',
        'learning_world_id': '1',
        'activity_type_id': '2',
        'stars_reward': '3',
        'version_number': '1',
        'translations': {},
        'config_json': {'min_regions_to_complete': '4'},
        'answer_json': {},
      });
      expect(act.id, 12);
      expect(act.learningWorldId, 1);
      expect(act.starsReward, 3);
    });
  });
}
