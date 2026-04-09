import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart' as models;
import '../services/auth_service.dart';

/// AuthProvider manages authentication state and user session persistence.
///
/// **Persistent Login Feature:**
/// - Firebase Auth automatically maintains user sessions across app restarts
/// - When the app starts, the provider checks for an existing session
/// - If a valid session exists, the user is automatically logged in
/// - Users stay logged in until they explicitly sign out
/// - Session data is securely stored on the device using Firebase's built-in persistence
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  models.User? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  // Getters
  models.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  // Constructor
  AuthProvider() {
    _initializeAuth();
  }

  // Initialize authentication state
  Future<void> _initializeAuth() async {
    try {
      // Ensure persistence is initialized before checking current user
      await _authService.ensurePersistenceInitialized();

      // Check if user is already logged in (Firebase Auth persistence)
      final firebaseUser = _authService.currentUser;
      if (firebaseUser != null) {
        _currentUser = await _authService.getCurrentUserData();
        if (_currentUser != null) {
          print('✅ Welcome back, ${_currentUser!.name}');
        }
      }
    } catch (e) {
      print('❌ Auth init error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }

    // Listen to auth state changes
    _authService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        _currentUser = await _authService.getCurrentUserData();
      } else {
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  // Sign up
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Ensure persistence is set before signing up
      await _authService.ensurePersistenceInitialized();

      final user = await _authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
        phone: phone,
        role: role,
      );

      if (user != null) {
        _currentUser = user;
        // Initialize notifications for new user
        _initializeNotifications(user.userId);
        _setLoading(false);
        return true;
      } else {
        _setError('Failed to create account');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    }
  }

  // Sign in
  Future<bool> signIn({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      // Ensure persistence is set before signing in
      await _authService.ensurePersistenceInitialized();
      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        // Initialize notifications for signed-in user
        _initializeNotifications(user.userId);
        _setLoading(false);
        return true;
      } else {
        _setError('Invalid email or password');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    _clearError();

    try {
      if (_currentUser != null) {
        // Cleanup notifications before signing out
        _cleanupNotifications(_currentUser!.userId);
      }
      await _authService.signOut();
      _currentUser = null;
      _setLoading(false);
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? role,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _clearError();

    try {
      await _authService.updateUserProfile(
        userId: _currentUser!.userId,
        name: name,
        phone: phone,
        role: role,
      );

      // Update local user data
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        role: role ?? _currentUser!.role,
        updatedAt: DateTime.now(),
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.deleteAccount();
      _currentUser = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    }
  }

  // Check if user has specific role
  Future<bool> hasRole(String role) async {
    return await _authService.hasRole(role);
  }

  // Get users by role (for admin/veterinarian use)
  Future<List<models.User>> getUsersByRole(String role) async {
    return await _authService.getUsersByRole(role);
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found for that email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'email-already-in-use':
          return 'The account already exists for that email.';
        case 'weak-password':
          return 'The password provided is too weak.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'too-many-requests':
          return 'Too many requests. Try again later.';
        case 'operation-not-allowed':
          return 'Signing in with Email and Password is not enabled.';
        default:
          return error.message ?? 'An authentication error occurred.';
      }
    }
    return error.toString();
  }

  // Initialize notifications for user
  void _initializeNotifications(String userId) {
    // This will be called after user logs in
    // Notifications provider will handle the setup
  }

  // Cleanup notifications on logout
  void _cleanupNotifications(String userId) {
    // This will be called before user logs out
    // Notifications provider will handle the cleanup
  }

  // Clear error message
  void clearError() {
    _clearError();
  }
}
