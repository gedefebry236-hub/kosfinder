import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  User? mockUser;
  Session? mockSession;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  String? lastSignInEmail;
  String? lastSignInPassword;
  Object? signInError;
  AuthResponse? signInResult;

  @override
  User? get currentUser => mockUser;

  @override
  User? getCurrentUser() => mockUser;

  @override
  Session? get currentSession => mockSession;

  @override
  Stream<AuthState> get authStateChanges => _authStateController.stream;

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
      id: 'mock-user-123',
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
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    mockUser = null;
    mockSession = null;
  }
}

Widget _buildTestApp({
  required AuthProvider authProvider,
  VoidCallback? onLoginSuccess,
  VoidCallback? onRegisterTap,
  Map<String, WidgetBuilder>? routes,
}) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: authProvider,
    child: MaterialApp(
      home: LoginScreen(
        onLoginSuccess: onLoginSuccess,
        onRegisterTap: onRegisterTap,
      ),
      routes: routes ??
          {
            '/my-kos': (_) => const Scaffold(
                  body: Text('Halaman Kelola Kos'),
                ),
            '/register': (_) => const Scaffold(
                  body: Text('Halaman Register'),
                ),
          },
    ),
  );
}

void main() {
  group('LoginScreen (US06)', () {
    late _FakeAuthRepository fakeRepo;
    late AuthProvider authProvider;

    setUp(() {
      fakeRepo = _FakeAuthRepository();
      authProvider = AuthProvider(repository: fakeRepo);
    });

    tearDown(() {
      fakeRepo.dispose();
      authProvider.dispose();
    });

    testWidgets('menampilkan komponen login lengkap: form, tombol, dan link daftar',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      expect(find.text('Login Pemilik'), findsOneWidget);
      expect(find.text('Masuk ke Akun Pemilik'), findsOneWidget);
      expect(find.byKey(const Key('emailField')), findsOneWidget);
      expect(find.byKey(const Key('passwordField')), findsOneWidget);
      expect(find.byKey(const Key('loginButton')), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Belum punya akun?'), findsOneWidget);
      expect(find.byKey(const Key('registerButton')), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
    });

    testWidgets('validasi inline muncul saat submit dengan field kosong',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      // Tap tombol login tanpa mengisi field
      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();

      expect(find.text('Email tidak boleh kosong'), findsOneWidget);
      expect(find.text('Password tidak boleh kosong'), findsOneWidget);
      expect(fakeRepo.lastSignInEmail, isNull);
    });

    testWidgets('toggle visibilitas password mengubah obscureText',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      final passwordFieldFinder = find.byKey(const Key('passwordField'));
      final toggleFinder = find.byKey(const Key('togglePasswordVisibility'));

      // Kondisi awal: obscureText = true
      EditableText editable = tester.widget(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isTrue);

      // Ketuk toggle visibility
      await tester.tap(toggleFinder);
      await tester.pump();

      editable = tester.widget(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isFalse);

      // Ketuk kembali untuk sembunyikan password
      await tester.tap(toggleFinder);
      await tester.pump();

      editable = tester.widget(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isTrue);
    });

    testWidgets('US06-AC1: email dan password benar -> login berhasil, diarahkan ke kelola kos',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastSignInEmail, equals('pemilik@kos.com'));
      expect(fakeRepo.lastSignInPassword, equals('password123'));
      // Navigasi ke rute '/my-kos'
      expect(find.text('Halaman Kelola Kos'), findsOneWidget);
      expect(find.byKey(const Key('loginButton')), findsNothing);
    });

    testWidgets('US06-AC1: login berhasil memanggil callback onLoginSuccess jika disediakan',
        (tester) async {
      var successCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onLoginSuccess: () {
            successCalled = true;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pumpAndSettle();

      expect(successCalled, isTrue);
    });

    testWidgets('US06-AC2: password salah -> menampilkan pesan error "Email atau password salah"',
        (tester) async {
      fakeRepo.signInError = const AuthException('Invalid login credentials');

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'passwordsalah',
      );

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastSignInEmail, equals('pemilik@kos.com'));
      expect(fakeRepo.lastSignInPassword, equals('passwordsalah'));

      // Memastikan pesan error ditampilkan sesuai AC2
      expect(find.text('Email atau password salah'), findsOneWidget);
      expect(find.byKey(const Key('loginErrorBanner')), findsOneWidget);
      expect(find.byKey(const Key('loginErrorMessage')), findsOneWidget);

      // Tetap di halaman login
      expect(find.byKey(const Key('loginButton')), findsOneWidget);
    });

    testWidgets('menampilkan indikator loading saat proses login berjalan',
        (tester) async {
      final completer = Completer<AuthResponse>();
      fakeRepo.signInResult = null;

      // Mock delay
      fakeRepo = _DelayedAuthRepository(completer.future);
      authProvider = AuthProvider(repository: fakeRepo);

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();

      // State loading
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Selesaikan future
      final user = User(
        id: 'u-1',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: 'pemilik@kos.com',
      );
      completer.complete(AuthResponse(user: user));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Kelola Kos'), findsOneWidget);
    });

    testWidgets('mengetuk tombol Daftar menavigasi ke rute /register',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Register'), findsOneWidget);
    });

    testWidgets('mengetuk tombol Daftar memanggil onRegisterTap jika disediakan',
        (tester) async {
      var registerTapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onRegisterTap: () {
            registerTapped = true;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(registerTapped, isTrue);
    });

    testWidgets('dapat menggunakan LoginScreen dengan parameter authProvider langsung',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(authProvider: authProvider),
        ),
      );

      expect(find.byKey(const Key('loginButton')), findsOneWidget);
      expect(find.text('Login Pemilik'), findsOneWidget);
    });
  });
}

class _DelayedAuthRepository extends _FakeAuthRepository {
  _DelayedAuthRepository(this._future);

  final Future<AuthResponse> _future;

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) {
    lastSignInEmail = email;
    lastSignInPassword = password;
    return _future;
  }
}
