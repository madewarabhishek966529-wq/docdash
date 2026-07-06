import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException, PlatformException;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/user_model.dart';

/// Wraps Google Sign-In + Supabase Auth + profile loading.
///
/// This is the ONLY authentication path in the app. There is no
/// email/password or hardcoded-credential fallback: every session is a
/// real Supabase session created from a verified Google ID token.
class AuthService {
  AuthService._() {
    // google_sign_in is now only actually used on Android/iOS - see
    // signInWithGoogle() below for why web uses a different path.
    _googleSignIn = GoogleSignIn(
      serverClientId: dotenv.env['GOOGLE_SERVER_CLIENT_ID'],
      scopes: const ['email', 'profile'],
    );
  }

  static final AuthService instance = AuthService._();

  late final GoogleSignIn _googleSignIn;

  sb.SupabaseClient get _client => sb.Supabase.instance.client;

  // ─────────────────────────────────────────────────
  // SESSION
  // ─────────────────────────────────────────────────

  /// Returns true if there is an active Supabase session.
  bool get hasSession => _client.auth.currentSession != null;

  /// Returns the current Auth user (null if not signed in).
  sb.User? get currentAuthUser => _client.auth.currentUser;

  /// Stream that emits on every auth state change (sign-in, sign-out,
  /// token refresh, session restored from disk on app restart, etc.).
  Stream<sb.AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // ─────────────────────────────────────────────────
  // GOOGLE SIGN-IN
  // ─────────────────────────────────────────────────

  /// On Web: hands off to Supabase's own OAuth redirect flow.
  /// On Android/iOS: uses the native Google account picker + ID token.
  ///
  /// These are split because `google_sign_in`'s web implementation (built
  /// on Google Identity Services) frequently returns a null ID token when
  /// `signIn()` is called programmatically - it's designed around a
  /// rendered button / One Tap prompt, not a plain button tap. Supabase's
  /// `signInWithOAuth` redirect flow has none of that limitation and is
  /// the flow Supabase's own docs recommend for web.
  Future<AuthResult> signInWithGoogle() {
    return kIsWeb ? _signInWithGoogleOnWeb() : _signInWithGoogleNative();
  }

  Future<AuthResult> _signInWithGoogleOnWeb() async {
    try {
      // This navigates the whole page to Google's consent screen and back
      // to `redirectTo`. Execution effectively stops here - there's no
      // "result" to return on this call. When the browser lands back on
      // the app, supabase_flutter parses the auth code from the URL
      // automatically and fires an auth-state event, which
      // AuthProvider's listener (already subscribed) picks up and turns
      // into a normal authenticated state.
      await _client.auth.signInWithOAuth(
        sb.OAuthProvider.google,
        redirectTo: Uri.base.origin,
      );
      return AuthResult.pending();
    } on sb.AuthException catch (e, st) {
      _logError('AuthException starting web Google OAuth', e, st);
      return AuthResult.failure(e.message);
    } catch (e, st) {
      _logError('Unexpected error starting web Google OAuth', e, st);
      return AuthResult.failure(
        _debugSuffix('Could not start Google sign-in.', e.toString()),
      );
    }
  }

  Future<AuthResult> _signInWithGoogleNative() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User backed out of the account picker – not an error.
        return AuthResult.cancelled();
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        return AuthResult.failure(
          'Google did not return the credentials needed to sign in. '
          'Please try again.',
        );
      }

      final res = await _client.auth.signInWithIdToken(
        provider: sb.OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = res.user;
      if (user == null) {
        return AuthResult.failure('Sign-in failed. Please try again.');
      }

      // A DB trigger (public.handle_new_user) creates the `public.users`
      // row synchronously when the auth.users row is inserted, so this
      // should be available immediately. A couple of short retries guard
      // against the row not being visible yet on a freshly created account.
      final profile = await _fetchProfileWithRetry(user.id);

      return AuthResult.success(
        profile ?? _minimalUser(user, googleUser.displayName, googleUser.photoUrl),
      );
    } on sb.AuthException catch (e, st) {
      _logError('AuthException during Google sign-in', e, st);
      return AuthResult.failure(e.message);
    } on sb.PostgrestException catch (e, st) {
      // Thrown by the profile fetch/update calls, not the sign-in call
      // itself — almost always an RLS policy or schema mismatch.
      _logError('PostgrestException during Google sign-in', e, st);
      return AuthResult.failure(
        _debugSuffix('Could not load your profile.', e.message),
      );
    } on MissingPluginException catch (e, st) {
      // The google_sign_in plugin isn't wired up on this platform build
      // (most commonly: `flutter create .` was never run to generate
      // android/ios, or the app wasn't rebuilt after adding the plugin).
      _logError('MissingPluginException during Google sign-in', e, st);
      return AuthResult.failure(
        'Google Sign-In isn\'t set up for this platform build yet. Run '
        '`flutter create .` to generate android/ios, then fully rebuild '
        '(not hot-reload) the app.',
      );
    } on SocketException catch (e, st) {
      _logError('SocketException during Google sign-in', e, st);
      return AuthResult.failure(
        'No internet connection. Check your network and try again.',
      );
    } on TimeoutException catch (e, st) {
      _logError('TimeoutException during Google sign-in', e, st);
      return AuthResult.failure('The request timed out. Please try again.');
    } on PlatformException catch (e, st) {
      _logError('PlatformException during Google sign-in', e, st);
      return AuthResult.failure(_mapGoogleError(e));
    } catch (e, st) {
      _logError('Unexpected error during Google sign-in', e, st);
      return AuthResult.failure(_debugSuffix(
        'Something went wrong. Please try again.',
        e.toString(),
      ));
    }
  }

  /// Prints the real exception + stack trace to the console (visible in
  /// `flutter run` / `flutter logs` / your IDE's debug console) in every
  /// build mode. This is what you should check first when the UI shows a
  /// generic error message.
  void _logError(String context, Object error, StackTrace st) {
    debugPrint('[AuthService] $context: $error');
    if (kDebugMode) {
      debugPrintStack(stackTrace: st, label: context);
    }
  }

  /// In debug builds, appends the raw exception text so you can see
  /// exactly what failed while developing. In release builds, users only
  /// ever see the clean, friendly [message].
  String _debugSuffix(String message, String detail) {
    if (kDebugMode) return '$message\n[debug] $detail';
    return message;
  }

  String _mapGoogleError(PlatformException e) {
    switch (e.code) {
      case 'sign_in_canceled':
      case 'SIGN_IN_CANCELLED':
        return 'Sign-in was cancelled.';
      case 'network_error':
        return 'No internet connection. Check your network and try again.';
      default:
        return 'Google sign-in failed. Please try again.';
    }
  }

  // ─────────────────────────────────────────────────
  // SIGN OUT
  // ─────────────────────────────────────────────────

  Future<void> signOut() async {
    await Future.wait([
      _client.auth.signOut(),
      // Best-effort: also clear the cached Google account so the next
      // sign-in shows the account picker instead of silently reusing it.
      // Only relevant on native - web never touches this plugin.
      if (!kIsWeb) _googleSignIn.signOut().catchError((_) {}),
    ]);
  }

  // ─────────────────────────────────────────────────
  // PROFILE
  // ─────────────────────────────────────────────────

  /// Loads the current user's `public.users` row.
  Future<UserModel?> getCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    return _fetchProfile(uid);
  }

  Future<AuthResult> updateProfile(UserModel updatedUser) async {
    try {
      final map = updatedUser.toMap()
        ..remove('id')
        ..remove('role') // role change not allowed via client
        ..remove('created_at');

      await _client.from('users').update(map).eq('id', updatedUser.id);
      return AuthResult.success(updatedUser);
    } catch (e) {
      return AuthResult.failure('Profile update failed: $e');
    }
  }

  // ─────────────────────────────────────────────────
  // PRIVATE HELPERS
  // ─────────────────────────────────────────────────

  Future<UserModel?> _fetchProfile(String uid) async {
    final data =
        await _client.from('users').select().eq('id', uid).maybeSingle();
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  Future<UserModel?> _fetchProfileWithRetry(
    String uid, {
    int attempts = 3,
    Duration delay = const Duration(milliseconds: 350),
  }) async {
    for (var i = 0; i < attempts; i++) {
      final profile = await _fetchProfile(uid);
      if (profile != null) return profile;
      if (i < attempts - 1) await Future.delayed(delay);
    }
    return null;
  }

  UserModel _minimalUser(sb.User u, String? displayName, String? photoUrl) =>
      UserModel(
        id: u.id,
        name: displayName ?? (u.email?.split('@').first ?? 'User'),
        email: u.email ?? '',
        avatarUrl: photoUrl,
        createdAt: DateTime.now(),
      );
}

// ─────────────────────────────────────────────────
// Result wrapper
// ─────────────────────────────────────────────────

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

  factory AuthResult.success(UserModel user) =>
      AuthResult._(user: user, isSuccess: true);

  factory AuthResult.failure(String message) =>
      AuthResult._(errorMessage: message, isSuccess: false);

  /// The user closed the Google account picker without choosing an
  /// account. Distinct from a real failure so the UI can stay silent
  /// instead of showing an error SnackBar.
  factory AuthResult.cancelled() =>
      AuthResult._(isSuccess: false, isCancelled: true);

  /// A web OAuth redirect is in flight - the page is about to navigate
  /// away, so there's nothing more for the caller to do with this result.
  factory AuthResult.pending() =>
      AuthResult._(isSuccess: false, isPending: true);
}
