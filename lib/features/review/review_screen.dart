import 'package:flutter/material.dart';
import '../../services/learning/learning_controller.dart';

class ReviewScreen extends StatelessWidget {
  final LearningController controller;

  const ReviewScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final progress = controller.progress;
            final completedCount = progress?.completedLessonIds.length ?? 0;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Spaced Repetition Review",
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Reinforce your knowledge of previously learned Linux concepts.",
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 48,
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFFE95420)
                                : theme.hintColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Ready for Review Today",
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            completedCount > 0
                                ? "You have completed $completedCount lesson(s). You can review their concepts using active recall flashcards."
                                : "No completed lessons yet. Explore the learning path and finish lessons to populate your review schedule.",
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: completedCount > 0
                                  ? () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("Spaced Repetition engine will be fully completed in Milestone 3."),
                                        ),
                                      );
                                    }
                                  : null,
                              child: const Text("Start Review Session"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    "Spaced Repetition Model",
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Our system tracks your quiz scores and dynamically adjusts the scheduling intervals for each concept:\n\n"
                    "• Strong topics (Score > 90%): Reviewed every 14–30 days.\n"
                    "• Learning topics (Score 50–70%): Reviewed every 3 days.\n"
                    "• Weak topics (Score < 40%): Reviewed daily.",
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
