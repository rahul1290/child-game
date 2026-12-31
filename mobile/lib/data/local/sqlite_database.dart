import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../domain/models/app_models.dart';
import '../../features/activities/models/toddler_activity_models.dart';

class LocalDatabase {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    return openAt(p.join(dbPath, 'kids_learning_offline.db'));
  }

  Future<Database> openAt(String path) async {
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE classes (
            id INTEGER PRIMARY KEY,
            grade_number INTEGER NOT NULL,
            code TEXT NOT NULL,
            name_en TEXT NOT NULL,
            name_hi TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE subjects (
            id INTEGER PRIMARY KEY,
            code TEXT NOT NULL,
            name_en TEXT NOT NULL,
            name_hi TEXT NOT NULL,
            color_hex TEXT NOT NULL,
            icon_key TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE games (
            id INTEGER PRIMARY KEY,
            slug TEXT NOT NULL,
            name_en TEXT NOT NULL,
            name_hi TEXT NOT NULL,
            description_en TEXT NOT NULL,
            description_hi TEXT NOT NULL,
            game_engine_type TEXT NOT NULL,
            config_json TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE questions (
            id INTEGER PRIMARY KEY,
            uuid TEXT NOT NULL,
            class_id INTEGER NOT NULL,
            subject_id INTEGER NOT NULL,
            topic_id INTEGER,
            question_type TEXT NOT NULL,
            difficulty TEXT NOT NULL,
            points INTEGER NOT NULL,
            is_interactive INTEGER NOT NULL,
            version_number INTEGER NOT NULL,
            payload_checksum TEXT,
            snapshot_json TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_questions_class_subject ON questions (class_id, subject_id)',
        );

        await db.execute('''
          CREATE TABLE asset_manifest (
            asset_key TEXT PRIMARY KEY,
            asset_type TEXT NOT NULL,
            file_path TEXT NOT NULL,
            local_path TEXT,
            checksum_sha256 TEXT NOT NULL,
            asset_version INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE sync_state (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            last_release_version INTEGER NOT NULL DEFAULT 0,
            manifest_checksum TEXT,
            class_id INTEGER,
            language_code TEXT,
            last_synced_at TEXT
          )
        ''');
        await db.insert('sync_state', {'id': 1, 'last_release_version': 0});

        await db.execute('''
          CREATE TABLE offline_sessions (
            session_uuid TEXT PRIMARY KEY,
            student_profile_id INTEGER NOT NULL,
            game_id INTEGER NOT NULL,
            class_id INTEGER NOT NULL,
            subject_id INTEGER,
            language_code TEXT NOT NULL,
            total_questions INTEGER NOT NULL,
            correct_count INTEGER NOT NULL,
            score INTEGER NOT NULL,
            stars_earned INTEGER NOT NULL,
            answers_json TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE student_progress_local (
            subject_id INTEGER PRIMARY KEY,
            questions_attempted INTEGER NOT NULL DEFAULT 0,
            questions_correct INTEGER NOT NULL DEFAULT 0,
            total_stars INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE student_rewards_local (
            reward_key TEXT PRIMARY KEY,
            title_en TEXT NOT NULL,
            title_hi TEXT NOT NULL,
            badge_icon TEXT NOT NULL,
            earned_at TEXT NOT NULL
          )
        ''');

        await _createActivityTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createActivityTables(db);
        }
      },
    );
    return _db!;
  }

  Future<void> _createActivityTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS learning_worlds_local (
        id INTEGER PRIMARY KEY,
        slug TEXT NOT NULL,
        name_en TEXT NOT NULL,
        name_hi TEXT NOT NULL,
        description_en TEXT NOT NULL,
        description_hi TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        published_activities_count INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS toddler_activities_local (
        id INTEGER PRIMARY KEY,
        uuid TEXT NOT NULL,
        learning_world_id INTEGER NOT NULL,
        learning_world_slug TEXT NOT NULL,
        activity_type TEXT NOT NULL,
        age_group TEXT NOT NULL,
        version_number INTEGER NOT NULL,
        snapshot_json TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS toddler_progress_local (
        activity_id INTEGER PRIMARY KEY,
        completions_count INTEGER NOT NULL DEFAULT 0,
        stars_earned INTEGER NOT NULL DEFAULT 0,
        last_played_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // --- Web localStorage fallback helpers (when running on Flutter Web) ---
  Future<Map<String, dynamic>> _readWebStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('klp_web_store');
    if (raw == null) {
      return {
        'classes': <dynamic>[],
        'subjects': <dynamic>[],
        'games': <dynamic>[],
        'questions': <String, dynamic>{},
        'sessions': <String, dynamic>{},
        'progress': <String, dynamic>{},
        'rewards': <String, dynamic>{},
        'sync_state': {'last_release_version': 0},
      };
    }
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _writeWebStore(Map<String, dynamic> store) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('klp_web_store', jsonEncode(store));
  }

  Future<int> getLastSyncedVersion() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return ((store['sync_state'] as Map?)?['last_release_version'] as num?)?.toInt() ?? 0;
    }
    final db = await database;
    final rows = await db.query('sync_state', where: 'id = 1');
    if (rows.isEmpty) return 0;
    return (rows.first['last_release_version'] as num?)?.toInt() ?? 0;
  }

  Future<void> saveBootstrapCatalog({
    required List<SchoolClassModel> classes,
    required List<SubjectModel> subjects,
    required List<GameConfigModel> games,
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      store['classes'] = classes.map((c) => c.toMap()).toList();
      store['subjects'] = subjects.map((s) => s.toMap()).toList();
      store['games'] = games
          .map((g) => {
                'id': g.id,
                'slug': g.slug,
                'name_en': g.nameEn,
                'name_hi': g.nameHi,
                'description_en': g.descriptionEn,
                'description_hi': g.descriptionHi,
                'game_engine_type': g.gameEngineType,
                'config_json': g.configJson,
              })
          .toList();
      await _writeWebStore(store);
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      for (final c in classes) {
        await txn.insert('classes', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final s in subjects) {
        await txn.insert('subjects', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final g in games) {
        await txn.insert(
          'games',
          {
            'id': g.id,
            'slug': g.slug,
            'name_en': g.nameEn,
            'name_hi': g.nameHi,
            'description_en': g.descriptionEn,
            'description_hi': g.descriptionHi,
            'game_engine_type': g.gameEngineType,
            'config_json': jsonEncode(g.configJson),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Atomically applies incremental sync updates, deleted tombstones, asset manifest, and sync version.
  Future<void> applySyncPackage({
    required int latestVersion,
    required String? manifestChecksum,
    required List<Map<String, dynamic>> questions,
    required List<int> deletedQuestionIds,
    required List<Map<String, dynamic>> assets,
    int? classId,
    String? languageCode,
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final qMap = Map<String, dynamic>.from((store['questions'] as Map?) ?? {});
      for (final dId in deletedQuestionIds) {
        qMap.remove('$dId');
      }
      for (final q in questions) {
        qMap['${q['id']}'] = q;
      }
      store['questions'] = qMap;
      store['sync_state'] = {
        'last_release_version': latestVersion,
        'manifest_checksum': manifestChecksum,
        'class_id': classId,
        'language_code': languageCode,
        'last_synced_at': DateTime.now().toIso8601String(),
      };
      await _writeWebStore(store);
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      for (final deletedId in deletedQuestionIds) {
        await txn.delete('questions', where: 'id = ?', whereArgs: [deletedId]);
      }

      for (final q in questions) {
        await txn.insert(
          'questions',
          {
            'id': (q['id'] as num).toInt(),
            'uuid': (q['uuid'] as String?) ?? '',
            'class_id': (q['class_id'] as num).toInt(),
            'subject_id': (q['subject_id'] as num).toInt(),
            'topic_id': (q['topic_id'] as num?)?.toInt(),
            'question_type': q['question_type'] as String,
            'difficulty': (q['difficulty'] as String?) ?? 'easy',
            'points': (q['points'] as num?)?.toInt() ?? 10,
            'is_interactive': (q['is_interactive'] == true) ? 1 : 0,
            'version_number': (q['version_number'] as num?)?.toInt() ?? 1,
            'payload_checksum': q['payload_checksum'] as String?,
            'snapshot_json': jsonEncode(q),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final asset in assets) {
        final key = asset['asset_key'] as String;
        final existing = await txn.query('asset_manifest', where: 'asset_key = ?', whereArgs: [key]);
        final existingVersion = existing.isNotEmpty
            ? ((existing.first['asset_version'] as num?)?.toInt() ?? 0)
            : 0;
        final incomingVersion = (asset['asset_version'] as num?)?.toInt() ?? 1;

        if (existing.isEmpty || incomingVersion > existingVersion) {
          await txn.insert(
            'asset_manifest',
            {
              'asset_key': key,
              'asset_type': asset['asset_type'] as String,
              'file_path': asset['file_path'] as String,
              'local_path': asset['local_path'] as String?,
              'checksum_sha256': asset['checksum_sha256'] as String,
              'asset_version': incomingVersion,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      await txn.insert(
        'sync_state',
        {
          'id': 1,
          'last_release_version': latestVersion,
          'manifest_checksum': manifestChecksum,
          'class_id': classId,
          'language_code': languageCode,
          'last_synced_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<List<SchoolClassModel>> getClasses() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return ((store['classes'] as List?) ?? [])
          .map((e) => SchoolClassModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final db = await database;
    final rows = await db.query('classes', orderBy: 'grade_number ASC');
    return rows.map(SchoolClassModel.fromJson).toList();
  }

  Future<List<SubjectModel>> getSubjects() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return ((store['subjects'] as List?) ?? [])
          .map((e) => SubjectModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final db = await database;
    final rows = await db.query('subjects', orderBy: 'id ASC');
    return rows.map(SubjectModel.fromJson).toList();
  }

  Future<List<GameConfigModel>> getGames() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return ((store['games'] as List?) ?? [])
          .map((e) => GameConfigModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final db = await database;
    final rows = await db.query('games', orderBy: 'id ASC');
    return rows.map((r) {
      return GameConfigModel(
        id: (r['id'] as num).toInt(),
        slug: r['slug'] as String,
        nameEn: r['name_en'] as String,
        nameHi: r['name_hi'] as String,
        descriptionEn: r['description_en'] as String,
        descriptionHi: r['description_hi'] as String,
        gameEngineType: r['game_engine_type'] as String,
        configJson: Map<String, dynamic>.from(jsonDecode(r['config_json'] as String) as Map),
      );
    }).toList();
  }

  Future<List<QuestionModel>> getOfflineQuestions({
    required int classId,
    int? subjectId,
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final qMap = Map<String, dynamic>.from((store['questions'] as Map?) ?? {});
      return qMap.values
          .map((e) => QuestionModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((q) => q.classId == classId && (subjectId == null || q.subjectId == subjectId))
          .toList();
    }
    final db = await database;
    final where = subjectId != null ? 'class_id = ? AND subject_id = ?' : 'class_id = ?';
    final args = subjectId != null ? [classId, subjectId] : [classId];
    final rows = await db.query('questions', where: where, whereArgs: args);
    return rows
        .map((r) => QuestionModel.fromJson(
              Map<String, dynamic>.from(jsonDecode(r['snapshot_json'] as String) as Map),
            ))
        .toList();
  }

  Future<int> getOfflineQuestionCount() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return ((store['questions'] as Map?) ?? {}).length;
    }
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) as cnt FROM questions');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<void> saveOfflineSessionAndProgress({
    required String sessionUuid,
    required int studentProfileId,
    required int gameId,
    required int classId,
    int? subjectId,
    required String languageCode,
    required int totalQuestions,
    required int correctCount,
    required int score,
    required int starsEarned,
    required List<Map<String, dynamic>> answers,
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final sessions = Map<String, dynamic>.from((store['sessions'] as Map?) ?? {});
      sessions[sessionUuid] = {
        'session_uuid': sessionUuid,
        'student_profile_id': studentProfileId,
        'game_id': gameId,
        'class_id': classId,
        'subject_id': subjectId,
        'language_code': languageCode,
        'total_questions': totalQuestions,
        'correct_count': correctCount,
        'score': score,
        'stars_earned': starsEarned,
        'answers_json': jsonEncode(answers),
        'is_synced': 0,
        'created_at': DateTime.now().toIso8601String(),
      };
      store['sessions'] = sessions;

      if (subjectId != null) {
        final prog = Map<String, dynamic>.from((store['progress'] as Map?) ?? {});
        final prev = Map<String, dynamic>.from((prog['$subjectId'] as Map?) ?? {});
        prog['$subjectId'] = {
          'subject_id': subjectId,
          'questions_attempted': ((prev['questions_attempted'] as num?)?.toInt() ?? 0) + totalQuestions,
          'questions_correct': ((prev['questions_correct'] as num?)?.toInt() ?? 0) + correctCount,
          'total_stars': ((prev['total_stars'] as num?)?.toInt() ?? 0) + starsEarned,
        };
        store['progress'] = prog;
      }

      final rewards = Map<String, dynamic>.from((store['rewards'] as Map?) ?? {});
      if (starsEarned > 0 && !rewards.containsKey('first_star')) {
        rewards['first_star'] = {
          'reward_key': 'first_star',
          'title_en': 'First Star Explorer',
          'title_hi': 'पहला तारा खोजी',
          'badge_icon': 'star',
          'earned_at': DateTime.now().toIso8601String(),
        };
      }
      store['rewards'] = rewards;
      await _writeWebStore(store);
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'offline_sessions',
        {
          'session_uuid': sessionUuid,
          'student_profile_id': studentProfileId,
          'game_id': gameId,
          'class_id': classId,
          'subject_id': subjectId,
          'language_code': languageCode,
          'total_questions': totalQuestions,
          'correct_count': correctCount,
          'score': score,
          'stars_earned': starsEarned,
          'answers_json': jsonEncode(answers),
          'is_synced': 0,
          'created_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      if (subjectId != null) {
        final existing = await txn.query(
          'student_progress_local',
          where: 'subject_id = ?',
          whereArgs: [subjectId],
        );
        final prevAttempted = existing.isNotEmpty
            ? ((existing.first['questions_attempted'] as num).toInt())
            : 0;
        final prevCorrect = existing.isNotEmpty
            ? ((existing.first['questions_correct'] as num).toInt())
            : 0;
        final prevStars = existing.isNotEmpty
            ? ((existing.first['total_stars'] as num).toInt())
            : 0;

        await txn.insert(
          'student_progress_local',
          {
            'subject_id': subjectId,
            'questions_attempted': prevAttempted + totalQuestions,
            'questions_correct': prevCorrect + correctCount,
            'total_stars': prevStars + starsEarned,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      if (starsEarned > 0) {
        await txn.insert(
          'student_rewards_local',
          {
            'reward_key': 'first_star',
            'title_en': 'First Star Explorer',
            'title_hi': 'पहला तारा खोजी',
            'badge_icon': 'star',
            'earned_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      if (totalQuestions > 0 && correctCount == totalQuestions) {
        await txn.insert(
          'student_rewards_local',
          {
            'reward_key': 'perfect_round',
            'title_en': 'Milo Perfect Round',
            'title_hi': 'माइलो परफेक्ट राउंड',
            'badge_icon': 'trophy',
            'earned_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  Future<List<Map<String, dynamic>>> getUnsyncedSessions() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final sessions = Map<String, dynamic>.from((store['sessions'] as Map?) ?? {});
      return sessions.values
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((s) => s['is_synced'] == 0)
          .toList();
    }
    final db = await database;
    return db.query('offline_sessions', where: 'is_synced = 0');
  }

  Future<void> markSessionSynced(String sessionUuid) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final sessions = Map<String, dynamic>.from((store['sessions'] as Map?) ?? {});
      if (sessions.containsKey(sessionUuid)) {
        final item = Map<String, dynamic>.from(sessions[sessionUuid] as Map);
        item['is_synced'] = 1;
        sessions[sessionUuid] = item;
        store['sessions'] = sessions;
        await _writeWebStore(store);
      }
      return;
    }
    final db = await database;
    await db.update(
      'offline_sessions',
      {'is_synced': 1},
      where: 'session_uuid = ?',
      whereArgs: [sessionUuid],
    );
  }

  Future<List<Map<String, dynamic>>> getLocalProgress() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final prog = Map<String, dynamic>.from((store['progress'] as Map?) ?? {});
      return prog.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    final db = await database;
    return db.query('student_progress_local');
  }

  Future<List<Map<String, dynamic>>> getLocalRewards() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final rewards = Map<String, dynamic>.from((store['rewards'] as Map?) ?? {});
      return rewards.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    final db = await database;
    return db.query('student_rewards_local', orderBy: 'earned_at DESC');
  }

  Future<Map<String, dynamic>> getSyncState() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      return Map<String, dynamic>.from((store['sync_state'] as Map?) ?? {'last_release_version': 0});
    }
    final db = await database;
    final rows = await db.query('sync_state', where: 'id = 1');
    return rows.isNotEmpty ? rows.first : {'last_release_version': 0};
  }

  Future<void> saveOfflineToddlerPack({
    required List<LearningWorldModel> worlds,
    required List<ToddlerActivityModel> activities,
    List<int> deletedIds = const [],
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      store['learning_worlds'] = worlds.map((w) => w.toJson()).toList();
      final actMap = Map<String, dynamic>.from((store['toddler_activities'] as Map?) ?? {});
      for (final id in deletedIds) {
        actMap.remove(id.toString());
      }
      for (final a in activities) {
        actMap[a.id.toString()] = {
          'id': a.id,
          'uuid': a.uuid,
          'learning_world_id': a.learningWorldId,
          'learning_world_slug': a.learningWorldSlug,
          'activity_type_id': a.activityTypeId,
          'activity_type': a.activityType,
          'age_group': a.ageGroup,
          'difficulty': a.difficulty,
          'stars_reward': a.starsReward,
          'sticker_key': a.stickerKey,
          'version_number': a.versionNumber,
          'translations': a.translations,
          'config_json': a.configJson,
          'milo_settings': a.miloSettings,
          'answer_json': a.answerJson,
        };
      }
      store['toddler_activities'] = actMap;
      await _writeWebStore(store);
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('learning_worlds_local');
      for (final w in worlds) {
        await txn.insert('learning_worlds_local', {
          'id': w.id,
          'slug': w.slug,
          'name_en': w.nameEn,
          'name_hi': w.nameHi,
          'description_en': w.descriptionEn,
          'description_hi': w.descriptionHi,
          'icon_key': w.iconKey,
          'color_hex': w.colorHex,
          'sort_order': w.sortOrder,
          'published_activities_count': w.publishedCount,
        });
      }
      for (final delId in deletedIds) {
        await txn.delete('toddler_activities_local', where: 'id = ?', whereArgs: [delId]);
      }
      for (final a in activities) {
        final rawMap = {
          'id': a.id,
          'uuid': a.uuid,
          'learning_world_id': a.learningWorldId,
          'learning_world_slug': a.learningWorldSlug,
          'activity_type_id': a.activityTypeId,
          'activity_type': a.activityType,
          'age_group': a.ageGroup,
          'difficulty': a.difficulty,
          'stars_reward': a.starsReward,
          'sticker_key': a.stickerKey,
          'version_number': a.versionNumber,
          'translations': a.translations,
          'config_json': a.configJson,
          'milo_settings': a.miloSettings,
          'answer_json': a.answerJson,
        };
        await txn.insert(
          'toddler_activities_local',
          {
            'id': a.id,
            'uuid': a.uuid,
            'learning_world_id': a.learningWorldId,
            'learning_world_slug': a.learningWorldSlug,
            'activity_type': a.activityType,
            'age_group': a.ageGroup,
            'version_number': a.versionNumber,
            'snapshot_json': jsonEncode(rawMap),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<LearningWorldModel>> getOfflineLearningWorlds() async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final raw = (store['learning_worlds'] as List?) ?? [];
      return raw.map((e) => LearningWorldModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    final db = await database;
    final rows = await db.query('learning_worlds_local', orderBy: 'sort_order ASC');
    return rows.map((r) => LearningWorldModel.fromJson(r)).toList();
  }

  Future<List<ToddlerActivityModel>> getOfflineActivities({String? worldSlug, String? ageGroup}) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final actMap = Map<String, dynamic>.from((store['toddler_activities'] as Map?) ?? {});
      var items = actMap.values
          .map((e) => ToddlerActivityModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (worldSlug != null && worldSlug.isNotEmpty) {
        items = items.where((a) => a.learningWorldSlug == worldSlug).toList();
      }
      if (ageGroup != null && ageGroup.isNotEmpty) {
        items = items.where((a) => a.ageGroup == ageGroup).toList();
      }
      return items;
    }
    final db = await database;
    final whereParts = <String>[];
    final args = <dynamic>[];
    if (worldSlug != null && worldSlug.isNotEmpty) {
      whereParts.add('learning_world_slug = ?');
      args.add(worldSlug);
    }
    if (ageGroup != null && ageGroup.isNotEmpty) {
      whereParts.add('age_group = ?');
      args.add(ageGroup);
    }
    final rows = await db.query(
      'toddler_activities_local',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id ASC',
    );
    return rows
        .map((r) => ToddlerActivityModel.fromJson(
            Map<String, dynamic>.from(jsonDecode(r['snapshot_json'] as String) as Map)))
        .toList();
  }

  Future<void> saveOfflineActivityCompletion({
    required ToddlerActivityModel activity,
    required int starsEarned,
  }) async {
    if (kIsWeb) {
      final store = await _readWebStore();
      final prog = Map<String, dynamic>.from((store['toddler_progress'] as Map?) ?? {});
      final prev = Map<String, dynamic>.from((prog['${activity.id}'] as Map?) ?? {});
      prog['${activity.id}'] = {
        'activity_id': activity.id,
        'completions_count': ((prev['completions_count'] as num?)?.toInt() ?? 0) + 1,
        'stars_earned': ((prev['stars_earned'] as num?)?.toInt() ?? 0) + starsEarned,
        'last_played_at': DateTime.now().toIso8601String(),
      };
      store['toddler_progress'] = prog;

      if (activity.stickerKey != null && activity.stickerKey!.isNotEmpty) {
        final rewards = Map<String, dynamic>.from((store['rewards'] as Map?) ?? {});
        rewards[activity.stickerKey!] = {
          'reward_key': activity.stickerKey!,
          'title_en': '${activity.titleFor('en')} Sticker',
          'title_hi': '${activity.titleFor('hi')} स्टिकर',
          'badge_icon': 'sticker',
          'earned_at': DateTime.now().toIso8601String(),
        };
        store['rewards'] = rewards;
      }
      await _writeWebStore(store);
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      final existing = await txn.query('toddler_progress_local', where: 'activity_id = ?', whereArgs: [activity.id]);
      final prevCount = existing.isNotEmpty ? ((existing.first['completions_count'] as num).toInt()) : 0;
      final prevStars = existing.isNotEmpty ? ((existing.first['stars_earned'] as num).toInt()) : 0;
      await txn.insert(
        'toddler_progress_local',
        {
          'activity_id': activity.id,
          'completions_count': prevCount + 1,
          'stars_earned': prevStars + starsEarned,
          'last_played_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      if (activity.stickerKey != null && activity.stickerKey!.isNotEmpty) {
        await txn.insert(
          'student_rewards_local',
          {
            'reward_key': activity.stickerKey!,
            'title_en': '${activity.titleFor('en')} Sticker',
            'title_hi': '${activity.titleFor('hi')} स्टिकर',
            'badge_icon': 'sticker',
            'earned_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }
}
