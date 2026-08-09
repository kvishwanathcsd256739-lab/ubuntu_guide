import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../../services/learning/learning_controller.dart';
import '../learning/learning_path_screen.dart';

class HomeScreen extends StatelessWidget {
  final LearningController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final progress = controller.progress;
        if (progress == null) {
          return const Scaffold(
            body: Center(child: Text("Unable to load student progress")),
          );
        }

        // Calculate the next incomplete lesson dynamically
        Lesson? nextLesson;
        for (var level in controller.levels) {
          for (var module in controller.getModulesForLevel(level.id)) {
            for (var lesson in controller.getLessonsForModule(module.id)) {
              if (!controller.isLessonCompleted(lesson.id)) {
                nextLesson = lesson;
                break;
              }
            }
            if (nextLesson != null) break;
          }
          if (nextLesson != null) break;
        }

        final dueCount = controller.dueReviewQueue.length;

        // Dashboard widgets
        final welcomeHeader = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome back, ${progress.name}",
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "Keep up the momentum. Below is your personalized study agenda for today.",
              style: theme.textTheme.bodyMedium,
            ),
          ],
        );

        final statsRow = Row(
          children: [
            _buildStatCard(
              context,
              icon: Icons.local_fire_department,
              iconColor: const Color(0xFFE95420),
              value: "${progress.streakCount} Days",
              label: "Current Streak",
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              context,
              icon: Icons.star_border,
              iconColor: Colors.amber,
              value: "${progress.xp} XP",
              label: "Earned Points",
            ),
          ],
        );

        // Core Learning Card
        final currentLevel = controller.levels.isNotEmpty ? controller.levels.first : null;
        final levelProgress = currentLevel != null
            ? controller.getLevelCompletionPercentage(currentLevel.id)
            : 0.0;

        final currentLearningCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "CONTINUE YOUR JOURNEY",
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: const Color(0xFFE95420),
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      "${(levelProgress * 100).toInt()}% Complete",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  currentLevel?.title ?? "Linux Basics",
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  currentLevel?.description ?? "Learn the fundamental concepts of Linux, open source, and web servers.",
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: levelProgress,
                  backgroundColor: theme.brightness == Brightness.dark
                      ? const Color(0xFF2E2432)
                      : const Color(0xFFE5E7EB),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to learning path screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Scaffold(
                            appBar: AppBar(title: const Text("Learning Path")),
                            body: LearningPathScreen(controller: controller),
                          ),
                        ),
                      );
                    },
                    child: const Text("Continue Learning"),
                  ),
                ),
              ],
            ),
          ),
        );

        final dailyPlanCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TODAY'S AGENDA",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildAgendaItem(
                  context,
                  isDone: nextLesson == null,
                  title: nextLesson != null
                      ? "Study: ${nextLesson.title}"
                      : "Core lessons completed!",
                  subtitle: nextLesson != null
                      ? "Unlock new concepts and earn XP"
                      : "You've finished the core curriculum!",
                ),
                const Divider(height: 24),
                _buildAgendaItem(
                  context,
                  isDone: progress.xp >= 15,
                  title: "Earn today's XP target",
                  subtitle: "Complete lessons and quizzes to reach 15 XP",
                ),
                const Divider(height: 24),
                _buildAgendaItem(
                  context,
                  isDone: dueCount == 0,
                  title: dueCount > 0
                      ? "Review $dueCount concept card(s)"
                      : "Memory reviews complete!",
                  subtitle: dueCount > 0
                      ? "Practice spaced repetition active recall"
                      : "Your memory is sharp today!",
                ),
              ],
            ),
          ),
        );

        final weakConceptsCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TOPIC MASTERY",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (progress.conceptMastery.isEmpty)
                  Text(
                    "No mastery records available yet. Complete lessons and attempt quizzes to populate data.",
                    style: theme.textTheme.bodyMedium,
                  )
                else
                  ...progress.conceptMastery.entries.map((entry) {
                    final mastery = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "$mastery%",
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: mastery >= 70 ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: mastery / 100,
                            backgroundColor: theme.brightness == Brightness.dark
                                ? const Color(0xFF2E2432)
                                : const Color(0xFFE5E7EB),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              mastery >= 70 ? Colors.green : Colors.orange,
                            ),
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        );

        // Responsive grid builder
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  welcomeHeader,
                  const SizedBox(height: 24),
                  statsRow,
                  const SizedBox(height: 24),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              currentLearningCard,
                              const SizedBox(height: 24),
                              dailyPlanCard,
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 2,
                          child: weakConceptsCard,
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        currentLearningCard,
                        const SizedBox(height: 24),
                        dailyPlanCard,
                        const SizedBox(height: 24),
                        weakConceptsCard,
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgendaItem(
    BuildContext context, {
    required bool isDone,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          isDone ? Icons.check_circle : Icons.circle_outlined,
          color: isDone ? const Color(0xFFE95420) : theme.colorScheme.outline,
          size: 22,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                  color: isDone ? theme.textTheme.bodyMedium?.color : theme.textTheme.bodyLarge?.color,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
