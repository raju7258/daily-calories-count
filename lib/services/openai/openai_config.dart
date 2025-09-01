import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nourisheye/models/food_item.dart';

const apiKey = String.fromEnvironment('OPENAI_PROXY_API_KEY');
const endpoint = String.fromEnvironment('OPENAI_PROXY_ENDPOINT');

class OpenAIService {
  static const String model = 'gpt-4o';
  
  static Future<FoodItem?> analyzeFoodImage(File imageFile, {String? s3Url}) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'response_format': {'type': 'json_object'},
          'messages': [
            {
              'role': 'system',
              'content': 'You are a nutrition expert. Analyze the food image and provide nutritional information as a JSON object. The JSON should contain: name (string), calories (number), protein (number in grams), carbs (number in grams), fat (number in grams), fiber (number in grams), servingSize (string description). Be as accurate as possible based on the visual portion size.'
            },
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': 'Please analyze this food image and provide detailed nutritional information including calories, protein, carbs, fat, and fiber content based on the visible portion size.',
                },
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
              ],
            }
          ],
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final content = data['choices'][0]['message']['content'];
        
        try {
          final nutritionData = jsonDecode(content);
          
          return FoodItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: nutritionData['name'] ?? 'Unknown Food',
            imagePath: s3Url ?? imageFile.path, // Use S3 URL if available, otherwise local path
            calories: (nutritionData['calories'] ?? 0).toDouble(),
            protein: (nutritionData['protein'] ?? 0).toDouble(),
            carbs: (nutritionData['carbs'] ?? 0).toDouble(),
            fat: (nutritionData['fat'] ?? 0).toDouble(),
            fiber: (nutritionData['fiber'] ?? 0).toDouble(),
            servingSize: nutritionData['servingSize'] ?? 'Standard serving',
            timestamp: DateTime.now(),
          );
        } catch (e) {
          print('Error parsing nutrition data: $e');
          return null;
        }
      } else {
        print('OpenAI API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error analyzing food image: $e');
      return null;
    }
  }
}