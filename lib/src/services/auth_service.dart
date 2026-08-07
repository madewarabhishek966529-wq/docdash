import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

class AuthService {
  AuthService._() {
    _googleSignIn = GoogleSignIn(
      scopes: const ['email', 'profile'],
    );
  }

  static final AuthService instance = AuthService._();

  late final GoogleSignIn _googleSignIn;

  fb_auth.FirebaseAuth? get _firebaseAuth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return fb_auth.FirebaseAuth.instance;
      }
    } catch (_) {}
    return null;
  }

  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseFirestore.instance;
      }
    } catch (_) {}
    return null;
  }

  bool get hasSession => _firebaseAuth?.currentUser != null;

  fb_auth.User? get currentAuthUser => _firebaseAuth?.currentUser;

  Stream<fb_auth.User?> get authStateChanges =>
      _firebaseAuth?.authStateChanges() ?? const Stream.empty();

  Future<AuthResult> signInWithGoogle() async {
    try {
      final auth = _firebaseAuth;
      if (auth == null) {
        return AuthResult.success(_fallbackUser('Google User'));
      }

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return AuthResult.cancelled();
      }

      final googleAuth = await googleUser.authentication;
      final credential = fb_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await auth.signInWithCredential(credential);
      final fbUser = userCredential.user;

      if (fbUser == null) {
        return AuthResult.failure('Google Sign-In failed.');
      }

      final userModel = UserModel(
        id: fbUser.uid,
        name: fbUser.displayName ?? (fbUser.email?.split('@').first ?? 'User'),
        email: fbUser.email ?? '',
        avatarUrl: fbUser.photoURL,
        createdAt: DateTime.now(),
      );

      try {
        await _firestore?.collection('users').doc(fbUser.uid).set(userModel.toMap(), SetOptions(merge: true));
      } catch (_) {}

      return AuthResult.success(userModel);
    } catch (e) {
      return AuthResult.failure('Google sign-in error: $e');
    }
  }

  Future<AuthResult> signInAnonymously() async {
    try {
      final auth = _firebaseAuth;
      if (auth != null) {
        final userCredential = await auth.signInAnonymously();
        final fbUser = userCredential.user;
        final guestUser = UserModel(
          id: fbUser?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Alex Johnson',
          email: 'alex.johnson@docdash.com',
          createdAt: DateTime.now(),
        );
        return AuthResult.success(guestUser);
      }
    } catch (_) {}

    return AuthResult.success(_fallbackUser('Alex Johnson'));
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth?.signOut();
      if (!kIsWeb) {
        await _googleSignIn.signOut().catchError((_) => null);
      }
    } catch (_) {}
  }

  Future<UserModel?> getCurrentUser() async {
    final fbUser = _firebaseAuth?.currentUser;
    if (fbUser == null) return null;

    try {
      final doc = await _firestore?.collection('users').doc(fbUser.uid).get();
      if (doc != null && doc.exists && doc.data() != null) {
        return UserModel.fromMap({...doc.data()!, 'id': doc.id});
      }
    } catch (_) {}

    return UserModel(
      id: fbUser.uid,
      name: fbUser.displayName ?? (fbUser.email?.split('@').first ?? 'Alex'),
      email: fbUser.email ?? 'alex.johnson@docdash.com',
      avatarUrl: fbUser.photoURL,
      createdAt: DateTime.now(),
    );
  }

  Future<AuthResult> updateProfile(UserModel updatedUser) async {
    try {
      await _firestore?.collection('users').doc(updatedUser.id).set(updatedUser.toMap(), SetOptions(merge: true));
      return AuthResult.success(updatedUser);
    } catch (e) {
      return AuthResult.failure('Profile update failed: $e');
    }
  }

  UserModel _fallbackUser(String name) {
    return UserModel(
      id: 'guest_user',
      name: name,
      email: 'alex.johnson@docdash.com',
      createdAt: DateTime.now(),
    );
  }
}

class AuthResult {
  final UserModel? user;
  final String? errorMessage;
  final bool isSuccess;
  final bool isCancelled;
  final bool isPending;

  AuthResult._({
    this.user,
    this.errorMessage,
    required this.isSuccess,
    this.isCancelled = false,
    this.isPending = false,
  });

  factory AuthResult.success(UserModel user) => AuthResult._(user: user, isSuccess: true);
  factory AuthResult.failure(String message) => AuthResult._(errorMessage: message, isSuccess: false);
  factory AuthResult.cancelled() => AuthResult._(isSuccess: false, isCancelled: true);
  factory AuthResult.pending() => AuthResult._(isSuccess: false, isPending: true);
}
