import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static const String _keyName = 'ubuntu_smart_tutor_gemini_api_key';

  /// Saves the user's Gemini API key locally
  Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, key);
  }

  /// Retrieves the locally stored Gemini API key
  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName);
  }

  /// Checks if an API key is currently saved
  Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.trim().isNotEmpty;
  }

  /// Clear stored key
  Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
  }

  /// Sends prompt to Gemini API and returns response
  Future<String> askTutor(String prompt, {String? contextualSystemPrompt}) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw Exception("Gemini API Key is missing. Please configure it in your profile settings.");
    }

    final systemInstruction = contextualSystemPrompt ??
        "You are Ubuntu Smart Tutor, an expert Linux system administrator and teacher. "
            "You explain Linux, Bash shell commands, permissions, directory maps, and network configs "
            "in simple terms suitable for a beginner. Always format your responses using clean, structured "
            "Markdown. Use monospaced blocks for commands. Keep explanations short, clear, and direct. "
            "Do not use emoji clutters. Use a professional, technical developer tone.";

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'systemInstruction': {
          'parts': [
            {'text': systemInstruction}
          ]
        }
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final candidates = jsonResponse['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final parts = candidates[0]['content']?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          return parts[0]['text'] ?? "No text content returned.";
        }
      }
      return "Response parsed empty.";
    } else {
      final Map<String, dynamic> errJson = json.decode(response.body);
      final errMsg = errJson['error']?['message'] ?? 'Status Code ${response.statusCode}';
      throw Exception("Gemini API Request failed: $errMsg");
    }
  }
}
