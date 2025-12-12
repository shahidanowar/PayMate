import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // Using Gemini API - user will need to provide their API key
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  String? _apiKey;

  void setApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  Future<String> chat(String message, {String? transactionContext}) async {
    if (!hasApiKey) {
      return 'Please set your Gemini API key in Settings to use AI features.';
    }

    try {
      final systemPrompt =
          '''You are PayMate AI, a helpful financial assistant for a personal expense tracking app.
You help users understand their spending patterns, provide budgeting advice, and answer questions about their finances.
Be concise, friendly, and provide actionable insights.

${transactionContext != null ? 'Here is the user\'s recent transaction data:\n$transactionContext' : ''}''';

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': '$systemPrompt\n\nUser: $message'},
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        return text ?? 'I couldn\'t generate a response. Please try again.';
      } else {
        final error = jsonDecode(response.body);
        return 'Error: ${error['error']?['message'] ?? 'Failed to get response'}';
      }
    } catch (e) {
      return 'Error connecting to AI service: $e';
    }
  }

  Future<String> getSpendingInsights(String transactionSummary) async {
    return chat(
      'Analyze my spending and provide 2-3 key insights and suggestions for improvement.',
      transactionContext: transactionSummary,
    );
  }
}
