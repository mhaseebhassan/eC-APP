import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../data/models.dart';
import 'database_service.dart';

class AIService {
  final List<Map<String, String>> _messages = [];

  Future<void> startChat() async {
    _messages.clear();
    
    final products = await DatabaseService().getProductsFuture();
    
    final productContext = products.map((p) => 
      '- ${p.name}: \$${p.price} (${p.averageRating} stars)').join('\n');

    final systemPrompt = '''
You are ByteBot, a helpful assistant for ByteCart.
Catalog:
$productContext
Rules: Answer strictly based on the catalog. Be concise.
''';

    _messages.add({'role': 'system', 'content': systemPrompt});
  }

  Future<String> sendMessage(String userMessage) async {
    try {
      
      _messages.add({'role': 'user', 'content': userMessage});

      
      final response = await http.post(
        Uri.parse(ApiConstants.hfBaseUrl),
        headers: {
          'Authorization': 'Bearer ${ApiConstants.huggingFaceToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": ApiConstants.hfModelId,
          "messages": _messages,
          "max_tokens": 500,
          "stream": false
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final botReply = data['choices'][0]['message']['content'].toString().trim();
        
        
        _messages.add({'role': 'assistant', 'content': botReply});
        
        return botReply;
      } else {
        return "DEBUG ERROR:\nStatus: ${response.statusCode}\nBody: ${response.body}";
      }
    } catch (e) {
      return "DEBUG EXCEPTION: $e";
    }
  }
}
