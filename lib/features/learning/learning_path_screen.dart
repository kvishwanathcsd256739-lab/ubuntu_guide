import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../../domain/models/lab_models.dart';
import '../../services/learning/learning_controller.dart';
import '../lessons/lesson_screen.dart';
import 'lab_screen.dart';

class LearningPathScreen extends StatelessWidget {
  final LearningController controller;

  const LearningPathScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final levels = controller.levels;
        final progress = controller.progress;

        if (levels.isEmpty || progress == null) {
          return const Center(child: Text("No levels or progress found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24.0),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            final isUnlocked = progress.unlockedLevelIds.contains(level.id);
            final modules = controller.getModulesForLevel(level.id);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? theme.colorScheme.surface
                        : theme.colorScheme.surface.withOpacity(0.5),
                    border: Border.all(
                      color: isUnlocked
                          ? theme.colorScheme.outline
                          : theme.colorScheme.outline.withOpacity(0.5),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isUnlocked ? Icons.lock_open : Icons.lock,
                            color: isUnlocked ? const Color(0xFFE95420) : theme.hintColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              level.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: isUnlocked ? theme.textTheme.titleLarge?.color : theme.hintColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        level.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Modules list if unlocked
                if (isUnlocked)
                  ...modules.map((module) => _buildModuleSection(context, module, theme))
                else
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, bottom: 24.0),
                    child: Text(
                      "Complete previous levels to unlock modules.",
                      style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),

                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildModuleSection(BuildContext context, LinuxModule module, ThemeData theme) {
    final lessons = controller.getLessonsForModule(module.id);

    return Padding(
      padding: const EdgeInsets.only(left: 12.0, bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Module Title
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF77216F), // Aubergine bullet point
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                module.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 18.0),
            child: Text(
              module.description,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),

          // Lessons list
          Padding(
            padding: const EdgeInsets.only(left: 18.0),
            child: Column(
              children: lessons.map((lesson) {
                final isCompleted = controller.isLessonCompleted(lesson.id);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () {
                      // Navigate to LessonScreen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LessonScreen(
                            lesson: lesson,
                            controller: controller,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        border: Border.all(color: theme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lesson.title,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  children: lesson.concepts.map((concept) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.brightness == Brightness.dark
                                            ? const Color(0xFF2E2432)
                                            : const Color(0xFFF3F4F6),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        concept,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isCompleted ? Icons.check_circle : Icons.arrow_forward_ios,
                            color: isCompleted ? const Color(0xFFE95420) : theme.colorScheme.onSurface.withOpacity(0.5),
                            size: isCompleted ? 22 : 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          _buildLabsSection(context, module, theme),
        ],
      ),
    );
  }

  Widget _buildLabsSection(BuildContext context, LinuxModule module, ThemeData theme) {
    final labs = _getLabsForModule(module.id);
    if (labs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 18.0, top: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "PRACTICAL LAB CHALLENGES",
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF77216F),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Column(
            children: labs.map((lab) {
              final isCompleted = controller.isLabCompleted(lab.id);

              return Container(
                margin: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LabScreen(
                          lab: lab,
                          controller: controller,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: theme.brightness == Brightness.dark
                          ? const Color(0xFF1E1424)
                          : const Color(0xFFFAF5FC),
                      border: Border.all(
                        color: isCompleted ? Colors.green.withOpacity(0.5) : const Color(0xFF77216F).withOpacity(0.3),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.science_outlined, size: 16, color: Color(0xFF77216F)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      lab.title,
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF77216F),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lab.objective,
                                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isCompleted ? Icons.check_circle : Icons.arrow_forward_ios,
                          color: isCompleted ? Colors.green : const Color(0xFF77216F),
                          size: isCompleted ? 22 : 14,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<LinuxLab> _getLabsForModule(String moduleId) {
    if (moduleId == 'mod_02_1') {
      return [
        LinuxLab(
          id: 'lab_02',
          title: 'Lab Challenge: Structured Projects',
          scenario: 'You are setting up a development workspace for your new Python project. You need to create clean compartments for scripts.',
          objective: 'Create the directory path /home/student/projects/python and touch a new empty file main.py inside it.',
          hint: 'Use the "mkdir -p" command to create the folders, then "touch projects/python/main.py".',
        ),
      ];
    }
    if (moduleId == 'mod_04_1') {
      return [
        LinuxLab(
          id: 'lab_03',
          title: 'Lab Challenge: Clear the Logs',
          scenario: 'Your workspace download folder is cluttered with temporary log metrics. The file old_report.txt is taking up space.',
          objective: 'Delete the file /home/student/Downloads/old_report.txt permanently using the shell command prompt.',
          hint: 'Use the "rm" command targeting the Downloads folder: "rm Downloads/old_report.txt".',
        ),
      ];
    }
    if (moduleId == 'mod_05_1') {
      return [
        LinuxLab(
          id: 'lab_01',
          title: 'Lab Challenge: Make It Executable',
          scenario: 'A shell script setup.sh exists in your home directory, but trying to execute it returns permission denied.',
          objective: 'Modify the permissions of the file /home/student/setup.sh so the user owner has full permissions (rwx), the group has read and execute (r-x), and others have no permissions (750).',
          hint: 'Calculate the numeric permission sum (Owner 7, Group 5, Others 0 = 750) and run "chmod 750 setup.sh" or symbolically "chmod u=rwx,g=rx,o= setup.sh".',
        ),
      ];
    }
    return [];
  }
}
