# AI Chat Integration Guide

## Overview
The Pet Tracker app now has a chat feature ready for AI integration. When you provide your AI API details, you can easily connect it to enable intelligent conversations about pet care.

## Current Setup

### Files Created/Modified:
1. **`lib/services/ai_chat_service.dart`** - AI service handler (ready for your API)
2. **`lib/screens/chat_screen.dart`** - Chat UI with AI integration (fully functional)

### Features Already Implemented:
- ✅ Chat UI with message bubbles (user and AI)
- ✅ Typing indicator when AI is responding
- ✅ Auto-scroll to latest message
- ✅ Loading states and error handling
- ✅ Conversation history support
- ✅ Clean service architecture

## How to Add Your AI API

### Step 1: Get Your API Credentials
When you receive your AI API details, you'll need:
- API Key
- API Endpoint URL
- Request/Response format documentation

### Step 2: Update `ai_chat_service.dart`

Open `lib/services/ai_chat_service.dart` and update these lines:

```dart
// Line 7: Replace with your actual API key
static const String _apiKey = 'YOUR_API_KEY_HERE';

// Line 10: Replace with your actual API endpoint
static const String _apiEndpoint = 'YOUR_API_ENDPOINT_HERE';
```

### Step 3: Customize the API Request

In the `sendMessage` method (starting at line 23), customize the request based on your AI API:

```dart
final response = await http.post(
  Uri.parse(_apiEndpoint),
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_apiKey',
    // Add any additional headers your API requires
  },
  body: jsonEncode({
    'message': message,
    'history': conversationHistory ?? [],
    // Add parameters specific to your AI API
    // Examples:
    // 'model': 'gpt-4',
    // 'temperature': 0.7,
    // 'max_tokens': 1000,
  }),
);
```

### Step 4: Parse the Response

Update the response parsing (line 40) based on your API's response structure:

```dart
if (response.statusCode == 200) {
  final data = jsonDecode(response.body);
  
  // Adjust based on your API's response format
  // Common formats:
  // OpenAI: data['choices'][0]['message']['content']
  // Anthropic: data['content'][0]['text']
  // Google: data['candidates'][0]['content']
  
  return data['response'] ?? data['message'] ?? 'No response';
}
```

## Common AI API Examples

### Example 1: OpenAI (ChatGPT)
```dart
static const String _apiEndpoint = 'https://api.openai.com/v1/chat/completions';

// In sendMessage method:
body: jsonEncode({
  'model': 'gpt-4',
  'messages': [
    ...?conversationHistory?.map((msg) => {
      'role': msg['sender'] == 'user' ? 'user' : 'assistant',
      'content': msg['text'],
    }),
    {'role': 'user', 'content': message},
  ],
}),

// Response parsing:
return data['choices'][0]['message']['content'];
```

### Example 2: Google Gemini
```dart
static const String _apiEndpoint = 'https://generativelanguage.googleapis.com/v1/models/gemini-pro:generateContent';

// In sendMessage method:
body: jsonEncode({
  'contents': [
    {'parts': [{'text': message}]}
  ],
}),

// Response parsing:
return data['candidates'][0]['content']['parts'][0]['text'];
```

### Example 3: Anthropic (Claude)
```dart
static const String _apiEndpoint = 'https://api.anthropic.com/v1/messages';

// Headers:
headers: {
  'Content-Type': 'application/json',
  'x-api-key': _apiKey,
  'anthropic-version': '2023-06-01',
},

// Body:
body: jsonEncode({
  'model': 'claude-3-opus-20240229',
  'max_tokens': 1024,
  'messages': [
    {'role': 'user', 'content': message}
  ],
}),

// Response parsing:
return data['content'][0]['text'];
```

## Testing the Integration

1. **Test with placeholder first**: The current code has error handling, so it won't crash
2. **Add your API credentials**: Update the constants in `ai_chat_service.dart`
3. **Test a simple message**: Open the chat screen and send "Hello"
4. **Check the response**: Verify the AI responds correctly
5. **Test conversation flow**: Send multiple messages to test conversation history

## Troubleshooting

### Common Issues:

1. **"Failed to get AI response: 401"**
   - Check if your API key is correct
   - Verify the authorization header format

2. **"Failed to get AI response: 400"**
   - Check the request body format
   - Ensure all required fields are included

3. **No response from AI**
   - Check the response parsing logic
   - Print `response.body` to see the actual response

4. **Connection errors**
   - Verify the API endpoint URL
   - Check internet connection
   - Ensure the API service is available

### Debug Mode:

Add this to see the actual response:
```dart
print('API Response: ${response.body}');
```

## Advanced Features (Optional)

### 1. Streaming Responses
If your AI API supports streaming, you can use the `sendMessageStream` method already included in the service.

### 2. Pet-Specific Context
You can enhance AI responses with pet data:
```dart
final petProvider = Provider.of<PetProvider>(context, listen: false);
final petData = petProvider.pets.map((p) => p.toJson()).toList();

// Include in API request for smarter responses
```

### 3. Smart Suggestions
Use the `getSuggestions` method to get AI-powered recommendations based on pet data.

## Security Notes

⚠️ **Important Security Considerations:**

1. **Never commit API keys to Git**
   - Use environment variables in production
   - Consider using Flutter's `--dart-define` for secrets

2. **Production Setup**:
   ```dart
   static const String _apiKey = String.fromEnvironment('AI_API_KEY', 
     defaultValue: 'YOUR_API_KEY_HERE');
   ```

3. **Backend Proxy** (Recommended for production):
   - Create a backend service to handle AI API calls
   - Keep API keys server-side
   - The Flutter app calls your backend, not the AI API directly

## Next Steps

1. ✅ Get your AI API credentials
2. ✅ Update `ai_chat_service.dart` with API details
3. ✅ Customize request/response format
4. ✅ Test the integration
5. ✅ Enhance with pet-specific features

## Questions?

If you encounter any issues or need help with a specific AI API format, let me know and I'll help you integrate it!
