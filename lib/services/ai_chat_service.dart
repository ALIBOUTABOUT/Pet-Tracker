import 'dart:convert';
import 'package:http/http.dart' as http;

class AIChatService {
  // API key for the AI service
  static const String _apiKey = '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';
  
  // API endpoint for OpenRouter
  static const String _apiEndpoint = 'https://openrouter.ai/api/v1/chat/completions';
  
  // Singleton pattern
  static final AIChatService _instance = AIChatService._internal();
  factory AIChatService() => _instance;
  AIChatService._internal();

  /// Send a message to the AI and get a response
  /// 
  /// Parameters:
  /// - [message]: The user's message to send to the AI
  /// - [conversationHistory]: Optional previous conversation for context
  /// 
  /// Returns: The AI's response as a String
  Future<String> sendMessage(
    String message, {
    List<Map<String, String>>? conversationHistory,
  }) async {
    try {
      // Build messages array from conversation history
      final messages = <Map<String, dynamic>>[];
      
      // Add system message for pet care context
      messages.add({
        'role': 'system',
        'content': 'You are a helpful AI assistant specialized in pet care. You provide advice about pets, their health, feeding, activities, and general care. Be friendly, informative, and caring in your responses.'
      });
      
      // Add conversation history
      if (conversationHistory != null) {
        for (var msg in conversationHistory) {
          messages.add({
            'role': msg['sender'] == 'user' ? 'user' : 'assistant',
            'content': msg['text'],
          });
        }
      }
      
      // Add current message
      messages.add({
        'role': 'user',
        'content': message,
      });

      print('Sending request to AI...');
      
      final response = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
          'HTTP-Referer': 'https://petchat1.app',
          'X-Title': 'Pet Chat App',
        },
        body: jsonEncode({
          'model': 'meta-llama/llama-3.2-3b-instruct:free',
          'messages': messages,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Parse OpenRouter/OpenAI format response
        if (data['choices'] != null && data['choices'].isNotEmpty) {
          final content = data['choices'][0]['message']['content'];
          return content ?? 'No response from AI';
        }
        return 'No response from AI';
      } else if (response.statusCode == 401) {
        return 'Authentication error. Please check the API key.';
      } else if (response.statusCode == 429) {
        return 'Too many requests. Please wait a moment and try again.';
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
        print('API Error: $errorMessage');
        return 'API Error: $errorMessage';
      }
    } on http.ClientException catch (e) {
      print('Network error: $e');
      return 'Network error. Please check your internet connection.';
    } on FormatException catch (e) {
      print('Response parsing error: $e');
      return 'Error parsing AI response. Please try again.';
    } catch (e) {
      print('Unexpected error: $e');
      return 'Sorry, I encountered an error: ${e.toString()}';
    }
  }


  /// This is useful for showing AI typing in real-time
  Stream<String> sendMessageStream(
    String message, {
    List<Map<String, String>>? conversationHistory,
  }) async* {
    try {
      
      // This is a placeholder - replace with actual streaming logic
      
      final request = http.Request('POST', Uri.parse(_apiEndpoint));
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      });
      request.body = jsonEncode({
        'message': message,
        'history': conversationHistory ?? [],
        'stream': true,
      });

      final streamedResponse = await request.send();
      
      if (streamedResponse.statusCode == 200) {
        await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
          // TODO: Parse and yield chunks based on your API's streaming format
          yield chunk;
        }
      } else {
        yield 'Error: Failed to get response';
      }
    } catch (e) {
      print('Error in streaming message: $e');
      yield 'Sorry, I encountered an error. Please try again later.';
    }
  }

  /// Get AI suggestions based on pet data
  /// This can be used for smart suggestions in your pet tracker app
  Future<List<String>> getSuggestions(Map<String, dynamic> petData) async {
    try {
      // TODO: Implement suggestions based on pet data
      // For example: feeding schedules, health tips, activity recommendations
      
      return [
        'Regular vet checkups recommended',
        'Monitor feeding schedule',
        'Increase daily exercise',
      ];
    } catch (e) {
      print('Error getting suggestions: $e');
      return [];
    }
  }
}
