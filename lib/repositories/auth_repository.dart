import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository untuk mengelola otentikasi pengguna melalui Supabase Auth.
///
/// Menyediakan fungsi:
/// - Pendaftaran akun baru ([signUp])
/// - Masuk dengan email & password ([signInWithPassword] / [signIn])
/// - Keluar dari akun ([signOut])
/// - Mengambil data user yang sedang aktif ([currentUser] / [getCurrentUser])
class AuthRepository {
  AuthRepository({
    this._client,
    this._authClient,
  });

  final SupabaseClient? _client;
  final GoTrueClient? _authClient;

  GoTrueClient get _auth =>
      _authClient ?? _client?.auth ?? Supabase.instance.client.auth;

  /// Mengembalikan user yang sedang login saat ini, atau `null` jika belum login.
  User? get currentUser => _auth.currentUser;

  /// Mengembalikan user yang sedang login saat ini (alias untuk [currentUser]).
  User? getCurrentUser() => currentUser;

  /// Mengembalikan sesi otentikasi yang aktif saat ini, atau `null` jika tidak ada.
  Session? get currentSession => _auth.currentSession;

  /// Stream perubahan status otentikasi (signedIn, signedOut, dsb.).
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// Mendaftarkan akun baru menggunakan [email] dan [password].
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return _auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Masuk menggunakan [email] dan [password].
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Alias untuk [signInWithPassword].
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return signInWithPassword(email: email, password: password);
  }

  /// Keluar dari sesi otentikasi saat ini.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}