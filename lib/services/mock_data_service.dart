import '../models/product.dart';

class MockDataService {
  static List<Product> _products = [];
  static int _nextId = 1;

  // Get all products
  static Future<List<Product>> getProducts() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Return sample data if empty
    if (_products.isEmpty) {
      _products = _generateSampleProducts();
    }
    
    return List.from(_products);
  }

  // Add a new product
  static Future<String> addProduct(Product product) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    final newProduct = product.copyWith(
      id: _nextId.toString(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    _products.add(newProduct);
    _nextId++;
    
    return newProduct.id;
  }

  // Update an existing product
  static Future<void> updateProduct(Product product) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));
    
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product.copyWith(updatedAt: DateTime.now());
    }
  }

  // Delete a product
  static Future<void> deleteProduct(String productId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));
    
    _products.removeWhere((p) => p.id == productId);
  }

  // Generate sample products
  static List<Product> _generateSampleProducts() {
    return [
      Product(
        id: '1',
        name: 'iPhone 15 Pro',
        description: 'Latest iPhone with AI-powered camera and titanium design',
        category: 'Electronics',
        price: 999.99,
        quantity: 15,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.95, 'category': 'Electronics'},
      ),
      Product(
        id: '2',
        name: 'Nike Air Max',
        description: 'Comfortable running shoes with air cushioning',
        category: 'Clothing & Fashion',
        price: 129.99,
        quantity: 3,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.88, 'category': 'Clothing & Fashion'},
      ),
      Product(
        id: '3',
        name: 'Coffee Maker',
        description: 'Automatic drip coffee maker with programmable timer',
        category: 'Kitchen & Dining',
        price: 79.99,
        quantity: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.92, 'category': 'Kitchen & Dining'},
      ),
      Product(
        id: '4',
        name: 'Yoga Mat',
        description: 'Non-slip exercise mat for yoga and fitness',
        category: 'Sports & Fitness',
        price: 29.99,
        quantity: 25,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.85, 'category': 'Sports & Fitness'},
      ),
      Product(
        id: '5',
        name: 'Wireless Headphones',
        description: 'Bluetooth headphones with noise cancellation',
        category: 'Electronics',
        price: 199.99,
        quantity: 8,
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.91, 'category': 'Electronics'},
      ),
      Product(
        id: '6',
        name: 'Gaming Laptop',
        description: 'High-performance laptop for gaming and productivity',
        category: 'Electronics',
        price: 1299.99,
        quantity: 12,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now(),
        aiAnalysis: {'confidence': 0.93, 'category': 'Electronics'},
      ),
    ];
  }

  // Clear all data (for testing)
  static void clearData() {
    _products.clear();
    _nextId = 1;
  }

  // Get products by category
  static Future<List<Product>> getProductsByCategory(String category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final allProducts = await getProducts();
    return allProducts.where((p) => p.category == category).toList();
  }

  // Search products
  static Future<List<Product>> searchProducts(String query) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final allProducts = await getProducts();
    final lowercaseQuery = query.toLowerCase();
    
    return allProducts.where((product) {
      return product.name.toLowerCase().contains(lowercaseQuery) ||
             product.description.toLowerCase().contains(lowercaseQuery) ||
             product.category.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Get low stock products
  static Future<List<Product>> getLowStockProducts({int threshold = 5}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final allProducts = await getProducts();
    return allProducts.where((p) => p.quantity <= threshold && p.quantity > 0).toList();
  }

  // Get inventory statistics
  static Future<Map<String, dynamic>> getInventoryStats() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final products = await getProducts();
    
    final totalProducts = products.length;
    final totalValue = products.fold<double>(
      0, 
      (sum, product) => sum + (product.price * product.quantity)
    );
    final lowStockCount = products.where((p) => p.quantity <= 5 && p.quantity > 0).length;
    final outOfStockCount = products.where((p) => p.quantity == 0).length;
    final totalQuantity = products.fold<int>(
      0, 
      (sum, product) => sum + product.quantity
    );
    
    // Category breakdown
    final categoryStats = <String, int>{};
    for (final product in products) {
      categoryStats[product.category] = (categoryStats[product.category] ?? 0) + 1;
    }
    
    return {
      'totalProducts': totalProducts,
      'totalValue': totalValue,
      'lowStockCount': lowStockCount,
      'outOfStockCount': outOfStockCount,
      'totalQuantity': totalQuantity,
      'categoryStats': categoryStats,
    };
  }
}
