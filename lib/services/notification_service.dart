import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart';
import '../models/product.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _notificationsCollection = 'notifications';

  // Add a notification
  static Future<void> addNotification(AppNotification notification) async {
    try {
      await _firestore
          .collection(_notificationsCollection)
          .add(notification.toMap());
    } catch (e) {
      print('Error adding notification: $e');
    }
  }

  // Get all notifications
  static Stream<List<AppNotification>> getNotificationsStream() {
    return _firestore
        .collection(_notificationsCollection)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppNotification.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Mark notification as read
  static Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(_notificationsCollection)
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  static Future<void> markAllAsRead() async {
    try {
      final batch = _firestore.batch();
      final unreadNotifications = await _firestore
          .collection(_notificationsCollection)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in unreadNotifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  // Delete old notifications (older than 30 days)
  static Future<void> cleanOldNotifications() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final oldNotifications = await _firestore
          .collection(_notificationsCollection)
          .where('timestamp', isLessThan: thirtyDaysAgo.toIso8601String())
          .get();

      final batch = _firestore.batch();
      for (final doc in oldNotifications.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      print('Error cleaning old notifications: $e');
    }
  }

  // Create product activity notifications
  static Future<void> notifyProductAdded(Product product) async {
    final notification = AppNotification(
      id: '',
      title: 'Product Added',
      message: '${product.name} has been added to inventory',
      type: NotificationType.productAdded,
      timestamp: DateTime.now(),
      productId: product.id,
      productName: product.name,
    );
    await addNotification(notification);
  }

  static Future<void> notifyProductUpdated(Product product) async {
    final notification = AppNotification(
      id: '',
      title: 'Product Updated',
      message: '${product.name} has been updated',
      type: NotificationType.productUpdated,
      timestamp: DateTime.now(),
      productId: product.id,
      productName: product.name,
    );
    await addNotification(notification);
  }

  static Future<void> notifyProductDeleted(String productName) async {
    final notification = AppNotification(
      id: '',
      title: 'Product Deleted',
      message: '$productName has been removed from inventory',
      type: NotificationType.productDeleted,
      timestamp: DateTime.now(),
      productName: productName,
    );
    await addNotification(notification);
  }

  // Create stock notifications
  static Future<void> notifyLowStock(Product product) async {
    final notification = AppNotification(
      id: '',
      title: 'Low Stock Alert',
      message: '${product.name} is running low (${product.quantity} left)',
      type: NotificationType.lowStock,
      timestamp: DateTime.now(),
      productId: product.id,
      productName: product.name,
    );
    await addNotification(notification);
  }

  static Future<void> notifyOutOfStock(Product product) async {
    final notification = AppNotification(
      id: '',
      title: 'Out of Stock',
      message: '${product.name} is out of stock!',
      type: NotificationType.outOfStock,
      timestamp: DateTime.now(),
      productId: product.id,
      productName: product.name,
    );
    await addNotification(notification);
  }

  static Future<void> notifyStockRestored(Product product) async {
    final notification = AppNotification(
      id: '',
      title: 'Stock Restored',
      message: '${product.name} is back in stock (${product.quantity} available)',
      type: NotificationType.stockRestored,
      timestamp: DateTime.now(),
      productId: product.id,
      productName: product.name,
    );
    await addNotification(notification);
  }

  // Check stock levels and create notifications
  static Future<void> checkStockLevels(List<Product> products) async {
    for (final product in products) {
      if (product.quantity == 0) {
        await notifyOutOfStock(product);
      } else if (product.quantity <= 5) {
        await notifyLowStock(product);
      }
    }
  }

  // Get unread notification count
  static Stream<int> getUnreadCountStream() {
    return _firestore
        .collection(_notificationsCollection)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}