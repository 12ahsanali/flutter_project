import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of auth state changes (used to automatically keep the user logged in)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get the currently authenticated Firebase user
  User? get currentUser => _auth.currentUser;

  /// Register a new user with Email, Password, Name, and Role
  Future<User?> signup({
    required String name,
    required String email,
    required String password,
    required bool isOwnerAccount,
  }) async {
    try {
      // 1. Create the user in Firebase Auth
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;
      if (user != null) {
        // 2. Set the display name on the Firebase User Profile
        await user.updateDisplayName(name);

        // 3. Store user role and metadata in Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'password': password,
          'role': isOwnerAccount ? 'owner' : 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return user;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in an existing user with Email and Password
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out the current user
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Retrieve the user document from Firestore
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }
}
