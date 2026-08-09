import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../learning/learning_controller.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  /// Evaluates whether this achievement is unlocked based on student progress
  bool isUnlocked(StudentProgress progress, LearningController controller) {
    switch (id) {
      case 'first_lesson':
        return progress.completedLessonIds.isNotEmpty;
      case 'seeker':
        return progress.completedLessonIds.length >= 5;
      case 'lvl1_complete':
        return _isLevelComplete(controller, 'level_01', progress);
      case 'lvl2_complete':
        return _isLevelComplete(controller, 'level_02', progress);
      case 'lvl5_complete':
        return _isLevelComplete(controller, 'level_05', progress);
      case 'xp_100':
        return progress.xp >= 100;
      case 'streak_3':
        return progress.streakCount >= 3;
      case 'mastery_expert':
        return progress.conceptMastery.values.any((val) => val >= 90);
      default:
        return false;
    }
  }

  bool _isLevelComplete(LearningController controller, String levelId, StudentProgress progress) {
    final modules = controller.getModulesForLevel(levelId);
    if (modules.isEmpty) return false;

    for (var mod in modules) {
      final lessons = controller.getLessonsForModule(mod.id);
      for (var les in lessons) {
        if (!progress.completedLessonIds.contains(les.id)) {
          return false;
        }
      }
    }
    return true;
  }
}

class AchievementService {
  final List<Achievement> achievements = [
    Achievement(
      id: 'first_lesson',
      title: 'First Command',
      description: 'Complete your first Ubuntu lesson.',
      icon: Icons.play_arrow_outlined,
      color: Colors.blue,
    ),
    Achievement(
      id: 'seeker',
      title: 'Knowledge Seeker',
      description: 'Complete at least 5 core lessons.',
      icon: Icons.auto_stories_outlined,
      color: Colors.teal,
    ),
    Achievement(
      id: 'lvl1_complete',
      title: 'Linux Beginner',
      description: 'Complete the entire Level 1 curriculum.',
      icon: Icons.verified_user_outlined,
      color: Colors.orange,
    ),
    Achievement(
      id: 'lvl2_complete',
      title: 'Command Runner',
      description: 'Complete all Level 2 CLI fundamentals.',
      icon: Icons.terminal_outlined,
      color: const Color(0xFFE95420), // Ubuntu Orange
    ),
    Achievement(
      id: 'lvl5_complete',
      title: 'Permission Master',
      description: 'Complete Level 5 permissions rules.',
      icon: Icons.vpn_key_outlined,
      color: Colors.purple,
    ),
    Achievement(
      id: 'xp_100',
      title: 'XP Collector',
      description: 'Earn a total score of 100 XP or higher.',
      icon: Icons.emoji_events_outlined,
      color: Colors.amber,
    ),
    Achievement(
      id: 'streak_3',
      title: 'Consistent Student',
      description: 'Maintain a learning streak of 3 days or more.',
      icon: Icons.local_fire_department_outlined,
      color: Colors.red,
    ),
    Achievement(
      id: 'mastery_expert',
      title: 'Concept Expert',
      description: 'Reach a mastery level of 90% or higher on any concept.',
      icon: Icons.psychology_outlined,
      color: Colors.indigo,
    ),
  ];
}
