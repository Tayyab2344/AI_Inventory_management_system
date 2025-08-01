class ProductHistory {
  final String id;
  final String productId;
  final String productName;
  final String action; // 'added', 'updated', 'deleted'
  final Map<String, dynamic>? changes; // What changed
  final DateTime timestamp;
  final String? userId; // For future user tracking

  ProductHistory({
    required this.id,
    required this.productId,
    required this.productName,
    required this.action,
    this.changes,
    required this.timestamp,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'action': action,
      'changes': changes,
      'timestamp': timestamp.toIso8601String(),
      'userId': userId,
    };
  }

  factory ProductHistory.fromMap(Map<String, dynamic> map, String id) {
    return ProductHistory(
      id: id,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      action: map['action'] ?? '',
      changes: map['changes'],
      timestamp: DateTime.parse(map['timestamp']),
      userId: map['userId'],
    );
  }
}