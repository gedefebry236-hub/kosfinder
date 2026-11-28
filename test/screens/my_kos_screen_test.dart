import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/screens/my_kos_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.currentUser,
  });

  @override
  User? currentUser;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  bool signOutCalled = false;
  Object? signOutError;
  Completer<void>? signOutCompleter;

  @override
  User? getCurrentUser() => currentUser;

  @override
  Session? get currentSession => null;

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
    throw UnimplementedError();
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
    signOutCalled = true;
    if (signOutCompleter != null) {
      await signOutCompleter!.future;
    }
    if (signOutError != null) {
      throw signOutError!;
    }
    currentUser = null;
  }
}

User _createTestUser({
  String id = 'user-owner-1',
  String email = 'pemilik@kosfinder.com',
}) {
  return User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: DateTime.utc(2026, 11, 28).toIso8601String(),
    email: email,
  );
}

Widget _buildTestApp({
  required AuthProvider authProvider,
  VoidCallback? onLogoutSuccess,
  VoidCallback? onAboutTap,
  Map<String, WidgetBuilder>? routes,
  bool useInjectedProvider = false,
}) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: authProvider,
    child: MaterialApp(
      initialRoute: '/my-kos',
      routes: routes ??
          {
            '/': (_) => const Scaffold(
                  body: Text('Halaman Utama Pencari (/)'),
                ),
            '/about': (_) => const Scaffold(
                  body: Text('Halaman About (/about)'),
                ),
            '/my-kos': (_) => MyKosScreen(
                  authProvider: useInjectedProvider ? authProvider : null,
                  onLogoutSuccess: onLogoutSuccess,
                  onAboutTap: onAboutTap,
                ),
          },
    ),
  );
}

void main() {
  group('MyKosScreen (US10-AC1, T19)', () {
    late _FakeAuthRepository fakeRepo;
    late AuthProvider authProvider;

    setUp(() {
      fakeRepo = _FakeAuthRepository(currentUser: _createTestUser());
      authProvider = AuthProvider(repository: fakeRepo);
    });

    tearDown(() {
      fakeRepo.dispose();
      authProvider.dispose();
    });

    testWidgets(
        'menampilkan komponen lengkap MyKosScreen: judul, placeholder, dan tombol logout',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(
        find.text(
            'Kelola kos Anda di sini. Fitur penambahan kos akan segera hadir.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('logoutButton')), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
      expect(find.byKey(const Key('aboutButton')), findsOneWidget);
      expect(find.text('pemilik@kosfinder.com'), findsOneWidget);
    });

    testWidgets('bekerja dengan injected authProvider pada parameter widget',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          useInjectedProvider: true,
        ),
      );

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(find.byKey(const Key('logoutButton')), findsOneWidget);
    });

    testWidgets(
        'tap logout memanggil signOut, mengubah state ke unauthenticated, dan kembali ke "/"',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.status, equals(AuthStatus.authenticated));

      // Tap tombol logout
      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pumpAndSettle();

      // Memverifikasi signOut terpanggil pada repository
      expect(fakeRepo.signOutCalled, isTrue);

      // State auth berubah menjadi unauthenticated
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.status, equals(AuthStatus.unauthenticated));
      expect(authProvider.currentUser, isNull);

      // Navigasi kembali ke halaman utama pencari ('/')
      expect(find.text('Halaman Utama Pencari (/)'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsNothing);
    });

    testWidgets('tap logout memanggil callback onLogoutSuccess jika disediakan',
        (tester) async {
      var logoutCallbackCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onLogoutSuccess: () {
            logoutCallbackCalled = true;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pumpAndSettle();

      expect(logoutCallbackCalled, isTrue);
      expect(fakeRepo.signOutCalled, isTrue);
      expect(authProvider.isAuthenticated, isFalse);
    });

    testWidgets('tap tombol about melakukan navigasi ke "/about"',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('aboutButton')));
      await tester.pumpAndSettle();

      expect(find.text('Halaman About (/about)'), findsOneWidget);
    });

    testWidgets('tap tombol about memanggil onAboutTap jika disediakan',
        (tester) async {
      var aboutCallbackCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          onAboutTap: () {
            aboutCallbackCalled = true;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('aboutButton')));
      await tester.pumpAndSettle();

      expect(aboutCallbackCalled, isTrue);
      expect(find.text('Halaman About (/about)'), findsNothing);
    });

    testWidgets('menampilkan SnackBar error dan tidak navigasi saat logout gagal',
        (tester) async {
      fakeRepo.signOutError = const AuthException('Gagal menghubungi server');

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.signOutCalled, isTrue);
      expect(find.text('Gagal menghubungi server'), findsOneWidget);
      // Tetap berada di halaman MyKosScreen
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(find.text('Halaman Utama Pencari (/)'), findsNothing);
    });

    testWidgets(
        'menonaktifkan tombol logout dan menampilkan progress indicator saat loading',
        (tester) async {
      final completer = Completer<void>();
      fakeRepo.signOutCompleter = completer;

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      // Tap tombol logout untuk memulai proses async
      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pump();

      // State sedang loading
      expect(authProvider.isLoading, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Tombol dinonaktifkan (onPressed bernilai null)
      final textButton = tester.widget<TextButton>(
        find.byKey(const Key('logoutButton')),
      );
      expect(textButton.onPressed, isNull);

      // Selesaikan proses logout
      completer.complete();
      await tester.pumpAndSettle();

      expect(authProvider.isLoading, isFalse);
      expect(find.text('Halaman Utama Pencari (/)'), findsOneWidget);
    });
  });
}