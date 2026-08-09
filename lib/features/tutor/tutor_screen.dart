import 'package:flutter/material.dart';
import '../../services/ai/gemini_service.dart';

class TutorScreen extends StatefulWidget {
  final String? initialPrompt;

  const TutorScreen({super.key, this.initialPrompt});

  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool _hasKey = false;
  bool _isLoading = false;
  bool _isChecking = true;

  final List<Map<String, String>> _messages = [];
  final TextEditingController _keyInputController = TextEditingController();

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

    if (hasKey && widget.initialPrompt != null) {
      _sendMessage(widget.initialPrompt!);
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

    if (widget.initialPrompt != null) {
      _sendMessage(widget.initialPrompt!);
    }
  }

  Future<void> _sendMessage(String text) async {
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

  void _clearApiKey() async {
    await _geminiService.clearApiKey();
    setState(() {
      _hasKey = false;
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isChecking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_hasKey) {
      return _buildKeyConfigView(theme);
    }

    return _buildChatView(theme);
  }

  // --- API KEY CONFIG VIEW ---
  Widget _buildKeyConfigView(ThemeData theme) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.psychology,
                    size: 64,
                    color: Color(0xFFE95420),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Configure AI Tutor",
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "The smart tutor uses the Gemini 2.5 Flash model to answer your custom Linux and Ubuntu administration questions contextually.",
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "ENTER GEMINI API KEY",
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _keyInputController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: "AIzaSy...",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Don't have an API key? You can get a free developer key from Google AI Studio.",
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _saveApiKey,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE95420),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text("Enable AI Tutor"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- CHAT INTERFACE VIEW ---
  Widget _buildChatView(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ubuntu AI Tutor"),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Remove API Key?"),
                  content: const Text(
                    "This deletes your local Gemini API key, disabling the tutor query functions.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _clearApiKey();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text("Remove"),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.vpn_key_outlined),
            tooltip: "API Key Settings",
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Chat message list
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyStatePrompt(theme)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isUser = msg['role'] == 'user';
                        return _buildChatBubble(theme, msg['text'] ?? '', isUser, isDark);
                      },
                    ),
            ),

            if (_isLoading)
              const LinearProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
                minHeight: 2,
              ),

            // Quick command options
            if (_messages.isEmpty)
              _buildContextualSuggestions(theme),

            // Message typing bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.colorScheme.outline)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      decoration: InputDecoration(
                        hintText: "Ask about terminal parameters, systemd services, mounting...",
                        hintStyle: TextStyle(fontSize: 13, color: theme.hintColor),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyStatePrompt(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: Color(0xFF77216F),
            ),
            const SizedBox(height: 16),
            Text(
              "Start Chatting",
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Type a custom Linux administration question, or choose a quick question below.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextualSuggestions(ThemeData theme) {
    final options = [
      "Explain GRUB bootloader",
      "Why is permission 755 standard?",
      "Deconstruct tilde '~' paths",
      "What does systemd PID 1 do?",
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        itemBuilder: (context, index) {
          final text = options[index];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: ActionChip(
              onPressed: () => _sendMessage(text),
              label: Text(text, style: const TextStyle(fontSize: 12)),
              backgroundColor: theme.colorScheme.surface,
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatBubble(ThemeData theme, String text, bool isUser, bool isDark) {
    final bubbleBg = isUser
        ? (isDark ? const Color(0xFF2C2235) : const Color(0xFFF3F4F6))
        : (isDark ? const Color(0xFF1B0F20) : const Color(0xFFE6E0EC)); // Subtle Aubergine tints
    final bubbleText = isDark ? const Color(0xFFDFDBE2) : const Color(0xFF111111);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 640),
        decoration: BoxDecoration(
          color: bubbleBg,
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(8),
            topRight: const Radius.circular(8),
            bottomLeft: isUser ? const Radius.circular(8) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(8),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUser ? "YOU" : "UBUNTU SMART TUTOR",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: isUser ? const Color(0xFFE95420) : const Color(0xFF77216F),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              style: TextStyle(color: bubbleText, height: 1.4, fontSize: 13.5),
            ),
          ],
        ),
      ),
    );
  }
}
