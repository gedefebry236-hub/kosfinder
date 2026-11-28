import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeGoTrueClient implements GoTrueClient {
  User? _currentUser;
  Session? _currentSession;

  String? lastSignUpEmail;
  String? lastSignUpPassword;
  String? lastSignInEmail;
  String? lastSignInPassword;
  bool signOutCalled = false;

  AuthResponse? signUpResult;
  AuthException? signUpError;

  AuthResponse? signInResult;
  AuthException? signInError;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  @override
  User? get currentUser => _currentUser;

  @override
  Session? get currentSession => _currentSession;

  @override
  Stream<AuthState> get onAuthStateChange => _authStateController.stream;

  @override
  Future<AuthResponse> signUp({
    String? email,
    required String password,
    String? phone,
    String? emailRedirectTo,
    Map<String, dynamic>? data,
    String? captchaToken,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    lastSignUpEmail = email;
    lastSignUpPassword = password;

    if (signUpError != null) {
      throw signUpError!;
    }

    final response = signUpResult ??
        AuthResponse(
          user: User(
            id: 'mock-user-id',
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: DateTime.now().toIso8601String(),
            email: email,
          ),
        );
    _currentUser = response.user;
    _currentSession = response.session;
    return response;
  }

  @override
  Future<AuthResponse> signInWithPassword({
    String? email,
    String? phone,
    required String password,
    String? captchaToken,
  }) async {
    lastSignInEmail = email;
    lastSignInPassword = password;

    if (signInError != null) {
      throw signInError!;
    }

    final response = signInResult ??
        AuthResponse(
          session: Session(
            accessToken: 'mock-access-token',
            tokenType: 'bearer',
            user: User(
              id: 'mock-user-id',
              appMetadata: const {},
              userMetadata: const {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
              email: email,
            ),
          ),
          user: User(
            id: 'mock-user-id',
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: DateTime.now().toIso8601String(),
            email: email,
          ),
        );
    _currentUser = response.user;
    _currentSession = response.session;
    return response;
  }

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    signOutCalled = true;
    _currentUser = null;
    _currentSession = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSupabaseClient implements SupabaseClient {
  _FakeSupabaseClient(this._auth);

  final GoTrueClient _auth;

  @override
  GoTrueClient get auth => _auth;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AuthRepository', () {
    late _FakeGoTrueClient fakeAuth;
    late AuthRepository repository;

    setUp(() {
      fakeAuth = _FakeGoTrueClient();
      repository = AuthRepository(authClient: fakeAuth);
    });

    test('membuat instance dengan SupabaseClient', () {
      final fakeClient = _FakeSupabaseClient(fakeAuth);
      final repoWithClient = AuthRepository(client: fakeClient);
      expect(repoWithClient.currentUser, isNull);
    });

    test('currentUser dan getCurrentUser mengembalikan null saat belum login', () {
      expect(repository.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
      expect(repository.currentSession, isNull);
    });

    test('signUp berhasil mendaftarkan akun baru', () async {
      const email = 'pemilik@example.com';
      const password = 'password123';

      final response = await repository.signUp(
        email: email,
        password: password,
      );

      expect(fakeAuth.lastSignUpEmail, email);
      expect(fakeAuth.lastSignUpPassword, password);
      expect(response.user, isNotNull);
      expect(response.user?.email, email);
      expect(repository.currentUser?.email, email);
    });

    test('signUp gagal melempar AuthException saat email sudah terdaftar', () async {
      fakeAuth.signUpError = const AuthException('Email sudah terdaftar');

      expect(
        () => repository.signUp(
          email: 'duplikat@example.com',
          password: 'password123',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Email sudah terdaftar',
          ),
        ),
      );
    });

    test('signInWithPassword dan signIn berhasil login dan menyimpan session', () async {
      const email = 'pemilik@example.com';
      const password = 'password123';

      final response = await repository.signInWithPassword(
        email: email,
        password: password,
      );

      expect(fakeAuth.lastSignInEmail, email);
      expect(fakeAuth.lastSignInPassword, password);
      expect(response.user?.email, email);
      expect(response.session, isNotNull);
      expect(repository.currentUser?.email, email);
      expect(repository.getCurrentUser()?.email, email);
      expect(repository.currentSession, isNotNull);

      // Uji juga alias signIn
      final aliasResponse = await repository.signIn(
        email: email,
        password: password,
      );
      expect(aliasResponse.user?.email, email);
    });

    test('signInWithPassword gagal melempar AuthException saat kredensial salah', () async {
      fakeAuth.signInError = const AuthException('Email atau password salah');

      expect(
        () => repository.signInWithPassword(
          email: 'pemilik@example.com',
          password: 'wrongpassword',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Email atau password salah',
          ),
        ),
      );
    });

    test('signOut berhasil menghapus user dan session yang aktif', () async {
      // Login terlebih dahulu
      await repository.signIn(
        email: 'pemilik@example.com',
        password: 'password123',
      );
      expect(repository.currentUser, isNotNull);
      expect(repository.currentSession, isNotNull);

      // Sign out
      await repository.signOut();

      expect(fakeAuth.signOutCalled, isTrue);
      expect(repository.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
      expect(repository.currentSession, isNull);
    });

    test('authStateChanges meneruskan stream status otentikasi', () {
      expect(repository.authStateChanges, isA<Stream<AuthState>>());
    });
  });
}
