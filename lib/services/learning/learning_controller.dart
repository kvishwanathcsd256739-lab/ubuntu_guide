import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../../domain/repositories/learning_repository.dart';
import '../spaced_repetition_service.dart';

/// LearningController manages the user progress, levels, modules, lessons, and scoring state.
/// It acts as the ViewModel/Controller in our Clean Architecture setup.
class LearningController extends ChangeNotifier {
  final LearningRepository _repository;
  final SpacedRepetitionService _spacedRepetitionService = SpacedRepetitionService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StudentProgress? _progress;
  StudentProgress? get progress => _progress;

  List<LinuxLevel> _levels = [];
  List<LinuxLevel> get levels => _levels;

  Map<String, List<LinuxModule>> _modulesByLevel = {};
  Map<String, List<Lesson>> _lessonsByModule = {};

  LearningController(this._repository);

  /// Initializes the controller by fetching user progress and levels
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _progress = await _repository.getStudentProgress();
      _levels = await _repository.getLevels();

      // Preload modules for levels
      for (var level in _levels) {
        final modules = await _repository.getModules(level.id);
        _modulesByLevel[level.id] = modules;

        for (var module in modules) {
          final lessons = await _repository.getLessons(module.id);
          _lessonsByModule[module.id] = lessons;
        }
      }
    } catch (e) {
      // Clean error handling for stable app run
      debugPrint("Error initializing LearningController: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get modules of a specific level
  List<LinuxModule> getModulesForLevel(String levelId) {
    return _modulesByLevel[levelId] ?? [];
  }

  /// Get lessons of a specific module
  List<Lesson> getLessonsForModule(String moduleId) {
    return _lessonsByModule[moduleId] ?? [];
  }

  /// Get completion status of a lesson
  bool isLessonCompleted(String lessonId) {
    return _progress?.completedLessonIds.contains(lessonId) ?? false;
  }

  /// Mark a lesson as completed and award XP
  Future<void> completeLesson(Lesson lesson) async {
    if (_progress == null) return;
    if (_progress!.completedLessonIds.contains(lesson.id)) return; // Already completed

    final updatedLessons = List<String>.from(_progress!.completedLessonIds)..add(lesson.id);
    final updatedXp = _progress!.xp + lesson.xpReward;

    // Daily streak calculations logic
    int newStreak = _progress!.streakCount;
    final today = DateTime.now();
    final lastActive = _progress!.lastActiveDate;

    if (lastActive == null) {
      newStreak = 1;
    } else {
      final difference = today.difference(lastActive).inDays;
      if (difference == 1) {
        newStreak += 1;
      } else if (difference > 1) {
        newStreak = 1; // Streak broken, reset
      }
      // If difference is 0 (same day), streak count remains unchanged
    }

    // Find the level this lesson belongs to
    String? currentLevelId;
    for (var lvl in _levels) {
      final modules = getModulesForLevel(lvl.id);
      final hasLesson = modules.any((m) => getLessonsForModule(m.id).any((l) => l.id == lesson.id));
      if (hasLesson) {
        currentLevelId = lvl.id;
        break;
      }
    }

    final updatedUnlockedLevels = List<String>.from(_progress!.unlockedLevelIds);
    if (currentLevelId != null) {
      final levelModules = getModulesForLevel(currentLevelId);
      bool isLevelComplete = true;
      for (var mod in levelModules) {
        final modLessons = getLessonsForModule(mod.id);
        for (var ml in modLessons) {
          if (ml.id != lesson.id && !updatedLessons.contains(ml.id)) {
            isLevelComplete = false;
            break;
          }
        }
        if (!isLevelComplete) break;
      }

      if (isLevelComplete) {
        final currentLvlIndex = _levels.indexWhere((l) => l.id == currentLevelId);
        if (currentLvlIndex != -1 && currentLvlIndex < _levels.length - 1) {
          final nextLevelId = _levels[currentLvlIndex + 1].id;
          if (!updatedUnlockedLevels.contains(nextLevelId)) {
            updatedUnlockedLevels.add(nextLevelId);
          }
        }
      }
    }

    // Add lesson concepts to review queue
    List<ReviewItem> updatedReviewQueue = List<ReviewItem>.from(_progress!.reviewQueue);
    for (var concept in lesson.concepts) {
      updatedReviewQueue = _spacedRepetitionService.addConceptToQueue(updatedReviewQueue, concept);
    }

    _progress = _progress!.copyWith(
      completedLessonIds: updatedLessons,
      xp: updatedXp,
      streakCount: newStreak,
      lastActiveDate: today,
      unlockedLevelIds: updatedUnlockedLevels,
      reviewQueue: updatedReviewQueue,
    );

    await _repository.saveStudentProgress(_progress!);
    notifyListeners();
  }

  /// Get all review items in queue
  List<ReviewItem> get reviewQueue => _progress?.reviewQueue ?? [];

  /// Get currently due review items
  List<ReviewItem> get dueReviewQueue {
    return _spacedRepetitionService.getDueItems(reviewQueue);
  }

  /// Record a spaced repetition attempt on a concept
  Future<void> recordReviewAttempt(String concept, bool isCorrect) async {
    if (_progress == null) return;
    
    final updatedQueue = _progress!.reviewQueue.map((item) {
      if (item.concept == concept) {
        return _spacedRepetitionService.recordAttempt(item, isCorrect);
      }
      return item;
    }).toList();

    _progress = _progress!.copyWith(reviewQueue: updatedQueue);
    await _repository.saveStudentProgress(_progress!);
    
    // Also update mastery value
    await updateMastery(concept, isCorrect);
    notifyListeners();
  }

  /// Update concept mastery score based on question attempt
  Future<void> updateMastery(String concept, bool isCorrect) async {
    if (_progress == null) return;

    final currentMastery = _progress!.conceptMastery[concept] ?? 50; // Neutral 50 is default
    int newMastery;

    if (isCorrect) {
      newMastery = (currentMastery + 10).clamp(0, 100);
    } else {
      newMastery = (currentMastery - 15).clamp(0, 100);
    }

    final updatedMastery = Map<String, int>.from(_progress!.conceptMastery);
    updatedMastery[concept] = newMastery;

    _progress = _progress!.copyWith(conceptMastery: updatedMastery);
    await _repository.saveStudentProgress(_progress!);
    notifyListeners();
  }

  /// Fetch questions for a lesson
  Future<List<Question>> getQuestionsForLesson(String lessonId) async {
    return await _repository.getQuestionsForLesson(lessonId);
  }

  /// Returns completion percentage of a Level (0.0 to 1.0)
  double getLevelCompletionPercentage(String levelId) {
    final modules = getModulesForLevel(levelId);
    if (modules.isEmpty) return 0.0;

    int totalLessons = 0;
    int completedLessons = 0;

    for (var module in modules) {
      final lessons = getLessonsForModule(module.id);
      totalLessons += lessons.length;
      for (var lesson in lessons) {
        if (isLessonCompleted(lesson.id)) {
          completedLessons++;
        }
      }
    }

    if (totalLessons == 0) return 0.0;
    return completedLessons / totalLessons;
  }

  /// Resets all student progress back to initial values
  Future<void> resetProgress() async {
    if (_progress == null) return;
    _progress = StudentProgress.initial(_progress!.name);
    await _repository.saveStudentProgress(_progress!);
    notifyListeners();
  }

  /// Overwrites current student progress (e.g. from a backup import)
  Future<void> importProgress(StudentProgress newProgress) async {
    _progress = newProgress;
    await _repository.saveStudentProgress(_progress!);
    notifyListeners();
  }

  /// Mark a lab as completed and award XP
  Future<void> completeLab(String labId, int xpReward) async {
    if (_progress == null) return;
    if (_progress!.completedLabIds.contains(labId)) return; // Already completed

    final updatedLabs = List<String>.from(_progress!.completedLabIds)..add(labId);
    final updatedXp = _progress!.xp + xpReward;

    _progress = _progress!.copyWith(
      completedLabIds: updatedLabs,
      xp: updatedXp,
    );

    await _repository.saveStudentProgress(_progress!);
    notifyListeners();
  }

  /// Checks if a lab is completed
  bool isLabCompleted(String labId) {
    return _progress?.completedLabIds.contains(labId) ?? false;
  }
}
