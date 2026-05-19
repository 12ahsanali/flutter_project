import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../services/auth_service.dart';

enum UserRole { guest, user, owner }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserRole _currentRole = UserRole.guest;
  bool _isLoggedIn = false;
  String _currentUserName = 'Guest User';
  String _currentUserEmail = '';

  UserRole get currentRole => _currentRole;
  bool get isLoggedIn => _isLoggedIn;
  String get currentUserName => _currentUserName;
  String get currentUserEmail => _currentUserEmail;
  String get currentUserUid => _authService.currentUser?.uid ?? '';

  bool get isGuest => _currentRole == UserRole.guest;
  bool get isUser => _currentRole == UserRole.user;
  bool get isOwner => _currentRole == UserRole.owner;

  AuthProvider() {
    // Listen to Firebase Auth state changes to automatically restore the user session upon app launch
    _authService.authStateChanges.listen((User? user) async {
      if (user == null) {
        _isLoggedIn = false;
        _currentRole = UserRole.guest;
        _currentUserName = 'Guest User';
        _currentUserEmail = '';
      } else {
        _isLoggedIn = true;
        _currentUserEmail = user.email ?? '';

        try {
          final doc = await _authService.getUserData(user.uid);
          if (doc.exists && doc.data() != null) {
            final data = doc.data()!;
            _currentUserName = data['name'] ?? user.displayName ?? 'User';
            final roleStr = data['role'] ?? 'user';
            _currentRole = roleStr == 'owner' ? UserRole.owner : UserRole.user;
          } else {
            _currentUserName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
            _currentRole = UserRole.user;
          }
        } catch (e) {
          // Fallback to Firebase Auth user profile info if Firestore is busy/offline
          _currentUserName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
          _currentRole = UserRole.user;
        }
      }
      notifyListeners();
    });
  }

  /// Sign in with Firebase
  Future<bool> login(String email, String password) async {
    try {
      final user = await _authService.login(email: email, password: password);
      if (user != null) {
        // Fetch details immediately to respond without waiting for stream propagation
        final doc = await _authService.getUserData(user.uid);
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          _currentUserName = data['name'] ?? 'User';
          final roleStr = data['role'] ?? 'user';
          _currentRole = roleStr == 'owner' ? UserRole.owner : UserRole.user;
        } else {
          _currentUserName = user.displayName ?? email.split('@')[0];
          _currentRole = UserRole.user;
        }
        _currentUserEmail = email;
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      rethrow; // Rethrow to let UI catch and show explicit Firestore/Auth errors
    }
  }

  /// Sign up with Firebase, setting the username in Auth and metadata/role in Firestore
  Future<bool> signup(String name, String email, String password, bool isOwnerAccount) async {
    try {
      final user = await _authService.signup(
        name: name,
        email: email,
        password: password,
        isOwnerAccount: isOwnerAccount,
      );
      if (user != null) {
        _currentUserName = name;
        _currentUserEmail = email;
        _currentRole = isOwnerAccount ? UserRole.owner : UserRole.user;
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      rethrow; // Rethrow so signup screen can handle and show snackbar errors
    }
  }

  /// Sign out from Firebase
  Future<void> logout() async {
    try {
      await _authService.logout();
      _isLoggedIn = false;
      _currentRole = UserRole.guest;
      _currentUserName = 'Guest User';
      _currentUserEmail = '';
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
