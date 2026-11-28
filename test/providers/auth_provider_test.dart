import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  User? mockUser;
  Session? mockSession;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  String? lastSignInEmail;
  String? lastSignInPassword;
  String? lastSignUpEmail;
  String? lastSignUpPassword;
  bool signOutCalled = false;

  AuthResponse? signInResult;
  Object? signInError;

  AuthResponse? signUpResult;
  Object? signUpError;

  Object? signOutError;

  @override
  User? get currentUser => mockUser;

  @override
  User? getCurrentUser() => mockUser;

  @override
  Session? get currentSession => mockSession;

  @override
  Stream<AuthState> get authStateChanges => _authStateController.stream;

  void emitAuthState(AuthState state) {
    _authStateController.add(state);
  }

  void dispose() {
    _authStateController.close();
  }

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    lastSignInEmail = email;
    lastSignInPassword = password;

    if (signInError != null) {
      throw signInError!;
    }

    final user = User(
      id: 'mock-user-id',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    mockUser = user;
    return signInResult ?? AuthResponse(user: user);
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return signInWithPassword(email: email, password: password);
  }

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    lastSignUpEmail = email;
    lastSignUpPassword = password;

    if (signUpError != null) {
      throw signUpError!;
    }

    final user = User(
      id: 'mock-user-id',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    mockUser = user;
    return signUpResult ?? AuthResponse(user: user);
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;

    if (signOutError != null) {
      throw signOutError!;
    }

    mockUser = null;
    mockSession = null;
  }
}

void main() {
  group('AuthProvider', () {
    late _FakeAuthRepository fakeRepository;
    late AuthProvider authProvider;

    setUp(() {
      fakeRepository = _FakeAuthRepository();
      authProvider = AuthProvider(repository: fakeRepository);
    });

    tearDown(() {
      authProvider.dispose();
      fakeRepository.dispose();
    });

    test('initial state bernilai unauthenticated saat tidak ada user aktif', () {
      expect(authProvider.status, AuthStatus.unauthenticated);
      expect(authProvider.user, isNull);
      expect(authProvider.currentUser, isNull);
      expect(authProvider.errorMessage, isNull);
      expect(authProvider.isLoading, isFalse);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.isUnauthenticated, isTrue);
      expect(authProvider.hasError, isFalse);
    });

    test('initial state bernilai authenticated saat repository memiliki user aktif', () {
      final activeUser = User(
        id: 'user-123',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: 'pemilik@example.com',
      );
      fakeRepository.mockUser = activeUser;

      final provider = AuthProvider(repository: fakeRepository);
      addTearDown(provider.dispose);

      expect(provider.status, AuthStatus.authenticated);
      expect(provider.user, activeUser);
      expect(provider.currentUser?.email, 'pemilik@example.com');
      expect(provider.isAuthenticated, isTrue);
      expect(provider.isUnauthenticated, isFalse);
    });

    group('login / signIn (US06)', () {
      test('login berhasil mengubah state loading -> authenticated', () async {
        const email = 'pemilik@example.com';
        const password = 'password123';

        final statusHistory = <AuthStatus>[];
        authProvider.addListener(() {
          statusHistory.add(authProvider.status);
        });

        final result = await authProvider.login(
          email: email,
          password: password,
        );

        expect(result, isTrue);
        expect(fakeRepository.lastSignInEmail, email);
        expect(fakeRepository.lastSignInPassword, password);
        expect(authProvider.status, AuthStatus.authenticated);
        expect(authProvider.isAuthenticated, isTrue);
        expect(authProvider.isUnauthenticated, isFalse);
        expect(authProvider.user?.email, email);
        expect(authProvider.errorMessage, isNull);

        expect(statusHistory, [
          AuthStatus.loading,
          AuthStatus.authenticated,
        ]);
      });

      test('signIn alias berfungsi sama persis dengan login', () async {
        const email = 'pemilik@example.com';
        const password = 'password123';

        final result = await authProvider.signIn(
          email: email,
          password: password,
        );

        expect(result, isTrue);
        expect(authProvider.status, AuthStatus.authenticated);
        expect(authProvider.user?.email, email);
      });

      test('login gagal mengubah state loading -> error dan menampilkan pesan yang sesuai', () async {
        fakeRepository.signInError = const AuthException('Invalid login credentials');

        final statusHistory = <AuthStatus>[];
        authProvider.addListener(() {
          statusHistory.add(authProvider.status);
        });

        final result = await authProvider.login(
          email: 'pemilik@example.com',
          password: 'wrongpassword',
        );

        expect(result, isFalse);
        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.hasError, isTrue);
        expect(authProvider.isAuthenticated, isFalse);
        expect(authProvider.user, isNull);
        expect(authProvider.errorMessage, 'Email atau password salah');

        expect(statusHistory, [
          AuthStatus.loading,
          AuthStatus.error,
        ]);
      });

      test('login menangani generic Exception', () async {
        fakeRepository.signInError = Exception('Koneksi internet bermasalah');

        final result = await authProvider.login(
          email: 'pemilik@example.com',
          password: 'password123',
        );

        expect(result, isFalse);
        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.errorMessage, contains('Koneksi internet bermasalah'));
      });
    });

    group('register / signUp (US05)', () {
      test('register berhasil mengubah state loading -> authenticated', () async {
        const email = 'pemilikbaru@example.com';
        const password = 'password123';

        final statusHistory = <AuthStatus>[];
        authProvider.addListener(() {
          statusHistory.add(authProvider.status);
        });

        final result = await authProvider.register(
          email: email,
          password: password,
        );

        expect(result, isTrue);
        expect(fakeRepository.lastSignUpEmail, email);
        expect(fakeRepository.lastSignUpPassword, password);
        expect(authProvider.status, AuthStatus.authenticated);
        expect(authProvider.isAuthenticated, isTrue);
        expect(authProvider.user?.email, email);
        expect(authProvider.errorMessage, isNull);

        expect(statusHistory, [
          AuthStatus.loading,
          AuthStatus.authenticated,
        ]);
      });

      test('signUp alias berfungsi sama persis dengan register', () async {
        const email = 'pemilikbaru@example.com';
        const password = 'password123';

        final result = await authProvider.signUp(
          email: email,
          password: password,
        );

        expect(result, isTrue);
        expect(authProvider.status, AuthStatus.authenticated);
        expect(authProvider.user?.email, email);
      });

      test('register gagal saat email sudah terdaftar mengubah state loading -> error', () async {
        fakeRepository.signUpError = const AuthException('User already registered');

        final statusHistory = <AuthStatus>[];
        authProvider.addListener(() {
          statusHistory.add(authProvider.status);
        });

        final result = await authProvider.register(
          email: 'duplikat@example.com',
          password: 'password123',
        );

        expect(result, isFalse);
        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.hasError, isTrue);
        expect(authProvider.isAuthenticated, isFalse);
        expect(authProvider.user, isNull);
        expect(authProvider.errorMessage, 'Email sudah terdaftar');

        expect(statusHistory, [
          AuthStatus.loading,
          AuthStatus.error,
        ]);
      });

      test('register meneruskan pesan AuthException lain', () async {
        fakeRepository.signUpError = const AuthException('Password too short');

        final result = await authProvider.register(
          email: 'pemilik@example.com',
          password: '123',
        );

        expect(result, isFalse);
        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.errorMessage, 'Password too short');
      });
    });

    group('logout / signOut (US10)', () {
      test('logout berhasil mengubah state loading -> unauthenticated dan menghapus user', () async {
        // Login dulu
        await authProvider.login(
          email: 'pemilik@example.com',
          password: 'password123',
        );
        expect(authProvider.isAuthenticated, isTrue);

        final statusHistory = <AuthStatus>[];
        authProvider.addListener(() {
          statusHistory.add(authProvider.status);
        });

        await authProvider.logout();

        expect(fakeRepository.signOutCalled, isTrue);
        expect(authProvider.status, AuthStatus.unauthenticated);
        expect(authProvider.isAuthenticated, isFalse);
        expect(authProvider.isUnauthenticated, isTrue);
        expect(authProvider.user, isNull);
        expect(authProvider.errorMessage, isNull);

        expect(statusHistory, [
          AuthStatus.loading,
          AuthStatus.unauthenticated,
        ]);
      });

      test('signOut alias berfungsi sama persis dengan logout', () async {
        await authProvider.login(
          email: 'pemilik@example.com',
          password: 'password123',
        );
        expect(authProvider.isAuthenticated, isTrue);

        await authProvider.signOut();

        expect(fakeRepository.signOutCalled, isTrue);
        expect(authProvider.status, AuthStatus.unauthenticated);
      });

      test('signOut gagal mengubah state ke error', () async {
        fakeRepository.signOutError = const AuthException('Gagal keluar dari sesi');

        await authProvider.signOut();

        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.errorMessage, 'Gagal keluar dari sesi');
      });
    });

    group('clearError & checkCurrentUser', () {
      test('clearError membersihkan error dan memulihkan status unauthenticated saat tidak ada user', () async {
        fakeRepository.signInError = const AuthException('Email atau password salah');
        await authProvider.login(
          email: 'pemilik@example.com',
          password: 'wrong',
        );

        expect(authProvider.status, AuthStatus.error);
        expect(authProvider.errorMessage, isNotNull);

        var notified = false;
        authProvider.addListener(() {
          notified = true;
        });

        authProvider.clearError();

        expect(notified, isTrue);
        expect(authProvider.errorMessage, isNull);
        expect(authProvider.status, AuthStatus.unauthenticated);
      });

      test('checkCurrentUser memperbarui user dan status dari repository', () {
        final newUser = User(
          id: 'user-999',
          appMetadata: const {},
          userMetadata: const {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
          email: 'baru@example.com',
        );
        fakeRepository.mockUser = newUser;

        var notified = false;
        authProvider.addListener(() {
          notified = true;
        });

        authProvider.checkCurrentUser();

        expect(notified, isTrue);
        expect(authProvider.user, newUser);
        expect(authProvider.status, AuthStatus.authenticated);
      });
    });

    group('authStateChanges stream listener', () {
      test('mengubah state menjadi authenticated saat menerima sesi masuk', () async {
        final streamUser = User(
          id: 'stream-user-id',
          appMetadata: const {},
          userMetadata: const {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
          email: 'stream@example.com',
        );
        final streamSession = Session(
          accessToken: 'mock-token',
          tokenType: 'bearer',
          user: streamUser,
        );

        fakeRepository.emitAuthState(
          AuthState(AuthChangeEvent.signedIn, streamSession),
        );

        // Beri waktu microtask/event queue untuk memproses stream
        await pumpEventQueue();

        expect(authProvider.status, AuthStatus.authenticated);
        expect(authProvider.user?.email, 'stream@example.com');
      });

      test('mengubah state menjadi unauthenticated saat menerima signedOut', () async {
        await authProvider.login(
          email: 'pemilik@example.com',
          password: 'password123',
        );
        expect(authProvider.isAuthenticated, isTrue);

        fakeRepository.emitAuthState(
          const AuthState(AuthChangeEvent.signedOut, null),
        );

        await pumpEventQueue();

        expect(authProvider.status, AuthStatus.unauthenticated);
        expect(authProvider.user, isNull);
      });
    });
  });
}
