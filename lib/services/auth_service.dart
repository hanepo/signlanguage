import 'package:firebase_auth/firebase_auth.dart';

/// Authentication Service
/// Handles user authentication with Firebase Auth
class AuthService {
  final FirebaseAuth? _auth;

  // Constructor that checks if Firebase is available
  AuthService() : _auth = _isFirebaseAvailable() ? FirebaseAuth.instance : null;

  // Check if Firebase is available
  static bool _isFirebaseAvailable() {
    try {
      FirebaseAuth.instance;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check if service is available
  bool get isAvailable => _auth != null;

  // Get current user
  User? get currentUser => _auth?.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream.value(null);

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      throw Exception(
          'Firebase is not configured. Please add google-services.json');
    }

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Register with email and password
  Future<UserCredential?> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    if (_auth == null) {
      throw Exception(
          'Firebase is not configured. Please add google-services.json');
    }

    try {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await credential.user?.updateDisplayName(name);

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    if (_auth == null) return;
    await _auth!.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    if (_auth == null) {
      throw Exception(
          'Firebase is not configured. Please add google-services.json');
    }

    try {
      await _auth!.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
