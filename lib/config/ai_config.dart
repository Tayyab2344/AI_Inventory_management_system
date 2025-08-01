class AIConfig {
  // To use AI image classification, get a free API key from:
  // https://huggingface.co/settings/tokens
  // Then replace the value below with your actual API key
  static const String huggingFaceApiKey = 'api key';
  
  // Check if AI is properly configured
  static bool get isConfigured => 
      huggingFaceApiKey != 'api key' && 
      huggingFaceApiKey.isNotEmpty;
  
  // Instructions for users
  static const String setupInstructions = '''
To enable AI image classification:

1. Go to https://huggingface.co/settings/tokens
2. Create a free account if you don't have one
3. Generate a new access token
4. Copy the token and replace 'hf_your_api_key_here' in lib/config/ai_config.dart
5. Restart the app

Without an API key, the app will still work but won't provide AI-powered 
image classification and automatic categorization.
''';
}
