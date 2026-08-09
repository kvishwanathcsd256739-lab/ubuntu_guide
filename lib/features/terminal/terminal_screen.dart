import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/terminal/terminal_session.dart';
import '../tutor/ai_tutor_bottom_sheet.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TerminalSession _session = TerminalSession();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  int _historyIndex = -1;

  @override
  void initState() {
    super.initState();
    // Maintain focus on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitCommand() {
    final text = _inputController.text;
    if (text.isEmpty) return;

    setState(() {
      _session.execute(text);
      _inputController.clear();
      _historyIndex = -1;
    });

    _scrollToBottom();
    _focusNode.requestFocus();
  }

  void _handleHistoryUp() {
    final history = _session.commandHistory;
    if (history.isEmpty) return;

    setState(() {
      if (_historyIndex == -1) {
        _historyIndex = history.length - 1;
      } else if (_historyIndex > 0) {
        _historyIndex--;
      }
      _inputController.text = history[_historyIndex];
      _inputController.selection = TextSelection.fromPosition(
        TextPosition(offset: _inputController.text.length),
      );
    });
  }

  void _handleHistoryDown() {
    final history = _session.commandHistory;
    if (history.isEmpty || _historyIndex == -1) return;

    setState(() {
      if (_historyIndex < history.length - 1) {
        _historyIndex++;
        _inputController.text = history[_historyIndex];
      } else {
        _historyIndex = -1;
        _inputController.clear();
      }
      _inputController.selection = TextSelection.fromPosition(
        TextPosition(offset: _inputController.text.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Terminal colors matching Ubuntu theme style
    final consoleBackground = isDark ? const Color(0xFF1E1022) : const Color(0xFF2C001E); // Ubuntu Aubergine
    final consoleTextColor = const Color(0xFFDFDBE2); // Matte light-grey
    final greenPromptColor = const Color(0xFF87FF5F); // Bold green hostname
    final orangePromptColor = const Color(0xFFE95420); // Ubuntu Orange directory

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Terminal Sandbox",
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Practice standard commands in a risk-free virtual shell.",
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          final history = _session.commandHistory;
                          final lastCmd = history.isNotEmpty ? history.last : '';
                          AITutorBottomSheet.show(
                            context,
                            contextTitle: "Terminal Command",
                            initialPrompt: lastCmd.isNotEmpty
                                ? "Explain what the command '$lastCmd' does in Ubuntu Linux and detail how its output works."
                                : "How do I start running commands in the Ubuntu terminal? What are the first commands I should try?",
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF77216F), // Aubergine
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.psychology, size: 16),
                        label: const Text("Explain Command"),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _session.filesystem.resetToDefault();
                            _session.outputLines.add("--- Virtual Filesystem Reset Back to Default ---");
                          });
                          _scrollToBottom();
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text("Reset VFS"),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Console Terminal Window
              Expanded(
                child: KeyboardListener(
                  focusNode: FocusNode(), // transient key focus
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent) {
                      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                        _handleHistoryUp();
                      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                        _handleHistoryDown();
                      }
                    }
                  },
                  child: GestureDetector(
                    onTap: () {
                      _focusNode.requestFocus();
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: consoleBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.colorScheme.outline),
                      ),
                      child: Column(
                        children: [
                          // Custom Window Top bar
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0F0B11) : const Color(0xFF1B0013),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8),
                              ),
                            ),
                            child: Row(
                              children: [
                                // Mock window controls buttons
                                Row(
                                  children: [
                                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                                    const SizedBox(width: 6),
                                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle)),
                                    const SizedBox(width: 6),
                                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  "student@ubuntu: ${_session.filesystem.getAbsolutePath(_session.currentNode)}",
                                  style: TextStyle(
                                    color: consoleTextColor.withOpacity(0.8),
                                    fontFamily: 'Courier',
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                              ],
                            ),
                          ),

                          // Terminal Text Screen
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: ListView.builder(
                                controller: _scrollController,
                                itemCount: _session.outputLines.length + 1,
                                itemBuilder: (context, index) {
                                  // Reached end: render input prompt
                                  if (index == _session.outputLines.length) {
                                    return _buildPromptRow(
                                      greenPromptColor,
                                      orangePromptColor,
                                      consoleTextColor,
                                    );
                                  }

                                  final line = _session.outputLines[index];
                                  return _buildTerminalLine(line, consoleTextColor);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTerminalLine(String line, Color textColor) {
    // Custom highlights for matching prompts in log output
    final isPrompt = line.contains('student@ubuntu:');
    if (isPrompt) {
      final parts = line.split('\$ ');
      final promptPart = parts[0] + '\$ ';
      final commandPart = parts.sublist(1).join('\$ ');

      return Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'Courier', fontSize: 13),
            children: [
              TextSpan(
                text: promptPart.split(':')[0],
                style: const TextStyle(color: Color(0xFF87FF5F), fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ":", style: TextStyle(color: Colors.white)),
              TextSpan(
                text: promptPart.split(':')[1].split('\$')[0],
                style: const TextStyle(color: Color(0xFFE95420), fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: "\$ ", style: TextStyle(color: Colors.white)),
              TextSpan(
                text: commandPart,
                style: TextStyle(color: textColor),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        line,
        style: TextStyle(
          color: textColor,
          fontFamily: 'Courier',
          fontSize: 13,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildPromptRow(Color greenPrompt, Color orangePrompt, Color textCol) {
    final prefix = _session.promptPrefix;
    final userAndHost = prefix.split(':')[0];
    final activePath = prefix.split(':')[1].split('\$')[0];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'Courier', fontSize: 13),
            children: [
              TextSpan(
                text: userAndHost,
                style: TextStyle(color: greenPrompt, fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ":", style: TextStyle(color: Colors.white)),
              TextSpan(
                text: activePath,
                style: TextStyle(color: orangePrompt, fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: "\$ ", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Expanded(
          child: TextField(
            controller: _inputController,
            focusNode: _focusNode,
            autofocus: true,
            style: TextStyle(color: textCol, fontFamily: 'Courier', fontSize: 13),
            cursorColor: textCol,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
            ),
            onSubmitted: (_) => _submitCommand(),
          ),
        ),
      ],
    );
  }
}
