import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../models/product.dart';
import '../models/product_history.dart';
import 'notification_service.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _productsCollection = 'products';
  static const String _historyCollection = 'product_history';

  // Get all products
  static Stream<List<Product>> getProductsStream() {
    return _firestore
        .collection(_productsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            final product = Product.fromMap(data, doc.id);

            // Convert base64 image back to bytes if available
            if (data['imageBase64'] != null) {
              try {
                final imageBytes = base64Decode(data['imageBase64']);
                return product.copyWith(imageBytes: imageBytes);
              } catch (e) {
                print('Error decoding image for product ${doc.id}: $e');
                return product;
              }
            }

            return product;
          }).toList();
        });
  }

  // Get all products (one-time fetch)
  static Future<List<Product>> getProducts() async {
    try {
      final snapshot =
          await _firestore
              .collection(_productsCollection)
              .orderBy('createdAt', descending: true)
              .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final product = Product.fromMap(data, doc.id);

        // Convert base64 image back to bytes if available
        if (data['imageBase64'] != null) {
          try {
            final imageBytes = base64Decode(data['imageBase64']);
            return product.copyWith(imageBytes: imageBytes);
          } catch (e) {
            print('Error decoding image for product ${doc.id}: $e');
            return product;
          }
        }

        return product;
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      throw Exception('Failed to fetch products: $e');
    }
  }

  // Add a new product
  static Future<String> addProduct(Product product) async {
    try {
      print('FirebaseService: Starting addProduct...');

      // Create a simple data map first (without image)
      final data = {
        'name': product.name,
        'description': product.description,
        'category': product.category,
        'price': product.price,
        'quantity': product.quantity,
        'createdAt': product.createdAt.toIso8601String(),
        'updatedAt': product.updatedAt.toIso8601String(),
      };

      // Add AI analysis if available
      if (product.aiAnalysis != null) {
        data['aiAnalysis'] = product.aiAnalysis!;
      }

      print('FirebaseService: Basic data prepared');

      // Convert image bytes to base64 for storage (if not too large)
      if (product.imageBytes != null) {
        try {
          print('FirebaseService: Converting image to base64...');
          final base64Image = base64Encode(product.imageBytes!);
          // Only add image if it's not too large (Firebase has 1MB document limit)
          if (base64Image.length < 800000) {
            // ~800KB limit
            data['imageBase64'] = base64Image;
            print('FirebaseService: Image converted and added');
          } else {
            print('FirebaseService: Image too large, skipping');
          }
        } catch (e) {
          print('FirebaseService: Error converting image: $e');
          // Continue without image
        }
      }

      print(
        'FirebaseService: Adding to Firestore collection: $_productsCollection',
      );

      // Add with timeout
      final docRef = await _firestore
          .collection(_productsCollection)
          .add(data)
          .timeout(const Duration(seconds: 10));

      // Log history
      await _logProductHistory(
        productId: docRef.id,
        productName: product.name,
        action: 'added',
      );

      print('FirebaseService: Product added with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error adding product: $e');
      print('Error type: ${e.runtimeType}');
      print('Error details: ${e.toString()}');
      rethrow; // Re-throw the original error
    }
  }

  // Update an existing product
  static Future<void> updateProduct(Product product) async {
    try {
      final data = product.toMap();

      // Convert image bytes to base64 for storage
      if (product.imageBytes != null) {
        data['imageBase64'] = base64Encode(product.imageBytes!);
      }

      await _firestore
          .collection(_productsCollection)
          .doc(product.id)
          .update(data);
    } catch (e) {
      print('Error updating product: $e');
      throw Exception('Failed to update product: $e');
    }
  }

  // Delete a product
  static Future<void> deleteProduct(String productId) async {
    try {
      // Get product name before deletion
      final product = await getProduct(productId);
      final productName = product?.name ?? 'Unknown Product';

      await _firestore.collection(_productsCollection).doc(productId).delete();

      // Log history
      await _logProductHistory(
        productId: productId,
        productName: productName,
        action: 'deleted',
      );

      // Create notification
      await NotificationService.notifyProductDeleted(productName);
    } catch (e) {
      print('Error deleting product: $e');
      throw Exception('Failed to delete product: $e');
    }
  }

  // Get a single product by ID
  static Future<Product?> getProduct(String productId) async {
    try {
      final doc =
          await _firestore.collection(_productsCollection).doc(productId).get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data()!;
      final product = Product.fromMap(data, doc.id);

      // Convert base64 image back to bytes if available
      if (data['imageBase64'] != null) {
        try {
          final imageBytes = base64Decode(data['imageBase64']);
          return product.copyWith(imageBytes: imageBytes);
        } catch (e) {
          print('Error decoding image for product ${doc.id}: $e');
          return product;
        }
      }

      return product;
    } catch (e) {
      print('Error fetching product: $e');
      throw Exception('Failed to fetch product: $e');
    }
  }

  // Get products by category
  static Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final snapshot =
          await _firestore
              .collection(_productsCollection)
              .where('category', isEqualTo: category)
              .orderBy('createdAt', descending: true)
              .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final product = Product.fromMap(data, doc.id);

        // Convert base64 image back to bytes if available
        if (data['imageBase64'] != null) {
          try {
            final imageBytes = base64Decode(data['imageBase64']);
            return product.copyWith(imageBytes: imageBytes);
          } catch (e) {
            print('Error decoding image for product ${doc.id}: $e');
            return product;
          }
        }

        return product;
      }).toList();
    } catch (e) {
      print('Error fetching products by category: $e');
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  // Search products by name or description
  static Future<List<Product>> searchProducts(String query) async {
    try {
      // Note: Firestore doesn't support full-text search natively
      // This is a basic implementation that fetches all products and filters locally
      // For production, consider using Algolia or similar search service

      final allProducts = await getProducts();
      final lowercaseQuery = query.toLowerCase();

      return allProducts.where((product) {
        return product.name.toLowerCase().contains(lowercaseQuery) ||
            product.description.toLowerCase().contains(lowercaseQuery) ||
            product.category.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      print('Error searching products: $e');
      throw Exception('Failed to search products: $e');
    }
  }

  // Get low stock products (quantity <= threshold)
  static Future<List<Product>> getLowStockProducts({int threshold = 5}) async {
    try {
      final snapshot =
          await _firestore
              .collection(_productsCollection)
              .where('quantity', isLessThanOrEqualTo: threshold)
              .orderBy('quantity')
              .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final product = Product.fromMap(data, doc.id);

        // Convert base64 image back to bytes if available
        if (data['imageBase64'] != null) {
          try {
            final imageBytes = base64Decode(data['imageBase64']);
            return product.copyWith(imageBytes: imageBytes);
          } catch (e) {
            print('Error decoding image for product ${doc.id}: $e');
            return product;
          }
        }

        return product;
      }).toList();
    } catch (e) {
      print('Error fetching low stock products: $e');
      throw Exception('Failed to fetch low stock products: $e');
    }
  }

  // Get inventory statistics
  static Future<Map<String, dynamic>> getInventoryStats() async {
    try {
      final products = await getProducts();

      final totalProducts = products.length;
      final totalValue = products.fold<double>(
        0,
        (sum, product) => sum + (product.price * product.quantity),
      );
      final lowStockCount =
          products.where((p) => p.quantity <= 5 && p.quantity > 0).length;
      final outOfStockCount = products.where((p) => p.quantity == 0).length;
      final totalQuantity = products.fold<int>(
        0,
        (sum, product) => sum + product.quantity,
      );

      // Category breakdown
      final categoryStats = <String, int>{};
      for (final product in products) {
        categoryStats[product.category] =
            (categoryStats[product.category] ?? 0) + 1;
      }

      return {
        'totalProducts': totalProducts,
        'totalValue': totalValue,
        'lowStockCount': lowStockCount,
        'outOfStockCount': outOfStockCount,
        'totalQuantity': totalQuantity,
        'categoryStats': categoryStats,
      };
    } catch (e) {
      print('Error fetching inventory stats: $e');
      throw Exception('Failed to fetch inventory stats: $e');
    }
  }

  // Add product history logging
  static Future<void> _logProductHistory({
    required String productId,
    required String productName,
    required String action,
    Map<String, dynamic>? changes,
  }) async {
    try {
      final history = ProductHistory(
        id: '',
        productId: productId,
        productName: productName,
        action: action,
        changes: changes,
        timestamp: DateTime.now(),
      );

      await _firestore.collection(_historyCollection).add(history.toMap());
    } catch (e) {
      print('Error logging product history: $e');
    }
  }

  // Get product history
  static Future<List<ProductHistory>> getProductHistory({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection(_historyCollection)
          .orderBy('timestamp', descending: true)
 
         .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return ProductHistory.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching product history: $e');
      return [];
    }
  }
}






