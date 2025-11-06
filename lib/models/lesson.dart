/// Lesson Model
/// Represents a single lesson/lecture in the learning module
class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final double progress; // 0.0 to 1.0 (or 0-100 as int)
  final bool isLocked;
  final String? thumbnailPath;
  final String unit;
  final int lessonNumber;
  final String? description;
  final String? videoUrl;
  final String? category;

  Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    this.progress = 0.0,
    this.isLocked = false,
    this.thumbnailPath,
    required this.unit,
    required this.lessonNumber,
    this.description,
    this.videoUrl,
    this.category,
  });

  bool get isCompleted => progress >= 1.0;
  bool get isInProgress => progress > 0.0 && progress < 1.0;

  /// Create from Firebase JSON
  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      durationMinutes: json['durationMinutes'] as int? ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      isLocked: json['isLocked'] as bool? ?? false,
      thumbnailPath: json['thumbnailPath'] as String?,
      unit: json['unit'] as String? ?? 'Unit 1',
      lessonNumber: json['lessonNumber'] as int? ?? 0,
      description: json['description'] as String?,
      videoUrl: json['videoUrl'] as String?,
      category: json['category'] as String?,
    );
  }

  /// Convert to Firebase JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'durationMinutes': durationMinutes,
      'progress': progress,
      'isLocked': isLocked,
      'thumbnailPath': thumbnailPath,
      'unit': unit,
      'lessonNumber': lessonNumber,
      'description': description,
      'videoUrl': videoUrl,
      'category': category,
    };
  }

  /// Create a copy with updated fields
  Lesson copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? durationMinutes,
    double? progress,
    bool? isLocked,
    String? thumbnailPath,
    String? unit,
    int? lessonNumber,
    String? description,
    String? videoUrl,
    String? category,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      progress: progress ?? this.progress,
      isLocked: isLocked ?? this.isLocked,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      unit: unit ?? this.unit,
      lessonNumber: lessonNumber ?? this.lessonNumber,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      category: category ?? this.category,
    );
  }
}

/// Mock Data - Replace with Firebase/API calls
class MockLessons {
  static List<Lesson> getUpcomingLessons() {
    return [
      Lesson(
        id: '1',
        title: 'Finger Spelling A-Z',
        subtitle: 'Master the alphabet',
        durationMinutes: 15,
        progress: 0.65,
        unit: 'Unit 1',
        lessonNumber: 1,
        thumbnailPath: 'assets/images/lesson_1.png',
      ),
      Lesson(
        id: '2',
        title: 'Basic Greetings',
        subtitle: 'Hello, Goodbye, Thank you',
        durationMinutes: 12,
        progress: 0.0,
        unit: 'Unit 1',
        lessonNumber: 2,
        thumbnailPath: 'assets/images/lesson_2.png',
      ),
      Lesson(
        id: '3',
        title: 'Numbers 1-20',
        subtitle: 'Count with signs',
        durationMinutes: 10,
        progress: 0.0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 3,
        thumbnailPath: 'assets/images/lesson_3.png',
      ),
    ];
  }

  static List<Lesson> getAllLectures() {
    return [
      Lesson(
        id: '1',
        title: 'Finger Spelling A-Z',
        subtitle: 'Learn the manual alphabet',
        durationMinutes: 15,
        progress: 0.65,
        unit: 'Unit 1',
        lessonNumber: 1,
      ),
      Lesson(
        id: '2',
        title: 'Basic Greetings',
        subtitle: 'Essential greeting signs',
        durationMinutes: 12,
        progress: 0.0,
        unit: 'Unit 1',
        lessonNumber: 2,
      ),
      Lesson(
        id: '3',
        title: 'Numbers 1-20',
        subtitle: 'Numerical signs foundation',
        durationMinutes: 10,
        progress: 0.0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 3,
      ),
      Lesson(
        id: '4',
        title: 'Family & Relationships',
        subtitle: 'Signs for family members',
        durationMinutes: 18,
        progress: 0.0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 4,
      ),
      Lesson(
        id: '5',
        title: 'Common Objects',
        subtitle: 'Everyday item signs',
        durationMinutes: 20,
        progress: 0.0,
        isLocked: true,
        unit: 'Unit 1',
        lessonNumber: 5,
      ),
    ];
  }

  static Lesson getHeroLesson() {
    return getUpcomingLessons().first;
  }
}
