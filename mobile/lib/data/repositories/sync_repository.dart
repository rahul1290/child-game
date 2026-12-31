import 'dart:convert';
import '../../core/json_parsers.dart';
import '../../core/voice_service.dart';
import '../../domain/models/app_models.dart';
import '../../features/activities/models/toddler_activity_models.dart';
import '../local/sqlite_database.dart';
import '../remote/api_client.dart';

class SyncResult {
  final int versionNumber;
  final int downloadedQuestions;
  final int deletedQuestions;
  final int assetsCount;
  final bool offlineFallbackUsed;

  const SyncResult({
    required this.versionNumber,
    required this.downloadedQuestions,
    required this.deletedQuestions,
    required this.assetsCount,
    this.offlineFallbackUsed = false,
  });
}

class SyncRepository {
  final LocalDatabase localDb;
  final MobileApiClient apiClient;

  SyncRepository({required this.localDb, required this.apiClient});

  Future<void> bootstrapCatalog() async {
    final res = await apiClient.get('/mobile/bootstrap');
    final data = res['data'] as Map<String, dynamic>;

    final classes = ((data['classes'] as List?) ?? [])
        .map((e) => SchoolClassModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final subjects = ((data['subjects'] as List?) ?? [])
        .map((e) => SubjectModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final games = ((data['games'] as List?) ?? [])
        .map((e) => GameConfigModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    await localDb.saveBootstrapCatalog(
      classes: classes,
      subjects: subjects,
      games: games,
    );

    _registerCharacterAudioFromList((data['characters'] as List?) ?? []);
  }

  Future<void> refreshCharacterAudio() async {
    try {
      final res = await apiClient.get('/characters');
      _registerCharacterAudioFromList((res['data'] as List?) ?? []);
    } catch (_) {}
  }

  void _registerCharacterAudioFromList(List<dynamic> characters) {
    final hostBase = apiClient.baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
    final map = <String, String>{};
    for (final rawChar in characters) {
      if (rawChar is! Map) continue;
      final msgs = (rawChar['messages'] as List?) ?? [];
      for (final rawMsg in msgs) {
        if (rawMsg is! Map) continue;
        final eventKey = rawMsg['event_key']?.toString();
        final lang = rawMsg['language_code']?.toString();
        final audioPath = rawMsg['audio_path']?.toString();
        if (eventKey != null &&
            lang != null &&
            audioPath != null &&
            audioPath.trim().isNotEmpty) {
          final fullUrl = audioPath.startsWith('http')
              ? audioPath
              : '$hostBase/storage/${audioPath.replaceFirst(RegExp(r'^/+'), '')}';
          map['${eventKey}_$lang'] = fullUrl;
        }
      }
    }
    if (map.isNotEmpty) {
      VoiceService.registerCharacterAudio(map);
    }
  }

  Future<List<LearningWorldModel>> fetchLearningWorlds({String? ageGroup}) async {
    try {
      final ageParam = (ageGroup != null && ageGroup.isNotEmpty) ? '?age_group=$ageGroup' : '';
      final res = await apiClient.get('/mobile/learning-worlds$ageParam');
      final worlds = ((res['data'] as List?) ?? [])
          .map((e) => LearningWorldModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final existingActs = await localDb.getOfflineActivities();
      await localDb.saveOfflineToddlerPack(worlds: worlds, activities: existingActs);
      return worlds;
    } catch (_) {
      return localDb.getOfflineLearningWorlds();
    }
  }

  Future<List<ToddlerActivityModel>> fetchActivitiesForWorld({
    required String worldSlug,
    String? ageGroup,
  }) async {
    try {
      final ageParam = (ageGroup != null && ageGroup.isNotEmpty) ? '&age_group=$ageGroup' : '';
      final res = await apiClient.get('/mobile/activities?world=$worldSlug$ageParam');
      final activities = ((res['data'] as List?) ?? [])
          .map((e) => ToddlerActivityModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final existingWorlds = await localDb.getOfflineLearningWorlds();
      await localDb.saveOfflineToddlerPack(worlds: existingWorlds, activities: activities);
      return activities;
    } catch (_) {
      return localDb.getOfflineActivities(worldSlug: worldSlug, ageGroup: ageGroup);
    }
  }

  Future<void> syncToddlerPack({String? ageGroup, String languageCode = 'en'}) async {
    try {
      final since = await localDb.getLastSyncedVersion();
      final ageParam = (ageGroup != null && ageGroup.isNotEmpty) ? '&age_group=$ageGroup' : '';
      final res = await apiClient.get('/mobile/activities/sync?since_version=$since$ageParam&language=$languageCode');
      final data = Map<String, dynamic>.from(res['data'] as Map);
      final worlds = ((data['learning_worlds'] as List?) ?? [])
          .map((e) => LearningWorldModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final activities = ((data['activities'] as List?) ?? [])
          .map((e) => ToddlerActivityModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final deleted = ((data['deleted_activity_ids'] as List?) ?? [])
          .map((e) => parseJsonInt(e))
          .toList();
      await localDb.saveOfflineToddlerPack(
        worlds: worlds,
        activities: activities,
        deletedIds: deleted,
      );
    } catch (_) {}
  }

  /// Performs incremental sync with retry, checksum verification, transactional SQLite apply,
  /// deleted tombstone cleanup, and acknowledgement.
  Future<SyncResult> syncPack({
    required int classId,
    required String languageCode,
    String deviceIdentifier = 'flutter-android',
    void Function(double progress, String status)? onProgress,
    int maxRetries = 2,
  }) async {
    int attempt = 0;
    while (true) {
      try {
        onProgress?.call(0.15, 'Checking latest release...');
        final sinceVersion = await localDb.getLastSyncedVersion();

        final res = await apiClient.get(
          '/mobile/sync?since_version=$sinceVersion&class_id=$classId&language=$languageCode&device_identifier=$deviceIdentifier',
        );
        final data = res['data'] as Map<String, dynamic>;
        final latestVersion = parseJsonNullableInt(data['latest_version']) ?? sinceVersion;
        final manifestChecksum = data['manifest_checksum'] as String?;

        onProgress?.call(0.55, 'Applying questions & assets...');
        final questions = ((data['questions'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final deletedIds = ((data['deleted_question_ids'] as List?) ?? [])
            .map((e) => parseJsonInt(e))
            .toList();
        final assets = ((data['assets'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        await localDb.applySyncPackage(
          latestVersion: latestVersion,
          manifestChecksum: manifestChecksum,
          questions: questions,
          deletedQuestionIds: deletedIds,
          assets: assets,
          classId: classId,
          languageCode: languageCode,
        );

        if (latestVersion > 0 && apiClient.token != null) {
          onProgress?.call(0.85, 'Acknowledging sync...');
          await apiClient.post('/mobile/sync/acknowledge', {
            'version_number': latestVersion,
            'class_id': classId,
            'language_code': languageCode,
            'device_identifier': deviceIdentifier,
          });
        }

        await syncPendingOfflineSessions();

        onProgress?.call(1.0, 'Ready for offline play!');
        return SyncResult(
          versionNumber: latestVersion,
          downloadedQuestions: questions.length,
          deletedQuestions: deletedIds.length,
          assetsCount: assets.length,
        );
      } catch (e) {
        attempt++;
        if (attempt > maxRetries) {
          final currentVersion = await localDb.getLastSyncedVersion();
          if (currentVersion > 0) {
            return SyncResult(
              versionNumber: currentVersion,
              downloadedQuestions: 0,
              deletedQuestions: 0,
              assetsCount: 0,
              offlineFallbackUsed: true,
            );
          }
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
      }
    }
  }

  Future<int> syncPendingOfflineSessions() async {
    if (apiClient.token == null) return 0;
    final unsynced = await localDb.getUnsyncedSessions();
    int syncedCount = 0;

    for (final row in unsynced) {
      try {
        final sessionRes = await apiClient.post('/mobile/sessions', {
          'session_uuid': row['session_uuid'],
          'student_profile_id': row['student_profile_id'],
          'game_id': row['game_id'],
          'class_id': row['class_id'],
          'subject_id': row['subject_id'],
          'language_code': row['language_code'],
          'mode': 'offline',
          'total_questions': row['total_questions'],
          'started_at': row['created_at'],
        });
        final sessionId = (sessionRes['data'] as Map<String, dynamic>)['id'];
        final answers = (jsonDecode(row['answers_json'] as String) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        if (answers.isNotEmpty) {
          await apiClient.post('/mobile/sessions/$sessionId/answers', {
            'answers': answers,
          });
        }
        await localDb.markSessionSynced(row['session_uuid'] as String);
        syncedCount++;
      } catch (_) {
        // Keep queued for next online sync
      }
    }
    return syncedCount;
  }
}
