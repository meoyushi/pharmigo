import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import '../../firebase_options.dart';
import '../../shared/models/models.dart';

class AuthState {
  final AppUser? user;
  final String phone;
  final bool busy;

  /// True while the app checks for an existing Firebase session at startup
  /// (e.g. after a browser refresh). The router waits on /loading meanwhile.
  final bool restoring;
  final String? error;

  const AuthState({
    this.user,
    this.phone = '',
    this.busy = false,
    this.restoring = false,
    this.error,
  });

  AuthState copyWith({
    AppUser? user,
    String? phone,
    bool? busy,
    bool? restoring,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      phone: phone ?? this.phone,
      busy: busy ?? this.busy,
      restoring: restoring ?? this.restoring,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  String? _verificationId;
  ConfirmationResult? _confirmationResult;

  bool get _demo => Config.demoMode;
  bool get _firebaseReady => !_demo && DefaultFirebaseOptions.isConfigured;

  @override
  AuthState build() {
    onUnauthorized = () => unawaited(signOut());
    ref.onDispose(() => onUnauthorized = null);

    if (_demo) return const AuthState();
    if (!DefaultFirebaseOptions.isConfigured) {
      // Live mode without Firebase: never fall back to demo login.
      return const AuthState(
        error: 'Login is not configured. Run "flutterfire configure", '
            'or start the app with --dart-define=DEMO_MODE=true.',
      );
    }
    Future.microtask(_restoreSession);
    return const AuthState(restoring: true);
  }

  /// After a browser refresh Firebase still has the login, but our in-memory
  /// user (with role) is gone. Reload it from GET /me.
  Future<void> _restoreSession() async {
    final firebaseUser = FirebaseAuth.instance.currentUser ??
        await FirebaseAuth.instance
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 5), onTimeout: () => null);
    if (firebaseUser == null) {
      state = state.copyWith(restoring: false);
      return;
    }
    try {
      final user = await _loadProfile();
      state = state.copyWith(user: user, restoring: false);
    } catch (_) {
      state = state.copyWith(restoring: false, clearUser: true);
    }
  }

  Future<bool> sendOtp(String phoneNumber) async {
    state = AuthState(phone: phoneNumber, busy: true);
    if (_demo) {
      state = state.copyWith(busy: false);
      return true;
    }
    if (!_firebaseReady) {
      state = state.copyWith(
        busy: false,
        error: 'Login is not configured on this build.',
      );
      return false;
    }

    try {
      if (kIsWeb) {
        _confirmationResult = await FirebaseAuth.instance.signInWithPhoneNumber(
          '+91$phoneNumber',
        );
        state = state.copyWith(busy: false);
        return true;
      }

      // Android/iOS: verifyPhoneNumber returns BEFORE the SMS is sent, so wait
      // for codeSent or verificationFailed before moving to the OTP screen.
      final result = Completer<bool>();
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phoneNumber',
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          // Android can read the SMS itself and sign in without typing.
          await FirebaseAuth.instance.signInWithCredential(credential);
          await _finishLogin();
          if (!result.isCompleted) result.complete(true);
        },
        verificationFailed: (exception) {
          state = state.copyWith(
            busy: false,
            error: exception.message ?? 'Could not send verification code.',
          );
          if (!result.isCompleted) result.complete(false);
        },
        codeSent: (verificationId, _) {
          _verificationId = verificationId;
          state = state.copyWith(busy: false);
          if (!result.isCompleted) result.complete(true);
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
      return await result.future;
    } on FirebaseAuthException catch (exception) {
      state = state.copyWith(
        busy: false,
        error: exception.message ?? 'Could not send verification code.',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        busy: false,
        error: 'Could not send OTP. Check your connection and try again.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    state = state.copyWith(busy: true, clearError: true);

    if (_demo) {
      if (otp != '123456') {
        state = state.copyWith(
          busy: false,
          error: 'Incorrect code. Use 123456 in demo mode.',
        );
        return false;
      }
      final user = AppUser(
        id: 'demo-user',
        phone: '+91${state.phone}',
        role: state.phone.endsWith('0')
            ? UserRole.admin
            : state.phone.endsWith('2')
            ? UserRole.pharmacist
            : UserRole.patient,
        name: 'Demo User',
      );
      state = state.copyWith(user: user, busy: false, clearError: true);
      return true;
    }

    try {
      if (kIsWeb) {
        final confirmation = _confirmationResult;
        if (confirmation == null) {
          state = state.copyWith(
            busy: false,
            error: 'Request a verification code before continuing.',
          );
          return false;
        }
        await confirmation.confirm(otp);
      } else {
        final verificationId = _verificationId;
        if (verificationId == null) {
          state = state.copyWith(
            busy: false,
            error: 'Request a verification code before continuing.',
          );
          return false;
        }
        await FirebaseAuth.instance.signInWithCredential(
          PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: otp,
          ),
        );
      }
      return await _finishLogin();
    } on FirebaseAuthException catch (exception) {
      state = state.copyWith(
        busy: false,
        error: exception.code == 'invalid-verification-code'
            ? 'That code is not correct.'
            : exception.message ?? 'The verification code was not accepted.',
      );
      return false;
    }
  }

  Future<bool> _finishLogin() async {
    try {
      final user = await _loadProfile();
      state = state.copyWith(user: user, busy: false, clearError: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        busy: false,
        error: apiErrorMessage(
          error,
          fallback: 'Could not load your account. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<AppUser> _loadProfile() async {
    final response = await apiClient.get<Map<String, dynamic>>('/me');
    final data = response.data;
    if (data == null) {
      throw const FormatException('The account response was empty.');
    }
    return AppUser(
      id: data['id'].toString(),
      phone: data['phone'] as String? ?? '',
      role: UserRole.values.byName(data['role'] as String),
      name: data['name'] as String? ?? '',
    );
  }

  Future<void> signOut() async {
    if (_firebaseReady) await FirebaseAuth.instance.signOut();
    _verificationId = null;
    _confirmationResult = null;
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
