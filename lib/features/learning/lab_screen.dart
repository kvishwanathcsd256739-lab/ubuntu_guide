import 'package:flutter/material.dart';
import '../../domain/models/lab_models.dart';
import '../../services/learning/learning_controller.dart';
import '../../services/terminal/terminal_session.dart';

class LabScreen extends StatefulWidget {
  final LinuxLab lab;
  final LearningController controller;

  const LabScreen({
    super.key,
    required this.lab,
    required this.controller,
  });

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  late final TerminalSession _session;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  bool _isHintVisible = false;
  int _historyIndex = -1;

  @override
  void initState() {
    super.initState();
    _session = TerminalSession();
    // Pre-initialize specific Lab setup conditions in the VFS
    LabVerifier.initializeLabState(widget.lab.id, _session.filesystem);

    // Initial terminal instruction banner
    _session.outputLines.add("");
    _session.outputLines.add("--- ACTIVE LAB CONTEXT STARTED ---");
    _session.outputLines.add("Objective: ${widget.lab.objective}");
    _session.outputLines.add("----------------------------------");
    _session.outputLines.add("");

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

  void _verifyLabSolution() async {
    final errorMsg = LabVerifier.verify(widget.lab.id, _session.filesystem);

    if (errorMsg == null) {
      // Lab complete: award XP
      await widget.controller.completeLab(widget.lab.id, widget.lab.xpReward);

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text("Verification Succeeded!"),
            ],
          ),
          content: Text(
            "Excellent! The virtual filesystem state successfully matches the objectives for this challenge.\n\n"
            "Awarded +${widget.lab.xpReward} XP!",
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Pop dialog
                Navigator.pop(context); // Pop LabScreen back to learning path
              },
              child: const Text("Return to Curriculum"),
            ),
          ],
        ),
      );
    } else {
      // Failed: show details
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: 8),
              Text("Verification Failed"),
            ],
          ),
          content: Text(errorMsg),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Keep Trying"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;
    final isDark = theme.brightness == Brightness.dark;

    final consoleBackground = isDark ? const Color(0xFF1E1022) : const Color(0xFF2C001E);
    final consoleTextColor = const Color(0xFFDFDBE2);

    final leftPanel = SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.lab.title,
                  style: theme.textTheme.headlineMedium?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Scenario
          Text("THE SCENARIO", style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(widget.lab.scenario, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
          const Divider(height: 32),

          // Objective
          Text("OBJECTIVES", style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE95420).withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE95420).withOpacity(0.3)),
            ),
            child: Text(
              widget.lab.objective,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
            ),
          ),
          const Divider(height: 32),

          // Hints Card
          GestureDetector(
            onTap: () {
              setState(() {
                _isHintVisible = !_isHintVisible;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outline),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Need a hint?", style: TextStyle(fontWeight: FontWeight.bold)),
                  Icon(_isHintVisible ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (_isHintVisible) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              color: theme.colorScheme.surface,
              child: Text(widget.lab.hint, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            ),
          ],
          const SizedBox(height: 32),

          // Action Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _verifyLabSolution,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.verified),
              label: const Text("Verify Lab Solution"),
            ),
          ),
        ],
      ),
    );

    final rightPanel = Column(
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
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                ],
              ),
              const Spacer(),
              Text(
                "student@ubuntu: ${_session.filesystem.getAbsolutePath(_session.currentNode)}",
                style: TextStyle(
                  color: consoleTextColor.withOpacity(0.8),
                  fontFamily: 'Courier',
                  fontSize: 11,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),

        // Terminal Output Screen
        Expanded(
          child: Container(
            color: consoleBackground,
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _session.outputLines.length + 1,
              itemBuilder: (context, index) {
                if (index == _session.outputLines.length) {
                  return _buildPromptRow(consoleTextColor);
                }

                final line = _session.outputLines[index];
                return _buildTerminalLine(line, consoleTextColor);
              },
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: isDesktop
            ? Row(
                children: [
                  Expanded(flex: 2, child: leftPanel),
                  const VerticalDivider(width: 1),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: rightPanel,
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(flex: 3, child: leftPanel),
                  const Divider(height: 1),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: rightPanel,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTerminalLine(String line, Color textColor) {
    final isPrompt = line.contains('student@ubuntu:');
    if (isPrompt) {
      final parts = line.split('\$ ');
      final promptPart = parts[0] + '\$ ';
      final commandPart = parts.sublist(1).join('\$ ');

      return Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'Courier', fontSize: 12),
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
          fontSize: 12,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildPromptRow(Color textCol) {
    final prefix = _session.promptPrefix;
    final userAndHost = prefix.split(':')[0];
    final activePath = prefix.split(':')[1].split('\$')[0];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'Courier', fontSize: 12),
            children: [
              TextSpan(
                text: userAndHost,
                style: const TextStyle(color: Color(0xFF87FF5F), fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ":", style: TextStyle(color: Colors.white)),
              TextSpan(
                text: activePath,
                style: const TextStyle(color: Color(0xFFE95420), fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: "\$ ", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Expanded(
          child: TextField(
            controller: _inputController,
            focusNode: _focusNode,
            style: TextStyle(color: textCol, fontFamily: 'Courier', fontSize: 12),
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
