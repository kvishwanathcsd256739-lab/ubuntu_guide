import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../../services/learning/learning_controller.dart';

class QuestionScreen extends StatefulWidget {
  final List<Question> questions;
  final Lesson lesson;
  final LearningController controller;

  const QuestionScreen({
    super.key,
    required this.questions,
    required this.lesson,
    required this.controller,
  });

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _isChecked = false;
  bool _isCorrect = false;

  int _correctCount = 0;

  void _onOptionSelected(String option) {
    if (_isChecked) return; // Prevent change after checking
    setState(() {
      _selectedAnswer = option;
    });
  }

  void _checkAnswer() {
    if (_selectedAnswer == null || _isChecked) return;

    final question = widget.questions[_currentIndex];
    final isCorrect = question.correctAnswers.contains(_selectedAnswer);

    setState(() {
      _isChecked = true;
      _isCorrect = isCorrect;
      if (isCorrect) {
        _correctCount++;
      }
    });

    // Update mastery in controller
    widget.controller.updateMastery(question.concept, isCorrect);
  }

  void _nextQuestion() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _isChecked = false;
        _isCorrect = false;
      });
    } else {
      _showResultsSummary();
    }
  }

  void _showResultsSummary() {
    final theme = Theme.of(context);
    final total = widget.questions.length;
    final scorePercent = ((_correctCount / total) * 100).toInt();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Quiz Complete"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "You scored $_correctCount out of $total questions.",
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Text(
                "Accuracy: $scorePercent%",
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scorePercent >= 70 ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Completing this quiz will award you the XP points and complete the lesson.",
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                // Award XP and complete lesson
                await widget.controller.completeLesson(widget.lesson);
                if (!context.mounted) return;
                // Pop dialogue
                Navigator.pop(context);
                // Pop to learning path
                Navigator.pop(context);
              },
              child: const Text("Complete Lesson"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = widget.questions[_currentIndex];
    final progressVal = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text("Quiz: ${widget.lesson.title}"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Confirm exit dialog
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Cancel Quiz?"),
                content: const Text("Your progress in this quiz will not be saved."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Continue Quiz"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Pop dialog
                      Navigator.pop(context); // Exit quiz back to lesson
                    },
                    child: const Text("Exit"),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progressVal,
            backgroundColor: theme.colorScheme.outline.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
            minHeight: 4,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Concept Info
                  Row(
                    children: [
                      Icon(Icons.psychology_outlined, size: 18, color: theme.hintColor),
                      const SizedBox(width: 6),
                      Text(
                        "Concept: ${question.concept}",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Question text
                  Text(
                    question.questionText,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Options list
                  ...question.options.map((option) {
                    final isSelected = _selectedAnswer == option;
                    Color cardBorderColor = theme.colorScheme.outline;
                    Color cardBgColor = theme.colorScheme.surface;

                    if (isSelected) {
                      cardBorderColor = const Color(0xFFE95420);
                    }

                    if (_isChecked) {
                      final isCorrectOption = question.correctAnswers.contains(option);
                      if (isCorrectOption) {
                        cardBorderColor = Colors.green;
                        cardBgColor = Colors.green.withOpacity(0.05);
                      } else if (isSelected) {
                        cardBorderColor = Colors.red;
                        cardBgColor = Colors.red.withOpacity(0.05);
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: InkWell(
                        onTap: () => _onOptionSelected(option),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: cardBgColor,
                            border: Border.all(color: cardBorderColor, width: isSelected || _isChecked ? 1.5 : 1.0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (_isChecked) ...[
                                if (question.correctAnswers.contains(option))
                                  const Icon(Icons.check_circle, color: Colors.green, size: 20)
                                else if (isSelected)
                                  const Icon(Icons.cancel, color: Colors.red, size: 20)
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Feedback Panel (Success / Error alerts)
                  if (_isChecked) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isCorrect
                            ? Colors.green.withOpacity(0.05)
                            : Colors.red.withOpacity(0.05),
                        border: Border.all(
                          color: _isCorrect ? Colors.green : Colors.red,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _isCorrect ? Icons.check_circle_outline : Icons.error_outline,
                                color: _isCorrect ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isCorrect ? "Correct!" : "Incorrect",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: _isCorrect ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            question.explanation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Action Panel
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedAnswer == null
                    ? null
                    : (_isChecked ? _nextQuestion : _checkAnswer),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedAnswer == null
                      ? theme.colorScheme.outline.withOpacity(0.3)
                      : const Color(0xFFE95420),
                ),
                child: Text(_isChecked ? "Next Question" : "Check Answer"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
