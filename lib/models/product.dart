import 'dart:typed_data';
import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int quantity;
  final Uint8List? imageBytes;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? aiAnalysis;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.quantity,
    this.imageBytes,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    this.aiAnalysis,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'quantity': quantity,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'aiAnalysis': aiAnalysis,
    };
  }

  // Create from Map (Firebase)
  factory Product.fromMap(Map<String, dynamic> map, String documentId) {
    return Product(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 0,
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
      aiAnalysis: map['aiAnalysis'],
    );
  }

  // Copy with method for updates
  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? price,
    int? quantity,
    Uint8List? imageBytes,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? aiAnalysis,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageBytes: imageBytes ?? this.imageBytes,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
    );
  }

  // Get stock status
  String get stockStatus {
    if (quantity == 0) return 'Out of Stock';
    if (quantity <= 5) return 'Low Stock';
    return 'In Stock';
  }

  // Get stock status color
  Color get stockStatusColor {
    if (quantity == 0) return const Color(0xFFE53E3E);
    if (quantity <= 5) return const Color(0xFFED8936);
    return const Color(0xFF38A169);
  }

  // Get category icon
  String get categoryIcon {
    switch (category.toLowerCase()) {
      case 'electronics':
        return '📱';
      case 'clothing & fashion':
        return '👕';
      case 'home & garden':
        return '🏠';
      case 'kitchen & dining':
        return '🍽️';
      case 'sports & fitness':
        return '⚽';
      case 'books & media':
        return '📚';
      case 'health & beauty':
        return '💄';
      case 'toys & games':
        return '🎮';
      case 'food & beverages':
        return '🍎';
      case 'office supplies':
        return '📝';
      default:
        return '📦';
    }
  }
}
