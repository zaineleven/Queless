import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    UserService? userService,
  })  : _authService = authService ?? AuthService(),
        _userService = userService ?? UserService() {
    _listenToAuthState();
  }

  final AuthService _authService;
  final UserService _userService;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _profileSubscription;

  User? _firebaseUser;
  UserModel? _userProfile;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userProfile => _userProfile;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isProviderMode => _userProfile?.isProviderMode ?? false;

  void _listenToAuthState() {
    _authSubscription = _authService.authStateChanges.listen(
      (user) {
        _firebaseUser = user;
        _profileSubscription?.cancel();
        _profileSubscription = null;

        if (user == null) {
          _userProfile = null;
          _isInitializing = false;
          notifyListeners();
          return;
        }

        _subscribeToUserProfile(user.uid);
      },
      onError: (Object error) {
        _errorMessage = AuthService.mapException(error);
        _isInitializing = false;
        notifyListeners();
      },
    );
  }

  void _subscribeToUserProfile(String uid) {
    _profileSubscription = _userService.watchUserProfile(uid).listen(
      (profile) {
        _userProfile = profile;
        _isInitializing = false;
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = 'Failed to load user profile.';
        _isInitializing = false;
        notifyListeners();
      },
    );
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authService.signInWithEmail(email: email, password: password);
      return true;
    } catch (error) {
      _errorMessage = AuthService.mapException(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final credential = await _authService.registerWithEmail(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        _errorMessage = 'Registration failed. Please try again.';
        return false;
      }

      await user.updateDisplayName(name.trim());
      await _userService.createUserProfile(
        uid: user.uid,
        name: name,
        email: email,
      );
      return true;
    } catch (error) {
      _errorMessage = AuthService.mapException(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({required String name}) async {
    final uid = _firebaseUser?.uid;
    if (uid == null) {
      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      await _userService.updateUserProfile(uid: uid, name: name);
      await _firebaseUser?.updateDisplayName(name.trim());
      return true;
    } catch (_) {
      _errorMessage = 'Could not update profile. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> switchMode(String targetRole) async {
    final uid = _firebaseUser?.uid;
    if (uid == null) {
      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      await _userService.switchActiveRole(uid: uid, targetRole: targetRole);
      return true;
    } catch (_) {
      _errorMessage = 'Could not switch mode. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signOut();
    } catch (_) {
      _errorMessage = 'Failed to sign out. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
