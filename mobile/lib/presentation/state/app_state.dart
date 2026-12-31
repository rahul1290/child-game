import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/voice_service.dart';
import '../../data/local/sqlite_database.dart';
import '../../data/remote/api_client.dart';
import '../../data/repositories/sync_repository.dart';
import '../../domain/models/app_models.dart';

final localDatabaseProvider = Provider<LocalDatabase>((ref) => LocalDatabase());
final apiClientProvider = Provider<MobileApiClient>((ref) => MobileApiClient());

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(
    localDb: ref.watch(localDatabaseProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});

class AppSessionState {
  final String languageCode;
  final int selectedClassId;
  final StudentProfileModel? activeStudent;
  final List<StudentProfileModel> availableStudents;
  final List<SchoolClassModel> classes;
  final List<SubjectModel> subjects;
  final List<GameConfigModel> games;
  final int offlineQuestionCount;
  final int lastSyncVersion;
  final bool isSyncing;
  final double syncProgress;
  final String syncMessage;

  const AppSessionState({
    this.languageCode = 'en',
    this.selectedClassId = 1,
    this.activeStudent,
    this.availableStudents = const [],
    this.classes = const [],
    this.subjects = const [],
    this.games = const [],
    this.offlineQuestionCount = 0,
    this.lastSyncVersion = 0,
    this.isSyncing = false,
    this.syncProgress = 0,
    this.syncMessage = '',
  });

  AppSessionState copyWith({
    String? languageCode,
    int? selectedClassId,
    StudentProfileModel? activeStudent,
    List<StudentProfileModel>? availableStudents,
    List<SchoolClassModel>? classes,
    List<SubjectModel>? subjects,
    List<GameConfigModel>? games,
    int? offlineQuestionCount,
    int? lastSyncVersion,
    bool? isSyncing,
    double? syncProgress,
    String? syncMessage,
  }) {
    return AppSessionState(
      languageCode: languageCode ?? this.languageCode,
      selectedClassId: selectedClassId ?? this.selectedClassId,
      activeStudent: activeStudent ?? this.activeStudent,
      availableStudents: availableStudents ?? this.availableStudents,
      classes: classes ?? this.classes,
      subjects: subjects ?? this.subjects,
      games: games ?? this.games,
      offlineQuestionCount: offlineQuestionCount ?? this.offlineQuestionCount,
      lastSyncVersion: lastSyncVersion ?? this.lastSyncVersion,
      isSyncing: isSyncing ?? this.isSyncing,
      syncProgress: syncProgress ?? this.syncProgress,
      syncMessage: syncMessage ?? this.syncMessage,
    );
  }
}

class AppSessionNotifier extends StateNotifier<AppSessionState> {
  final LocalDatabase localDb;
  final MobileApiClient apiClient;
  final SyncRepository syncRepo;

  AppSessionNotifier({
    required this.localDb,
    required this.apiClient,
    required this.syncRepo,
  }) : super(const AppSessionState());

  Future<void> initialize() async {
    await VoiceService.init();
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('klp_student_token');
    if (savedToken != null && savedToken.isNotEmpty) {
      apiClient.setToken(savedToken);
    }
    final savedLang = prefs.getString('klp_lang') ?? 'en';
    final savedClass = prefs.getInt('klp_class_id') ?? 1;
    final savedStudentName = prefs.getString('klp_student_name') ?? 'Explorer';
    final savedStudentId = prefs.getInt('klp_student_id') ?? 1;

    await refreshLocalCatalog();
    // Non-blocking refresh of Admin-configured custom Milo voice clips & toddler activities
    syncRepo.refreshCharacterAudio();
    syncRepo.syncToddlerPack(languageCode: savedLang);

    state = state.copyWith(
      languageCode: savedLang,
      selectedClassId: savedClass,
      activeStudent: StudentProfileModel(
        id: savedStudentId,
        displayName: savedStudentName,
        classId: savedClass,
        preferredLanguage: savedLang,
        avatarKey: 'milo_explorer',
        starsTotal: prefs.getInt('klp_stars') ?? 0,
        xpTotal: prefs.getInt('klp_xp') ?? 0,
      ),
    );
  }

  Future<void> refreshLocalCatalog() async {
    var classes = await localDb.getClasses();
    var subjects = await localDb.getSubjects();
    var games = await localDb.getGames();

    if (classes.isEmpty || subjects.isEmpty || games.isEmpty) {
      try {
        await syncRepo.bootstrapCatalog();
        classes = await localDb.getClasses();
        subjects = await localDb.getSubjects();
        games = await localDb.getGames();
      } catch (_) {
        // Offline cold boot fallback catalog
        if (classes.isEmpty) {
          classes = List.generate(
            8,
            (i) => SchoolClassModel(
              id: i + 1,
              gradeNumber: i + 1,
              code: 'class_${i + 1}',
              nameEn: 'Class ${i + 1}',
              nameHi: 'कक्षा ${i + 1}',
            ),
          );
        }
        if (subjects.isEmpty) {
          subjects = const [
            SubjectModel(id: 1, code: 'math', nameEn: 'Mathematics', nameHi: 'गणित', colorHex: '#4F46E5', iconKey: 'calculator'),
            SubjectModel(id: 2, code: 'english', nameEn: 'English', nameHi: 'अंग्रेज़ी', colorHex: '#0EA5E9', iconKey: 'book'),
            SubjectModel(id: 3, code: 'hindi', nameEn: 'Hindi', nameHi: 'हिन्दी', colorHex: '#F97316', iconKey: 'languages'),
            SubjectModel(id: 4, code: 'science', nameEn: 'Science & EVS', nameHi: 'विज्ञान', colorHex: '#10B981', iconKey: 'flask'),
            SubjectModel(id: 5, code: 'logic', nameEn: 'GK & Logic', nameHi: 'सामान्य ज्ञान', colorHex: '#8B5CF6', iconKey: 'sparkles'),
          ];
        }
        if (games.isEmpty) {
          games = const [
            GameConfigModel(
              id: 1,
              slug: 'math_challenge',
              nameEn: 'Math Challenge',
              nameHi: 'गणित चुनौती',
              descriptionEn: 'Numbers, arithmetic & math blocks',
              descriptionHi: 'संख्याएँ, जोड़-घटाव और गणित ब्लॉक',
              gameEngineType: 'math_challenge',
              configJson: {'questions_per_round': 5},
            ),
            GameConfigModel(
              id: 2,
              slug: 'learning_adventure',
              nameEn: 'Learning Adventure',
              nameHi: 'सीखने का रोमांच',
              descriptionEn: 'Counting, animals, shapes & Milo quiz',
              descriptionHi: 'गिनती, जानवर, आकृतियाँ और माइलो क्विज़',
              gameEngineType: 'learning_adventure',
              configJson: {'questions_per_round': 5},
            ),
          ];
        }
      }
    }

    final qCount = await localDb.getOfflineQuestionCount();
    final version = await localDb.getLastSyncedVersion();

    state = state.copyWith(
      classes: classes,
      subjects: subjects,
      games: games,
      offlineQuestionCount: qCount,
      lastSyncVersion: version,
    );
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('klp_lang', lang);
    state = state.copyWith(languageCode: lang);
  }

  Future<void> setClassId(int classId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('klp_class_id', classId);
    state = state.copyWith(selectedClassId: classId);
  }

  Future<void> loginParentAndSelectStudent({
    required String email,
    required String password,
  }) async {
    final res = await apiClient.post('/auth/login', {
      'email': email,
      'password': password,
      'device_name': 'flutter-mobile',
    });
    final data = res['data'] as Map<String, dynamic>;
    final parentToken = data['token'] as String;
    apiClient.setToken(parentToken);

    final user = data['user'] as Map<String, dynamic>;
    final parentProfile = user['parent_profile'] as Map<String, dynamic>?;
    final rawStudents = (parentProfile?['students'] as List?) ?? [];
    final students = rawStudents
        .map((e) => StudentProfileModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    if (students.isNotEmpty) {
      await selectStudentProfile(students.first);
    }
    state = state.copyWith(availableStudents: students);
  }

  Future<void> selectStudentProfile(StudentProfileModel student) async {
    try {
      final tokenRes = await apiClient.post(
        '/auth/student-profiles/${student.id}/token',
        {'device_name': 'flutter-student'},
      );
      final token = (tokenRes['data'] as Map<String, dynamic>)['token'] as String;
      apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('klp_student_token', token);
      await prefs.setInt('klp_student_id', student.id);
      await prefs.setString('klp_student_name', student.displayName);
      await prefs.setInt('klp_class_id', student.classId);
      await prefs.setString('klp_lang', student.preferredLanguage);
    } catch (_) {
      // Allow local offline profile selection
    }

    state = state.copyWith(
      activeStudent: student,
      selectedClassId: student.classId,
      languageCode: student.preferredLanguage,
    );
  }

  Future<SyncResult> syncNow() async {
    state = state.copyWith(isSyncing: true, syncProgress: 0.05, syncMessage: 'Starting sync...');
    try {
      await syncRepo.bootstrapCatalog();
      final result = await syncRepo.syncPack(
        classId: state.selectedClassId,
        languageCode: state.languageCode,
        onProgress: (p, msg) {
          state = state.copyWith(syncProgress: p, syncMessage: msg);
        },
      );
      await refreshLocalCatalog();
      syncRepo.refreshCharacterAudio();
      await syncRepo.syncToddlerPack(languageCode: state.languageCode);
      state = state.copyWith(
        isSyncing: false,
        syncProgress: 1.0,
        syncMessage: 'Synced v${result.versionNumber}',
      );
      return result;
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncMessage: 'Offline mode active');
      rethrow;
    }
  }

  Future<void> addLocalStarsAndXp(int stars, int xp) async {
    final prefs = await SharedPreferences.getInstance();
    final cur = state.activeStudent;
    final newStars = (cur?.starsTotal ?? 0) + stars;
    final newXp = (cur?.xpTotal ?? 0) + xp;
    await prefs.setInt('klp_stars', newStars);
    await prefs.setInt('klp_xp', newXp);

    if (cur != null) {
      state = state.copyWith(
        activeStudent: StudentProfileModel(
          id: cur.id,
          displayName: cur.displayName,
          classId: cur.classId,
          preferredLanguage: cur.preferredLanguage,
          avatarKey: cur.avatarKey,
          starsTotal: newStars,
          xpTotal: newXp,
        ),
      );
    }
  }
}

final appSessionProvider = StateNotifierProvider<AppSessionNotifier, AppSessionState>((ref) {
  return AppSessionNotifier(
    localDb: ref.watch(localDatabaseProvider),
    apiClient: ref.watch(apiClientProvider),
    syncRepo: ref.watch(syncRepositoryProvider),
  );
});
