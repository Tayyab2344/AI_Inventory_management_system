import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/ai_config.dart';

class AIClassificationService {
  // Using Hugging Face's free image classification API
  static const String _baseUrl = 'https://api-inference.huggingface.co/models';
  static const String _model =
      'google/vit-base-patch16-224'; // Vision Transformer model

  // API key from configuration
  static String get _apiKey => AIConfig.huggingFaceApiKey;

  // Predefined product categories for inventory management
  static const Map<String, List<String>> _categoryMappings = {
    'Electronics': [
      'computer',
      'laptop',
      'phone',
      'smartphone',
      'tablet',
      'camera',
      'television',
      'monitor',
      'keyboard',
      'mouse',
      'headphones',
      'speaker',
      'charger',
      'cable',
      'router',
      'printer',
      'scanner',
      'hard drive',
      'memory card',
      'battery',
      'electronic',
      'device',
      'gadget',
    ],
    'Clothing & Fashion': [
      'shirt',
      'pants',
      'dress',
      'jacket',
      'coat',
      'shoes',
      'sneakers',
      'boots',
      'sandals',
      'hat',
      'cap',
      'belt',
      'bag',
      'purse',
      'backpack',
      'watch',
      'jewelry',
      'necklace',
      'ring',
      'bracelet',
      'clothing',
      'fashion',
      'apparel',
      'garment',
      'textile',
    ],
    'Home & Garden': [
      'furniture',
      'chair',
      'table',
      'sofa',
      'bed',
      'lamp',
      'mirror',
      'vase',
      'plant',
      'flower',
      'pot',
      'garden',
      'tool',
      'hammer',
      'screwdriver',
      'drill',
      'saw',
      'wrench',
      'home',
      'house',
      'decoration',
    ],
    'Kitchen & Dining': [
      'plate',
      'bowl',
      'cup',
      'mug',
      'glass',
      'fork',
      'knife',
      'spoon',
      'pot',
      'pan',
      'kettle',
      'toaster',
      'microwave',
      'blender',
      'mixer',
      'refrigerator',
      'oven',
      'stove',
      'kitchen',
      'cooking',
      'utensil',
    ],
    'Sports & Fitness': [
      'ball',
      'football',
      'basketball',
      'tennis',
      'soccer',
      'baseball',
      'golf',
      'bike',
      'bicycle',
      'skateboard',
      'helmet',
      'gloves',
      'weights',
      'dumbbell',
      'treadmill',
      'yoga',
      'mat',
      'sports',
      'fitness',
    ],
    'Books & Media': [
      'book',
      'magazine',
      'newspaper',
      'cd',
      'dvd',
      'vinyl',
      'record',
      'game',
      'video game',
      'board game',
      'puzzle',
      'media',
      'entertainment',
    ],
    'Health & Beauty': [
      'cosmetics',
      'makeup',
      'lipstick',
      'perfume',
      'shampoo',
      'soap',
      'toothbrush',
      'medicine',
      'vitamin',
      'cream',
      'lotion',
      'beauty',
      'health',
      'care',
      'hygiene',
    ],
    'Toys & Games': [
      'toy',
      'doll',
      'teddy bear',
      'puzzle',
      'lego',
      'blocks',
      'car toy',
      'action figure',
      'board game',
      'card game',
      'children',
      'kids',
      'play',
    ],
    'Food & Beverages': [
      'food',
      'fruit',
      'apple',
      'banana',
      'orange',
      'bread',
      'cake',
      'pizza',
      'sandwich',
      'coffee',
      'tea',
      'water',
      'juice',
      'soda',
      'beer',
      'wine',
      'beverage',
      'drink',
      'snack',
      'candy',
    ],
    'Office Supplies': [
      'pen',
      'pencil',
      'paper',
      'notebook',
      'folder',
      'stapler',
      'calculator',
      'ruler',
      'scissors',
      'tape',
      'glue',
      'office',
      'supplies',
      'stationery',
      'desk',
      'filing',
    ],
  };

  static Future<Map<String, dynamic>> classifyImage(
    Uint8List imageBytes,
  ) async {
    try {
      // First, try to classify the image using Hugging Face API
      final classificationResult = await _classifyWithHuggingFace(imageBytes);

      if (classificationResult != null) {
        // Map the classification to our predefined categories
        final category = _mapToCategory(classificationResult);
        final productName = _generateProductName(classificationResult);
        final description = _generateDescription(
          classificationResult,
          category,
        );

        return {
          'success': true,
          'category': category,
          'productName': productName,
          'description': description,
          'confidence': classificationResult['score'] ?? 0.0,
          'rawClassification': classificationResult['label'] ?? 'Unknown',
        };
      } else {
        // Fallback to basic analysis
        return _fallbackAnalysis();
      }
    } catch (e) {
      print('AI Classification Error: $e');
      return _fallbackAnalysis();
    }
  }

  static Future<Map<String, dynamic>?> _classifyWithHuggingFace(
    Uint8List imageBytes,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/$_model'),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/octet-stream',
            },
            body: imageBytes,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        if (results.isNotEmpty) {
          // Return the top classification result
          return results.first as Map<String, dynamic>;
        }
      } else if (response.statusCode == 503) {
        // Model is loading, wait and retry
        await Future.delayed(const Duration(seconds: 2));
        return await _classifyWithHuggingFace(imageBytes);
      }
    } catch (e) {
      print('Hugging Face API Error: $e');
    }
    return null;
  }

  static String _mapToCategory(Map<String, dynamic> classification) {
    final label = classification['label']?.toString().toLowerCase() ?? '';

    // Check each category for matching keywords
    for (final entry in _categoryMappings.entries) {
      final category = entry.key;
      final keywords = entry.value;

      for (final keyword in keywords) {
        if (label.contains(keyword.toLowerCase())) {
          return category;
        }
      }
    }

    // Default category if no match found
    return 'General';
  }

  static String _generateProductName(Map<String, dynamic> classification) {
    final label = classification['label']?.toString() ?? 'Product';

    // Clean up the label to make it more user-friendly
    String cleanLabel = label
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .map(
          (word) =>
              word.isNotEmpty
                  ? word[0].toUpperCase() + word.substring(1).toLowerCase()
                  : '',
        )
        .join(' ');

    return cleanLabel.isNotEmpty ? cleanLabel : 'Product';
  }

  static String _generateDescription(
    Map<String, dynamic> classification,
    String category,
  ) {
    final label = classification['label']?.toString() ?? '';
    final confidence = (classification['score'] ?? 0.0) * 100;

    return 'AI-detected $label in $category category with ${confidence.toStringAsFixed(1)}% confidence. '
        'Please verify and update the details as needed.';
  }

  static Map<String, dynamic> _fallbackAnalysis() {
    return {
      'success': true,
      'category': 'General',
      'productName': 'New Product',
      'description': 'Product image uploaded. Please add details manually.',
      'confidence': 0.0,
      'rawClassification': 'Manual Classification Required',
    };
  }

  // Get all available categories
  static List<String> getAvailableCategories() {
    return _categoryMappings.keys.toList()..add('General');
  }

  // Validate if API key is configured
  static bool isConfigured() {
    return AIConfig.isConfigured;
  }
}
