import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/models/learning_models.dart';
import '../../services/learning/learning_controller.dart';
import '../tutor/ai_tutor_bottom_sheet.dart';
import 'question_screen.dart';

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  final LearningController controller;

  const LessonScreen({
    super.key,
    required this.lesson,
    required this.controller,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final ScrollController _scrollController;
  bool _hasReachedBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // If lesson has no scroll requirement or is small, enable completion button immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.position.maxScrollExtent <= 0) {
        setState(() {
          _hasReachedBottom = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 20) {
      if (!_hasReachedBottom) {
        setState(() {
          _hasReachedBottom = true;
        });
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Command copied to clipboard"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lesson = widget.lesson;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology_outlined),
            tooltip: "Ask AI Tutor",
            onPressed: () {
              final contextText = lesson.sections.isNotEmpty ? lesson.sections[0].body : '';
              AITutorBottomSheet.show(
                context,
                contextTitle: lesson.title,
                initialPrompt: "I am studying the lesson '${lesson.title}'. "
                    "Section Context: '$contextText'. "
                    "Please briefly summarize the core problem and explain why we use this concept in Linux.",
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Concept tags header
                    Wrap(
                      spacing: 6,
                      children: lesson.concepts.map((concept) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF2E2432)
                                : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            concept,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.brightness == Brightness.dark ? const Color(0xFFE95420) : theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Lesson sections
                    ...lesson.sections.map((section) => _buildSection(section, theme)),

                    const SizedBox(height: 40),
                  ],
                ),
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
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Exit Lesson"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _hasReachedBottom ? _onCompletePressed : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _hasReachedBottom ? const Color(0xFFE95420) : theme.colorScheme.outline.withOpacity(0.5),
                    ),
                    child: Text(_hasReachedBottom ? "Take Quiz" : "Scroll to Read"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onCompletePressed() async {
    final questions = await widget.controller.getQuestionsForLesson(widget.lesson.id);

    if (!mounted) return;

    if (questions.isNotEmpty) {
      // Navigate to QuestionScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuestionScreen(
            questions: questions,
            lesson: widget.lesson,
            controller: widget.controller,
          ),
        ),
      );
    } else {
      // Complete lesson directly if there are no questions
      await widget.controller.completeLesson(widget.lesson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Completed: ${widget.lesson.title}! Earned +${widget.lesson.xpReward} XP"),
          duration: const Duration(seconds: 3),
        ),
      );
      Navigator.pop(context);
    }
  }

  Widget _buildSection(LessonSection section, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section.heading.isNotEmpty) ...[
            Text(
              section.heading,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            section.body,
            style: theme.textTheme.bodyLarge,
          ),

          // Render Code Snippet if present (Matte Terminal style)
          if (section.codeSnippet != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF0F0B11)
                    : const Color(0xFF1F1823), // Dark matte prompt
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF2E2432)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      section.codeSnippet!,
                      style: const TextStyle(
                        fontFamily: 'Courier', // Standard monospace
                        color: Color(0xFFF3F4F6),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: Color(0xFF9CA3AF), size: 18),
                    onPressed: () => _copyToClipboard(section.codeSnippet!),
                  ),
                ],
              ),
            ),
          ],

          // Render Tip if present (GitHub alerts styling)
          if (section.tip != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF1E293B).withOpacity(0.2)
                    : const Color(0xFFEFF6FF),
                border: Border(
                  left: BorderSide(
                    color: Colors.blue.shade600,
                    width: 4,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade600, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.tip!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.brightness == Brightness.dark ? const Color(0xFFD1D5DB) : theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Render Warning if present
          if (section.warning != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF7C2D12).withOpacity(0.15)
                    : const Color(0xFFFFF7ED),
                border: Border(
                  left: BorderSide(
                    color: Colors.amber.shade700,
                    width: 4,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_outlined, color: Colors.amber.shade700, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.warning!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.brightness == Brightness.dark ? const Color(0xFFD1D5DB) : theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
