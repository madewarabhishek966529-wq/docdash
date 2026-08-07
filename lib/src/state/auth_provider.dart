import 'dart:async';

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  StreamSubscription? _authSub;

  UserModel? _user;
  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;

  UserModel? get user => _user;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  // ─────────────────────────────────────────────
  // INIT – call once from the splash screen. Restores any session
  // Supabase already persisted to disk, so app restarts auto-login.
  // ─────────────────────────────────────────────

  Future<void> initialize() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final user = await _authService.getCurrentUser().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    } finally {
      notifyListeners();
    }

    try {
      _authSub ??= _authService.authStateChanges.listen((fbUser) async {
        if (fbUser == null) {
          if (_status != AuthStatus.unauthenticated) {
            _user = null;
            _status = AuthStatus.unauthenticated;
            notifyListeners();
          }
        } else if (_user == null) {
          final profile = await _authService.getCurrentUser();
          if (profile != null) {
            _user = profile;
            _status = AuthStatus.authenticated;
            notifyListeners();
          }
        }
      });
    } catch (_) {}
  }

  void loginAsGuest() {
    _user = UserModel(
      id: 'guest_user',
      name: 'Alex Johnson',
      email: 'alex.johnson@docdash.com',
      createdAt: DateTime.now(),
    );
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // GOOGLE SIGN-IN
  // ─────────────────────────────────────────────

  Future<bool> signInWithGoogle() async {
    _setLoading();
    final result = await _authService.signInWithGoogle();

    if (result.isPending) {
      // Web: a full-page OAuth redirect is in flight and the page is
      // about to navigate away. Leave status as `loading` - there is
      // nothing else to do here, and the auth-state listener will pick
      // up the resulting session once the browser lands back on the app.
      return false;
    }

    if (result.isCancelled) {
      // Not an error – just go back to the login screen quietly.
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      notifyListeners();
      return false;
    }

    return _handleResult(result);
  }

  // ─────────────────────────────────────────────
  // SIGN OUT
  // ─────────────────────────────────────────────

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // PROFILE UPDATE
  // ─────────────────────────────────────────────

  Future<bool> updateProfile(UserModel updatedUser) async {
    final result = await _authService.updateProfile(updatedUser);
    if (result.isSuccess) {
      _user = result.user;
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // PRIVATE HELPERS
  // ─────────────────────────────────────────────

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  bool _handleResult(AuthResult result) {
    if (result.isSuccess) {
      _user = result.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage;
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }
}
