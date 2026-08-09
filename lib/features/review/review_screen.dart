import 'package:flutter/material.dart';
import '../../domain/models/learning_models.dart';
import '../../services/learning/learning_controller.dart';

class ReviewScreen extends StatefulWidget {
  final LearningController controller;

  const ReviewScreen({super.key, required this.controller});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _isSessionActive = false;
  List<ReviewItem> _dueItems = [];
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool? _selectedAnswerCorrect;

  // Track results
  int _correctCount = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            _dueItems = widget.controller.dueReviewQueue;

            if (_isSessionActive) {
              return _buildSessionView(theme);
            }

            return _buildDashboardView(theme);
          },
        ),
      ),
    );
  }

  // --- REVIEW DASHBOARD VIEW ---
  Widget _buildDashboardView(ThemeData theme) {
    final allQueue = widget.controller.reviewQueue;
    final dueCount = _dueItems.length;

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
            "Verify your memory of previously learned Linux concepts.",
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 56,
                    color: dueCount > 0 ? const Color(0xFFE95420) : theme.hintColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dueCount > 0 ? "Review Session Due" : "All Caught Up!",
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dueCount > 0
                        ? "You have $dueCount concept card(s) ready for review today. Active recall strengthens memory pathways."
                        : "You have reviewed all active concepts. Complete more lessons to add new concepts to your queue.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: dueCount > 0 ? _startReviewSession : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dueCount > 0 ? const Color(0xFFE95420) : theme.colorScheme.outline.withOpacity(0.3),
                      ),
                      child: Text(dueCount > 0 ? "Start Review ($dueCount Cards)" : "No Reviews Due"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Leitner box overview
          Text(
            "YOUR LEITNER BOXES",
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              final boxNum = index + 1;
              final itemsInBox = allQueue.where((item) => item.box == boxNum).toList();
              final intervalDays = _getBoxInterval(boxNum);

              return Container(
                margin: const EdgeInsets.only(bottom: 12.0),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(color: theme.colorScheme.outline),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Box $boxNum (Review every $intervalDays days)",
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          itemsInBox.isEmpty
                              ? "Empty box"
                              : "${itemsInBox.length} concept(s): ${itemsInBox.map((e) => e.concept).join(', ')}",
                          style: theme.textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: itemsInBox.isEmpty
                            ? theme.colorScheme.outline.withOpacity(0.2)
                            : const Color(0xFF77216F).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${itemsInBox.length}",
                        style: TextStyle(
                          color: itemsInBox.isEmpty ? theme.hintColor : const Color(0xFF77216F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  int _getBoxInterval(int box) {
    if (box == 1) return 1;
    if (box == 2) return 3;
    if (box == 3) return 7;
    if (box == 4) return 14;
    return 30;
  }

  // --- REVIEW ACTIVE SESSION VIEW ---
  Widget _buildSessionView(ThemeData theme) {
    if (_currentIndex >= _dueItems.length) {
      return _buildSessionSummaryView(theme);
    }

    final currentItem = _dueItems[_currentIndex];
    final progressVal = (_currentIndex + 1) / _dueItems.length;

    return Column(
      children: [
        // Progress indicator
        LinearProgressIndicator(
          value: progressVal,
          backgroundColor: theme.colorScheme.outline.withOpacity(0.3),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
          minHeight: 4,
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Card ${_currentIndex + 1} of ${_dueItems.length}",
                style: theme.textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: _endReviewSession,
                child: const Text("Exit Session", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),

        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Card(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 300),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Concept Label
                      Text(
                        "CONCEPT",
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: const Color(0xFFE95420),
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentItem.concept,
                        style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 24),

                      // Card Content (Front vs Back)
                      if (!_isFlipped) ...[
                        Text(
                          "Try to define this concept mentally. Think about:\n"
                          "• What does it stand for?\n"
                          "• Why do we use it in Linux?\n"
                          "• What is an analogy or command associated with it?",
                          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isFlipped = true;
                            });
                          },
                          icon: const Icon(Icons.flip),
                          label: const Text("Show Answer / Flip Card"),
                        ),
                      ] else ...[
                        Text(
                          "Mastery Standard Reference Explanation:",
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildConceptExplanation(currentItem.concept, theme),
                        const SizedBox(height: 40),
                        Text(
                          "Did you recall this correctly?",
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _submitAttempt(currentItem.concept, false),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.red, width: 1),
                                  foregroundColor: Colors.red,
                                ),
                                icon: const Icon(Icons.close),
                                label: const Text("Incorrect"),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _submitAttempt(currentItem.concept, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.check),
                                label: const Text("Correct"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- DYNAMIC CONCEPT REFERENCE ---
  Widget _buildConceptExplanation(String concept, ThemeData theme) {
    String desc = "Concept details are populated in lessons.";
    if (concept == "Linux OS") {
      desc = "The open-source Unix-like operating system kernel built collaboratively by thousands of developers under the GPL license.";
    } else if (concept == "Kernel") {
      desc = "The central bridge between computer software and physical hardware. Runs in Kernel Space and manages CPU, RAM, and storage disks.";
    } else if (concept == "GNU") {
      desc = "The collection of core user-space command utilities, compilers, and shells which wrapped around the Linux kernel to create a functional system.";
    } else if (concept == "Terminal") {
      desc = "The visual screen prompt interface (CLI) that takes text lines and passes them to the shell interpreter.";
    } else if (concept == "Shell") {
      desc = "The command interpreter program (like Bash) that runs user instructions and coordinates system calls with the kernel.";
    } else if (concept == "pwd") {
      desc = "Print Working Directory. Outputs the absolute path from root / indicating where your command prompt is currently standing.";
    } else if (concept == "ls") {
      desc = "List directory contents. Options like -l show lists in detail, while -a includes hidden files starting with a dot.";
    } else if (concept == "cd") {
      desc = "Change Directory. Relocates your current terminal shell context to another path in the file system tree.";
    } else if (concept == "chmod") {
      desc = "Change Mode. Modifies read, write, and execute permissions on files and directories symbolically (u+x) or octally (755).";
    }

    return Text(
      desc,
      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
      textAlign: TextAlign.center,
    );
  }

  // --- REVIEW SESSION SUMMARY ---
  Widget _buildSessionSummaryView(ThemeData theme) {
    final total = _dueItems.length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 64,
                ),
                const SizedBox(height: 20),
                Text(
                  "Session Completed!",
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  "You recalled $_correctCount out of $total concepts correctly. "
                  "Spaced repetition algorithms have shifted reviewed cards to new interval boxes.",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _endReviewSession,
                  child: const Text("Return to Dashboard"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startReviewSession() {
    setState(() {
      _isSessionActive = true;
      _currentIndex = 0;
      _isFlipped = false;
      _correctCount = 0;
      _selectedAnswerCorrect = null;
    });
  }

  void _submitAttempt(String concept, bool isCorrect) async {
    await widget.controller.recordReviewAttempt(concept, isCorrect);
    if (isCorrect) {
      _correctCount++;
    }
    setState(() {
      _isFlipped = false;
      _currentIndex++;
    });
  }

  void _endReviewSession() {
    setState(() {
      _isSessionActive = false;
    });
  }
}
