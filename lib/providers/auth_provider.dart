import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/auth_repository.dart';

/// Status otentikasi pengguna pada aplikasi.
enum AuthStatus {
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Provider untuk mengelola state otentikasi pemilik kos
/// (loading, authenticated, unauthenticated, error).
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? repository,
  }) : _repository = repository ?? AuthRepository() {
    _init();
  }

  final AuthRepository _repository;
  StreamSubscription<AuthState>? _authStateSubscription;

  AuthStatus _status = AuthStatus.unauthenticated;
  User? _user;
  String? _errorMessage;

  /// Status otentikasi saat ini.
  AuthStatus get status => _status;

  /// Pengguna yang sedang login, atau `null` jika belum login.
  User? get user => _user;

  /// Pengguna yang sedang login (alias untuk [user]).
  User? get currentUser => _user;

  /// Pesan error terakhir jika operasi otentikasi gagal, atau `null` jika sukses.
  String? get errorMessage => _errorMessage;

  /// Bernilai `true` ketika operasi otentikasi sedang berlangsung.
  bool get isLoading => _status == AuthStatus.loading;

  /// Bernilai `true` jika pengguna saat ini terotentikasi.
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;

  /// Bernilai `true` jika tidak ada pengguna yang terotentikasi.
  bool get isUnauthenticated => _status == AuthStatus.unauthenticated;

  /// Bernilai `true` jika terjadi error pada operasi otentikasi.
  bool get hasError => _status == AuthStatus.error;

  void _init() {
    try {
      _user = _repository.currentUser;
      _status =
          _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    } catch (_) {
      _user = null;
      _status = AuthStatus.unauthenticated;
    }

    try {
      _authStateSubscription = _repository.authStateChanges.listen((data) {
        final session = data.session;
        if (session != null) {
          _user = session.user;
          _status = AuthStatus.authenticated;
          _errorMessage = null;
        } else if (data.event == AuthChangeEvent.signedOut) {
          _user = null;
          _status = AuthStatus.unauthenticated;
          _errorMessage = null;
        }
        notifyListeners();
      });
    } catch (_) {
      // Diabaikan jika authStateChanges tidak tersedia pada lingkungan test.
    }
  }

  /// Masuk dengan [email] dan [password].
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika terjadi kegagalan.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.signInWithPassword(
        email: email,
        password: password,
      );
      _user = response.user ?? _repository.currentUser;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = _parseErrorMessage(e, isLogin: true);
      notifyListeners();
      return false;
    }
  }

  /// Alias untuk [signIn].
  Future<bool> login({
    required String email,
    required String password,
  }) {
    return signIn(email: email, password: password);
  }

  /// Mendaftarkan akun baru pemilik kos menggunakan [email] dan [password].
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika terjadi kegagalan.
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.signUp(
        email: email,
        password: password,
      );
      _user = response.user ?? _repository.currentUser;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = _parseErrorMessage(e, isLogin: false);
      notifyListeners();
      return false;
    }
  }

  /// Alias untuk [signUp].
  Future<bool> register({
    required String email,
    required String password,
  }) {
    return signUp(email: email, password: password);
  }

  /// Keluar dari sesi akun pemilik yang sedang aktif.
  Future<void> signOut() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
      _user = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e is AuthException ? e.message : e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Alias untuk [signOut].
  Future<void> logout() {
    return signOut();
  }

  /// Membersihkan pesan error dan memulihkan status sesuai dengan keberadaan user.
  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status =
          _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  /// Memeriksa dan memperbarui state berdasarkan user di repository saat ini.
  void checkCurrentUser() {
    _user = _repository.currentUser;
    _status =
        _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  String _parseErrorMessage(Object error, {required bool isLogin}) {
    if (error is AuthException) {
      final messageLower = error.message.toLowerCase();
      if (isLogin) {
        if (messageLower.contains('invalid login credentials') ||
            messageLower.contains('invalid credential') ||
            messageLower.contains('invalid_grant') ||
            messageLower.contains('email atau password salah')) {
          return 'Email atau password salah';
        }
      } else {
        if (messageLower.contains('already registered') ||
            messageLower.contains('already exists') ||
            messageLower.contains('email sudah terdaftar')) {
          return 'Email sudah terdaftar';
        }
      }
      return error.message;
    }
    return error.toString();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}