import 'package:flutter/material.dart';
import '../../services/ai/gemini_service.dart';

class AITutorBottomSheet extends StatefulWidget {
  final String contextTitle;
  final String initialPrompt;

  const AITutorBottomSheet({
    super.key,
    required this.contextTitle,
    required this.initialPrompt,
  });

  /// Opens the contextual AI Tutor bottom sheet
  static void show(BuildContext context, {required String contextTitle, required String initialPrompt}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AITutorBottomSheet(
        contextTitle: contextTitle,
        initialPrompt: initialPrompt,
      ),
    );
  }

  @override
  State<AITutorBottomSheet> createState() => _AITutorBottomSheetState();
}

class _AITutorBottomSheetState extends State<AITutorBottomSheet> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _chatController = TextEditingController();
  final TextEditingController _keyInputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _hasKey = false;
  bool _isLoading = false;
  bool _isChecking = true;
  final List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _checkApiKey();
  }

  Future<void> _checkApiKey() async {
    final hasKey = await _geminiService.hasApiKey();
    setState(() {
      _hasKey = hasKey;
      _isChecking = false;
    });

    if (hasKey) {
      _sendMessage(widget.initialPrompt, isAuto: true);
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _saveApiKey() async {
    final key = _keyInputController.text.trim();
    if (key.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    await _geminiService.saveApiKey(key);
    _keyInputController.clear();

    setState(() {
      _hasKey = true;
      _isLoading = false;
    });

    _sendMessage(widget.initialPrompt, isAuto: true);
  }

  Future<void> _sendMessage(String text, {bool isAuto = false}) async {
    final query = text.trim();
    if (query.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': query});
      _isLoading = true;
      _chatController.clear();
    });
    _scrollToBottom();

    try {
      final response = await _geminiService.askTutor(query);
      setState(() {
        _messages.add({'role': 'assistant', 'text': response});
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'text': "Error asking Gemini: ${e.toString().replaceAll("Exception:", "").trim()}"
        });
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return Container(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? const Color(0xFF1E1022) : const Color(0xFFFAF8FB),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.8,
      ),
      child: Column(
        children: [
          // Drag handle and title
          _buildHeader(theme),

          if (_isChecking)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (!_hasKey)
            Expanded(child: _buildKeyForm(theme))
          else ...[
            // Message List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return _buildBubble(theme, msg['text'] ?? '', isUser);
                },
              ),
            ),

            if (_isLoading)
              const LinearProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
                minHeight: 2,
              ),

            // Input Bar
            _buildInputBar(theme),
          ]
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology, color: Color(0xFF77216F)),
                  const SizedBox(width: 8),
                  Text(
                    "AI Help: ${widget.contextTitle}",
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyForm(ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enable Smart Help",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                "Save your Google Gemini API key to enable contextual lessons and terminal simulation explanations.",
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _keyInputController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "AIzaSy...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your key is saved locally in private app storage.",
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveApiKey,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE95420)),
                  child: const Text("Save and Ask Tutor"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(ThemeData theme, String text, bool isUser) {
    final isDark = theme.brightness == Brightness.dark;
    final bubbleBg = isUser
        ? (isDark ? const Color(0xFF2C2235) : const Color(0xFFF3F4F6))
        : (isDark ? const Color(0xFF1B0F20) : const Color(0xFFE6E0EC));

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: bubbleBg,
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUser ? "YOU" : "AI TUTOR",
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: isUser ? const Color(0xFFE95420) : const Color(0xFF77216F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(height: 1.3, fontSize: 13, color: isDark ? const Color(0xFFDFDBE2) : Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _chatController,
              decoration: const InputDecoration(
                hintText: "Type custom follow-up question...",
                hintStyle: TextStyle(fontSize: 13),
                border: InputBorder.none,
              ),
              onSubmitted: (text) => _sendMessage(text),
            ),
          ),
          IconButton(
            onPressed: () => _sendMessage(_chatController.text),
            icon: const Icon(Icons.send, color: Color(0xFFE95420)),
          ),
        ],
      ),
    );
  }
}
