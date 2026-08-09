import '../models/learning_models.dart';

abstract class LearningRepository {
  /// Fetch all curriculum levels
  Future<List<LinuxLevel>> getLevels();

  /// Fetch all modules belonging to a specific level
  Future<List<LinuxModule>> getModules(String levelId);

  /// Fetch all lessons belonging to a specific module
  Future<List<Lesson>> getLessons(String moduleId);

  /// Fetch a single lesson by ID
  Future<Lesson?> getLesson(String lessonId);

  /// Fetch test questions for a specific lesson
  Future<List<Question>> getQuestionsForLesson(String lessonId);

  /// Fetch the current student's progress
  Future<StudentProgress> getStudentProgress();

  /// Save progress to local storage
  Future<void> saveStudentProgress(StudentProgress progress);
}
