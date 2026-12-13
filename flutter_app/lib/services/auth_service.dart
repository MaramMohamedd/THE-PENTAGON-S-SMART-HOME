
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Listen for login and logout changes.
  Stream<User?> get userChanges => _auth.authStateChanges();

  // Sign in using an existing Firebase account.
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Log out the current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Convert Firebase errors into understandable messages.
  static String message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Wrong email or password.';

      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'network-request-failed':
        return 'No internet connection.';

      case 'too-many-requests':
        return 'Too many attempts. Try again later.';

      case 'user-disabled':
        return 'This account has been disabled.';

      default:
        return e.message ?? 'Login failed.';
    }
  }
}
