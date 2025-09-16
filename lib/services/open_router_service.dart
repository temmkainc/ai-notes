import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenRouterService {
  final String apiKey;

  OpenRouterService({required this.apiKey});

  Future<String?> summarizeNote(String noteText) async {
    if (noteText.isEmpty) return null;

    final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final body = jsonEncode({
      "model": "gpt-4o-mini",
      "messages": [
        {
          "role": "system",
          "content":
              "You are a helpful assistant that helps to structure notes (you can use lists)",
        },
        {"role": "user", "content": "Structure this note: $noteText"},
      ],
      "temperature": 0.5,
      "max_tokens": 200,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final summary = data['choices'][0]['message']['content'] as String?;
        return summary?.trim();
      } else {
        print('OpenRouter API error: ${response.statusCode}');
        print(response.body);
        return null;
      }
    } catch (e) {
      print('Error calling OpenRouter: $e');
      return null;
    }
  }
}
