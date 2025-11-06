import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/lesson.dart';
import '../models/bim_sign.dart';

/// Firebase Realtime Database Service
/// Manages all data operations for lessons, progress, and BIM signs
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ========================
  // LESSONS
  // ========================

  /// Get all lessons from Firebase
  Stream<List<Lesson>> getLessonsStream() {
    print('🔥 FirebaseService: Getting lessons stream...');
    return _database.child('lessons').onValue.map((event) {
      print('🔥 FirebaseService: Received data event');
      if (!event.snapshot.exists) {
        print('⚠️ FirebaseService: No lessons data exists in Firebase');
        return <Lesson>[];
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        print('⚠️ FirebaseService: Data is null');
        return <Lesson>[];
      }

      final lessons = data.entries.map((entry) {
        final lessonData = Map<String, dynamic>.from(entry.value as Map);
        lessonData['id'] = entry.key;
        return Lesson.fromJson(lessonData);
      }).toList()
        ..sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));

      print('✅ FirebaseService: Loaded ${lessons.length} lessons from Firebase');
      return lessons;
    });
  }

  /// Get lessons by unit
  Stream<List<Lesson>> getLessonsByUnit(String unit) {
    return _database
        .child('lessons')
        .orderByChild('unit')
        .equalTo(unit)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <Lesson>[];

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <Lesson>[];

      return data.entries.map((entry) {
        final lessonData = Map<String, dynamic>.from(entry.value as Map);
        lessonData['id'] = entry.key;
        return Lesson.fromJson(lessonData);
      }).toList()
        ..sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));
    });
  }

  /// Get single lesson by ID
  Future<Lesson?> getLesson(String lessonId) async {
    final snapshot = await _database.child('lessons/$lessonId').get();
    if (!snapshot.exists) return null;

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data['id'] = lessonId;
    return Lesson.fromJson(data);
  }

  /// Add or update lesson (Admin function)
  Future<void> saveLesson(Lesson lesson) async {
    await _database.child('lessons/${lesson.id}').set(lesson.toJson());
  }

  /// Delete lesson (Admin function)
  Future<void> deleteLesson(String lessonId) async {
    await _database.child('lessons/$lessonId').remove();
  }

  // ========================
  // USER PROGRESS
  // ========================

  /// Get user's progress for all lessons
  Stream<Map<String, LessonProgress>> getUserProgressStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value({});

    return _database.child('users/$userId/progress').onValue.map((event) {
      if (!event.snapshot.exists) return <String, LessonProgress>{};

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <String, LessonProgress>{};

      return Map.fromEntries(
        data.entries.map((entry) {
          final progressData = Map<String, dynamic>.from(entry.value as Map);
          return MapEntry(
            entry.key as String,
            LessonProgress.fromJson(progressData),
          );
        }),
      );
    });
  }

  /// Get progress for specific lesson
  Future<LessonProgress?> getLessonProgress(String lessonId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return null;

    final snapshot =
        await _database.child('users/$userId/progress/$lessonId').get();
    if (!snapshot.exists) return null;

    return LessonProgress.fromJson(
        Map<String, dynamic>.from(snapshot.value as Map));
  }

  /// Update lesson progress
  Future<void> updateProgress(String lessonId, LessonProgress progress) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _database
        .child('users/$userId/progress/$lessonId')
        .set(progress.toJson());
  }

  /// Mark lesson as completed
  Future<void> completeLesson(String lessonId, int score) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final progress = LessonProgress(
      completed: true,
      progress: 100,
      lastAccessed: DateTime.now(),
      score: score,
      attemptsCount: 1,
    );

    await updateProgress(lessonId, progress);
  }

  /// Update lesson progress percentage
  Future<void> updateLessonProgress(String lessonId, int progress) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final currentProgress = await getLessonProgress(lessonId);
    final newProgress = LessonProgress(
      completed: progress >= 100,
      progress: progress,
      lastAccessed: DateTime.now(),
      score: currentProgress?.score,
      attemptsCount: (currentProgress?.attemptsCount ?? 0) + 1,
    );

    await updateProgress(lessonId, newProgress);
  }

  // ========================
  // BIM SIGNS
  // ========================

  /// Get all BIM signs from Firebase
  Stream<List<BimSign>> getBimSignsStream() {
    return _database.child('bim_signs').onValue.map((event) {
      if (!event.snapshot.exists) return <BimSign>[];

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <BimSign>[];

      return data.entries.map((entry) {
        final signData = Map<String, dynamic>.from(entry.value as Map);
        signData['id'] = entry.key;
        return BimSign.fromJson(signData);
      }).toList();
    });
  }

  /// Get BIM signs by category
  Stream<List<BimSign>> getBimSignsByCategory(String category) {
    return _database
        .child('bim_signs')
        .orderByChild('category')
        .equalTo(category)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <BimSign>[];

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <BimSign>[];

      return data.entries.map((entry) {
        final signData = Map<String, dynamic>.from(entry.value as Map);
        signData['id'] = entry.key;
        return BimSign.fromJson(signData);
      }).toList();
    });
  }

  /// Get single BIM sign
  Future<BimSign?> getBimSign(String signId) async {
    final snapshot = await _database.child('bim_signs/$signId').get();
    if (!snapshot.exists) return null;

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data['id'] = signId;
    return BimSign.fromJson(data);
  }

  /// Add or update BIM sign (Admin function)
  Future<void> saveBimSign(BimSign sign) async {
    await _database.child('bim_signs/${sign.id}').set(sign.toJson());
  }

  // ========================
  // USER PROFILE
  // ========================

  /// Get user profile data
  Stream<UserProfile?> getUserProfileStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value(null);

    return _database.child('users/$userId/profile').onValue.map((event) {
      if (!event.snapshot.exists) return null;

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;

      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    });
  }

  /// Update user profile
  Future<void> updateUserProfile(UserProfile profile) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _database.child('users/$userId/profile').set(profile.toJson());
  }

  /// Create initial user profile
  Future<void> createUserProfile(String name, String email) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final profile = UserProfile(
      name: name,
      email: email,
      joinedDate: DateTime.now(),
      avatarUrl: null,
      totalLessonsCompleted: 0,
      totalSignsLearned: 0,
    );

    await updateUserProfile(profile);
  }

  // ========================
  // STATISTICS
  // ========================

  /// Get user statistics
  Future<UserStats> getUserStats() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return UserStats(
        totalLessons: 0,
        completedLessons: 0,
        totalSigns: 0,
        learnedSigns: 0,
        averageScore: 0,
        streakDays: 0,
      );
    }

    // Get all progress
    final progressSnapshot =
        await _database.child('users/$userId/progress').get();
    int completedCount = 0;
    int totalScore = 0;
    int scoredLessons = 0;

    if (progressSnapshot.exists) {
      final progressData = progressSnapshot.value as Map<dynamic, dynamic>?;
      if (progressData != null) {
        for (var entry in progressData.entries) {
          final progress = entry.value as Map<dynamic, dynamic>;
          if (progress['completed'] == true) completedCount++;
          if (progress['score'] != null) {
            totalScore += progress['score'] as int;
            scoredLessons++;
          }
        }
      }
    }

    // Get total lessons count
    final lessonsSnapshot = await _database.child('lessons').get();
    final totalLessons =
        lessonsSnapshot.exists ? (lessonsSnapshot.value as Map).length : 0;

    // Get total signs count
    final signsSnapshot = await _database.child('bim_signs').get();
    final totalSigns =
        signsSnapshot.exists ? (signsSnapshot.value as Map).length : 0;

    return UserStats(
      totalLessons: totalLessons,
      completedLessons: completedCount,
      totalSigns: totalSigns,
      learnedSigns: completedCount * 3, // Estimate: 3 signs per lesson
      averageScore: scoredLessons > 0 ? (totalScore / scoredLessons).round() : 0,
      streakDays: 0, // TODO: Calculate streak from lastAccessed dates
    );
  }

  // ========================
  // INITIALIZATION
  // ========================

  /// Initialize database with default data (run once)
  Future<void> initializeDefaultData() async {
    // Check if lessons already exist
    final lessonsSnapshot = await _database.child('lessons').get();
    if (lessonsSnapshot.exists) {
      print('Database already initialized');
      return;
    }

    print('Initializing database with default data...');

    // Add default lessons
    await _addDefaultLessons();

    // Add default BIM signs
    await _addDefaultBimSigns();

    print('Database initialization complete!');
  }

  Future<void> _addDefaultLessons() async {
    final defaultLessons = [
      Lesson(
        id: 'lesson_001',
        title: 'Finger Spelling A-Z',
        subtitle: 'Learn the BIM alphabet',
        durationMinutes: 15,
        progress: 0,
        isLocked: false,
        unit: 'Unit 1',
        lessonNumber: 1,
        description:
            'Master the Malaysian Sign Language alphabet. Learn to spell any word using finger positions.',
        videoUrl: null,
        thumbnailPath: null,
        category: 'basics',
      ),
      Lesson(
        id: 'lesson_002',
        title: 'Basic Greetings',
        subtitle: 'Hello, Thank You, and more',
        durationMinutes: 12,
        progress: 0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 2,
        description:
            'Learn essential greetings: Salam (Hello), Terima Kasih (Thank You), Selamat Tinggal (Goodbye)',
        videoUrl: null,
        thumbnailPath: null,
        category: 'greetings',
      ),
      Lesson(
        id: 'lesson_003',
        title: 'Numbers 1-20',
        subtitle: 'Count in BIM',
        durationMinutes: 10,
        progress: 0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 3,
        description: 'Learn to count from 1 to 20 using Malaysian Sign Language hand gestures.',
        videoUrl: null,
        thumbnailPath: null,
        category: 'numbers',
      ),
      Lesson(
        id: 'lesson_004',
        title: 'Family & Relationships',
        subtitle: 'Mother, Father, Brother...',
        durationMinutes: 18,
        progress: 0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 4,
        description:
            'Learn signs for family members: Ibu (Mother), Bapa (Father), Adik (Younger Sibling), etc.',
        videoUrl: null,
        thumbnailPath: null,
        category: 'family',
      ),
      Lesson(
        id: 'lesson_005',
        title: 'Common Objects',
        subtitle: 'Everyday items in BIM',
        durationMinutes: 20,
        progress: 0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 5,
        description:
            'Learn signs for common objects: Buku (Book), Meja (Table), Kerusi (Chair), Telefon (Phone)',
        videoUrl: null,
        thumbnailPath: null,
        category: 'objects',
      ),
    ];

    for (var lesson in defaultLessons) {
      await saveLesson(lesson);
    }
  }

  Future<void> _addDefaultBimSigns() async {
    final defaultSigns = MockBimSigns.basicSigns;

    for (var sign in defaultSigns) {
      await saveBimSign(sign);
    }
  }
}

// ========================
// DATA MODELS
// ========================

/// Lesson progress tracking
class LessonProgress {
  final bool completed;
  final int progress; // 0-100
  final DateTime lastAccessed;
  final int? score; // Quiz score if applicable
  final int attemptsCount;

  LessonProgress({
    required this.completed,
    required this.progress,
    required this.lastAccessed,
    this.score,
    this.attemptsCount = 0,
  });

  factory LessonProgress.fromJson(Map<String, dynamic> json) {
    return LessonProgress(
      completed: json['completed'] as bool? ?? false,
      progress: json['progress'] as int? ?? 0,
      lastAccessed: json['lastAccessed'] != null
          ? DateTime.parse(json['lastAccessed'] as String)
          : DateTime.now(),
      score: json['score'] as int?,
      attemptsCount: json['attemptsCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completed': completed,
      'progress': progress,
      'lastAccessed': lastAccessed.toIso8601String(),
      'score': score,
      'attemptsCount': attemptsCount,
    };
  }
}

/// User profile
class UserProfile {
  final String name;
  final String email;
  final DateTime joinedDate;
  final String? avatarUrl;
  final int totalLessonsCompleted;
  final int totalSignsLearned;

  UserProfile({
    required this.name,
    required this.email,
    required this.joinedDate,
    this.avatarUrl,
    this.totalLessonsCompleted = 0,
    this.totalSignsLearned = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      joinedDate: json['joinedDate'] != null
          ? DateTime.parse(json['joinedDate'] as String)
          : DateTime.now(),
      avatarUrl: json['avatarUrl'] as String?,
      totalLessonsCompleted: json['totalLessonsCompleted'] as int? ?? 0,
      totalSignsLearned: json['totalSignsLearned'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'joinedDate': joinedDate.toIso8601String(),
      'avatarUrl': avatarUrl,
      'totalLessonsCompleted': totalLessonsCompleted,
      'totalSignsLearned': totalSignsLearned,
    };
  }
}

/// User statistics
class UserStats {
  final int totalLessons;
  final int completedLessons;
  final int totalSigns;
  final int learnedSigns;
  final int averageScore;
  final int streakDays;

  UserStats({
    required this.totalLessons,
    required this.completedLessons,
    required this.totalSigns,
    required this.learnedSigns,
    required this.averageScore,
    required this.streakDays,
  });

  int get completionPercentage =>
      totalLessons > 0 ? ((completedLessons / totalLessons) * 100).round() : 0;
}
