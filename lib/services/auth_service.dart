import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, manager, staff, viewer }

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final bool isActive;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.createdAt,
    required this.lastLoginAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.viewer,
      ),
      createdAt: DateTime.parse(map['createdAt']),
      lastLoginAt: DateTime.parse(map['lastLoginAt']),
      isActive: map['isActive'] ?? true,
    );
  }
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _usersCollection = 'users';

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Get current user profile
  static Future<UserProfile?> getCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      if (doc.exists) {
        return UserProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting user profile: $e');
    }
    return null;
  }

  // Sign up with email and password
  static Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    UserRole role = UserRole.staff,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await credential.user?.updateDisplayName(displayName);

      // Create user profile in Firestore
      if (credential.user != null) {
        final userProfile = UserProfile(
          uid: credential.user!.uid,
          email: email,
          displayName: displayName,
          role: role,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );

        await _firestore
            .collection(_usersCollection)
            .doc(credential.user!.uid)
            .set(userProfile.toMap());
      }

      return credential;
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  static Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login time
      if (credential.user != null) {
        await _firestore
            .collection(_usersCollection)
            .doc(credential.user!.uid)
            .update({'lastLoginAt': DateTime.now().toIso8601String()});
      }

      return credential;
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error resetting password: $e');
      rethrow;
    }
  }

  // Check if user has permission for action
  static Future<bool> hasPermission(String action) async {
    final userProfile = await getCurrentUserProfile();
    if (userProfile == null || !userProfile.isActive) return false;

    switch (userProfile.role) {
      case UserRole.admin:
        return true; // Admin can do everything
      case UserRole.manager:
        return ['read', 'create', 'update', 'delete', 'reports'].contains(action);
      case UserRole.staff:
        return ['read', 'create', 'update'].contains(action);
      case UserRole.viewer:
        return ['read'].contains(action);
    }
  }

  // Get all users (admin only)
  static Future<List<UserProfile>> getAllUsers() async {
    try {
      final snapshot = await _firestore
          .collection(_usersCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => UserProfile.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  // Update user role (admin only)
  static Future<void> updateUserRole(String uid, UserRole role) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .update({'role': role.name});
    } catch (e) {
      print('Error updating user role: $e');
      rethrow;
    }
  }

  // Deactivate user (admin only)
  static Future<void> deactivateUser(String uid) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .update({'isActive': false});
    } catch (e) {
      print('Error deactivating user: $e');
      rethrow;
    }
  }

  // Auth state stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();
}
