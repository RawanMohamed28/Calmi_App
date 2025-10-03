import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String apiKey = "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";
  final String baseUrl = "https://openrouter.ai/api/v1/chat/completions";

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "openai/gpt-3.5-turbo", 
          "messages": [
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": userMessage},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"] ?? "⚠️ No reply";
      } else {
        return "⚠️ Error: ${response.statusCode}\n${response.body}";
      }
    } catch (e) {
      return "⚠️ Exception: $e";
    }
  }

  Future<String> analyzeJournal(String text) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "openai/gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content":
                """
You are an advanced emotion classifier. 
Read the full journal text carefully, understand the overall meaning and emotional state of the user, 
and classify it into only ONE of these categories: Happy, Sad, Calm, or Stressed. 
Always answer with exactly one word: Happy, Sad, Calm, or Stressed.
"""
            },
            {"role": "user", "content": text},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data["choices"][0]["message"]["content"];
        return result.trim();
      } else {
        return "⚠️ Error: ${response.statusCode}\n${response.body}";
      }
    } catch (e) {
      return "⚠️ Exception: $e";
    }
  }
}
