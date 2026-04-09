import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/models.dart' as models;
import '../utils/constants.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _persistenceInitialized = false;

  // Private constructor
  AuthService._internal() {
    _initializePersistence();
  }

  // Initialize persistence
  Future<void> _initializePersistence() async {
    if (_persistenceInitialized) return;

    try {
      await _auth.setPersistence(Persistence.LOCAL);
      _persistenceInitialized = true;
      if (kIsWeb) {
        print('✅ Web persistence enabled');
      }
    } catch (e) {
      print('⚠️ Auth persistence: ${e.toString()}');
      _persistenceInitialized = true;
    }
  }

  // Public method to ensure persistence is set
  Future<void> ensurePersistenceInitialized() async {
    if (!_persistenceInitialized) {
      await _initializePersistence();
    }
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<models.User?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? firebaseUser = result.user;
      if (firebaseUser != null) {
        // Create user document in Firestore
        final models.User user = models.User(
          userId: firebaseUser.uid,
          name: name,
          email: email,
          password: '', // Don't store password in Firestore
          role: role,
          phone: phone,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(firebaseUser.uid)
            .set(user.toMap());

        print('✅ Account created: $name');
        return user;
      }
    } catch (e) {
      print('❌ Signup error: $e');
      rethrow;
    }
    return null;
  }

  // Sign in with email and password
  Future<models.User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? firebaseUser = result.user;
      if (firebaseUser != null) {
        // Get user data from Firestore
        final DocumentSnapshot userDoc = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(firebaseUser.uid)
            .get();

        if (userDoc.exists) {
          print('✅ Signed in: $email');
          return models.User.fromMap(
            userDoc.data() as Map<String, dynamic>,
            userDoc.id,
          );
        }
      }
    } catch (e) {
      print('❌ Signin error: $e');
      rethrow;
    }
    return null;
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  // Get current user data
  Future<models.User?> getCurrentUserData() async {
    try {
      final User? firebaseUser = currentUser;
      if (firebaseUser != null) {
        final DocumentSnapshot userDoc = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(firebaseUser.uid)
            .get();

        if (userDoc.exists) {
          return models.User.fromMap(
            userDoc.data() as Map<String, dynamic>,
            userDoc.id,
          );
        }
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
    }
    return null;
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
    String? role,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (name != null) updateData['name'] = name;
      if (phone != null) updateData['phone'] = phone;
      if (role != null) updateData['role'] = role;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updateData);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error resetting password: $e');
      rethrow;
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final User? firebaseUser = currentUser;
      if (firebaseUser != null) {
        // Delete user document from Firestore
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(firebaseUser.uid)
            .delete();

        // Delete Firebase Auth user
        await firebaseUser.delete();
      }
    } catch (e) {
      print('Error deleting account: $e');
      rethrow;
    }
  }

  // Check if user has specific role
  Future<bool> hasRole(String role) async {
    try {
      final models.User? user = await getCurrentUserData();
      return user?.role.toLowerCase() == role.toLowerCase();
    } catch (e) {
      print('Error checking user role: $e');
      return false;
    }
  }

  // Get users by role (for admin/veterinarian use)
  Future<List<models.User>> getUsersByRole(String role) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', isEqualTo: role)
          .get();

      return querySnapshot.docs
          .map(
            (doc) =>
                models.User.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting users by role: $e');
      return [];
    }
  }
}
