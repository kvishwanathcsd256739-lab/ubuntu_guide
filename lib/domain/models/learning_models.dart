/// Represents the learning models for Ubuntu Smart Tutor.
/// These models hold the data structure for curriculum and progress tracking.

enum QuestionType {
  multipleChoice,
  trueFalse,
  commandConstruction,
  ordering,
}

class ReviewItem {
  final String concept;
  final int box; // 1 to 5
  final DateTime nextReviewDate;
  final DateTime lastReviewedDate;

  ReviewItem({
    required this.concept,
    this.box = 1,
    required this.nextReviewDate,
    required this.lastReviewedDate,
  });

  ReviewItem copyWith({
    int? box,
    DateTime? nextReviewDate,
    DateTime? lastReviewedDate,
  }) {
    return ReviewItem(
      concept: concept,
      box: box ?? this.box,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      lastReviewedDate: lastReviewedDate ?? this.lastReviewedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'concept': concept,
      'box': box,
      'nextReviewDate': nextReviewDate.toIso8601String(),
      'lastReviewedDate': lastReviewedDate.toIso8601String(),
    };
  }

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      concept: json['concept'] ?? '',
      box: json['box'] ?? 1,
      nextReviewDate: DateTime.parse(json['nextReviewDate']),
      lastReviewedDate: DateTime.parse(json['lastReviewedDate']),
    );
  }
}

class StudentProgress {
  final String id;
  final String name;
  final int xp;
  final int streakCount;
  final DateTime? lastActiveDate;
  final List<String> completedLessonIds;
  final List<String> completedLabIds;
  final Map<String, int> conceptMastery; // e.g. {"SSH": 85, "chmod": 40}
  final List<String> unlockedLevelIds;
  final List<ReviewItem> reviewQueue;

  StudentProgress({
    required this.id,
    required this.name,
    this.xp = 0,
    this.streakCount = 0,
    this.lastActiveDate,
    required this.completedLessonIds,
    required this.completedLabIds,
    required this.conceptMastery,
    required this.unlockedLevelIds,
    required this.reviewQueue,
  });

  StudentProgress copyWith({
    String? name,
    int? xp,
    int? streakCount,
    DateTime? lastActiveDate,
    List<String>? completedLessonIds,
    List<String>? completedLabIds,
    Map<String, int>? conceptMastery,
    List<String>? unlockedLevelIds,
    List<ReviewItem>? reviewQueue,
  }) {
    return StudentProgress(
      id: id,
      name: name ?? this.name,
      xp: xp ?? this.xp,
      streakCount: streakCount ?? this.streakCount,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      completedLabIds: completedLabIds ?? this.completedLabIds,
      conceptMastery: conceptMastery ?? this.conceptMastery,
      unlockedLevelIds: unlockedLevelIds ?? this.unlockedLevelIds,
      reviewQueue: reviewQueue ?? this.reviewQueue,
    );
  }

  factory StudentProgress.initial(String name) {
    return StudentProgress(
      id: 'default_student',
      name: name,
      xp: 0,
      streakCount: 0,
      lastActiveDate: null,
      completedLessonIds: [],
      completedLabIds: [],
      conceptMastery: {},
      unlockedLevelIds: ['level_01'], // Level 1 unlocked by default
      reviewQueue: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'xp': xp,
      'streakCount': streakCount,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
      'completedLessonIds': completedLessonIds,
      'completedLabIds': completedLabIds,
      'conceptMastery': conceptMastery,
      'unlockedLevelIds': unlockedLevelIds,
      'reviewQueue': reviewQueue.map((item) => item.toJson()).toList(),
    };
  }

  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    return StudentProgress(
      id: json['id'] ?? 'default_student',
      name: json['name'] ?? 'Student',
      xp: json['xp'] ?? 0,
      streakCount: json['streakCount'] ?? 0,
      lastActiveDate: json['lastActiveDate'] != null ? DateTime.parse(json['lastActiveDate']) : null,
      completedLessonIds: List<String>.from(json['completedLessonIds'] ?? []),
      completedLabIds: List<String>.from(json['completedLabIds'] ?? []),
      conceptMastery: Map<String, int>.from(json['conceptMastery'] ?? {}),
      unlockedLevelIds: List<String>.from(json['unlockedLevelIds'] ?? ['level_01']),
      reviewQueue: (json['reviewQueue'] as List?)
              ?.map((item) => ReviewItem.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class LinuxLevel {
  final String id;
  final String title;
  final String description;
  final int order;
  final List<String> moduleIds;

  LinuxLevel({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.moduleIds,
  });
}

class LinuxModule {
  final String id;
  final String levelId;
  final String title;
  final String description;
  final List<String> lessonIds;

  LinuxModule({
    required this.id,
    required this.levelId,
    required this.title,
    required this.description,
    required this.lessonIds,
  });
}

class Lesson {
  final String id;
  final String moduleId;
  final String title;
  final List<LessonSection> sections;
  final int xpReward;
  final List<String> concepts;

  Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.sections,
    this.xpReward = 15,
    required this.concepts,
  });
}

class LessonSection {
  final String heading;
  final String body;
  final String? codeSnippet;
  final String? tip;
  final String? warning;

  LessonSection({
    required this.heading,
    required this.body,
    this.codeSnippet,
    this.tip,
    this.warning,
  });
}

class Question {
  final String id;
  final String lessonId;
  final String concept;
  final QuestionType type;
  final String questionText;
  final List<String> options;
  final List<String> correctAnswers; // E.g., indexes or exact match words
  final String hint;
  final String explanation;

  Question({
    required this.id,
    required this.lessonId,
    required this.concept,
    required this.type,
    required this.questionText,
    required this.options,
    required this.correctAnswers,
    required this.hint,
    required this.explanation,
  });
}
