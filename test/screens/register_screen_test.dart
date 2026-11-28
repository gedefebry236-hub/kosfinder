import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/screens/register_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  User? mockUser;
  Session? mockSession;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  String? lastSignUpEmail;
  String? lastSignUpPassword;
  Object? signUpError;
  AuthResponse? signUpResult;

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
      id: 'mock-user-123',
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
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    mockUser = null;
    mockSession = null;
  }
}

class _DelayedAuthRepository extends _FakeAuthRepository {
  _DelayedAuthRepository(this._future);

  final Future<AuthResponse> _future;

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    return _future;
  }
}

Widget _buildTestApp({
  required AuthProvider authProvider,
  VoidCallback? onRegisterSuccess,
  VoidCallback? onLoginTap,
  Map<String, WidgetBuilder>? routes,
}) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: authProvider,
    child: MaterialApp(
      home: RegisterScreen(
        onRegisterSuccess: onRegisterSuccess,
        onLoginTap: onLoginTap,
      ),
      routes: routes ??
          {
            '/my-kos': (_) => const Scaffold(
                  body: Text('Halaman Kelola Kos'),
                ),
            '/login': (_) => const Scaffold(
                  body: Text('Halaman Login'),
                ),
          },
    ),
  );
}

void main() {
  group('RegisterScreen (US05)', () {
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

    testWidgets(
        'menampilkan komponen registrasi lengkap: form, tombol daftar, dan link login',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      expect(find.text('Daftar Pemilik'), findsOneWidget);
      expect(find.text('Buat Akun Pemilik'), findsOneWidget);
      expect(find.byKey(const Key('emailField')), findsOneWidget);
      expect(find.byKey(const Key('passwordField')), findsOneWidget);
      expect(find.byKey(const Key('registerButton')), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Sudah punya akun?'), findsOneWidget);
      expect(find.byKey(const Key('loginButton')), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('validasi inline muncul saat submit dengan field kosong',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump();

      expect(find.text('Email tidak boleh kosong'), findsOneWidget);
      expect(find.text('Password tidak boleh kosong'), findsOneWidget);
      expect(fakeRepo.lastSignUpEmail, isNull);
    });

    testWidgets('validasi inline: format email tidak valid ditolak',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'email-tidak-valid',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump();

      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(fakeRepo.lastSignUpEmail, isNull);
    });

    testWidgets(
        'validasi inline: password kurang dari 6 karakter ditolak dengan pesan error',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        '12345',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump();

      expect(find.text('Password minimal 6 karakter'), findsOneWidget);
      expect(fakeRepo.lastSignUpEmail, isNull);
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

    testWidgets(
        'US05-AC1: email valid dan password >= 6 karakter -> akun dibuat, diarahkan ke kelola kos',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'secret123',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastSignUpEmail, equals('pemilik@kos.com'));
      expect(fakeRepo.lastSignUpPassword, equals('secret123'));
      // Navigasi ke rute '/my-kos'
      expect(find.text('Halaman Kelola Kos'), findsOneWidget);
      expect(find.byKey(const Key('registerButton')), findsNothing);
    });

    testWidgets(
        'US05-AC1: registrasi berhasil memanggil callback onRegisterSuccess jika disediakan',
        (tester) async {
      var successCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onRegisterSuccess: () {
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
        'secret123',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(successCalled, isTrue);
    });

    testWidgets(
        'US05-AC2: email sudah terdaftar -> menampilkan pesan error "Email sudah terdaftar"',
        (tester) async {
      fakeRepo.signUpError =
          const AuthException('User already registered');

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'duplikat@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'secret123',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastSignUpEmail, equals('duplikat@kos.com'));
      expect(fakeRepo.lastSignUpPassword, equals('secret123'));

      // Memastikan pesan error ditampilkan sesuai US05-AC2
      expect(find.text('Email sudah terdaftar'), findsOneWidget);
      expect(find.byKey(const Key('registerErrorBanner')), findsOneWidget);
      expect(find.byKey(const Key('registerErrorMessage')), findsOneWidget);

      // Tetap di halaman register
      expect(find.byKey(const Key('registerButton')), findsOneWidget);
    });

    testWidgets('menampilkan indikator loading saat proses pendaftaran berjalan',
        (tester) async {
      final completer = Completer<AuthResponse>();

      fakeRepo = _DelayedAuthRepository(completer.future);
      authProvider = AuthProvider(repository: fakeRepo);

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.enterText(
        find.byKey(const Key('emailField')),
        'pemilik@kos.com',
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'secret123',
      );

      await tester.tap(find.byKey(const Key('registerButton')));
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

    testWidgets('mengetuk tombol Login menavigasi ke rute /login',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Login'), findsOneWidget);
    });

    testWidgets('mengetuk tombol Login memanggil onLoginTap jika disediakan',
        (tester) async {
      var loginTapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onLoginTap: () {
            loginTapped = true;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pumpAndSettle();

      expect(loginTapped, isTrue);
    });

    testWidgets(
        'dapat menggunakan RegisterScreen dengan parameter authProvider langsung',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RegisterScreen(authProvider: authProvider),
        ),
      );

      expect(find.byKey(const Key('registerButton')), findsOneWidget);
      expect(find.text('Daftar Pemilik'), findsOneWidget);
    });
  });
}
