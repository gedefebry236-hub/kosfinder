import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';

import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/about_screen.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';
import 'package:kosfinder/screens/kos_form_screen.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:kosfinder/screens/login_screen.dart';
import 'package:kosfinder/screens/my_kos_screen.dart';
import 'package:kosfinder/screens/register_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> getAllKos() async => items;

  @override
  Future<List<Kos>> searchKos({
    String? area,
    int? maxPrice,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool? fasilitasWifi,
    bool? fasilitasAc,
    bool? fasilitasKmd,
    bool? fasilitasParkir,
    bool? fasilitasKasurLemari,
  }) =>
      getAllKos();

  @override
  Future<List<Kos>> getMyKos(String userId) async => items;

  @override
  Future<Kos> insertKos({
    required String userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Kos> updateKos({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteKos(String id) async {}

  @override
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) async {
    throw UnimplementedError();
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.currentUser});

  @override
  User? currentUser;

  final StreamController<AuthState> _controller =
      StreamController<AuthState>.broadcast();

  @override
  User? getCurrentUser() => currentUser;

  @override
  Session? get currentSession => null;

  @override
  Stream<AuthState> get authStateChanges => _controller.stream;

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final user = User(
      id: 'mock-user-1',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    currentUser = user;
    return AuthResponse(user: user);
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      signInWithPassword(email: email, password: password);

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final user = User(
      id: 'mock-user-1',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    currentUser = user;
    return AuthResponse(user: user);
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
    _controller.add(
      const AuthState(AuthChangeEvent.signedOut, null),
    );
  }

  void dispose() {
    _controller.close();
  }
}

User _sampleUser() {
  return User(
    id: 'user-owner-1',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: DateTime.utc(2026, 11, 28).toIso8601String(),
    email: 'owner@kos.com',
  );
}

Kos _sampleKos() {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: 'kos-1',
    userId: 'user-1',
    nama: 'Kos Mawar',
    alamat: 'Singaraja',
    harga: 750000,
    tipe: 'Putri',
    fasilitasWifi: true,
    jumlahKamar: 2,
    noHp: '081234567890',
    deskripsi: 'Dekat kampus',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('KosFinderApp routing', () {
    testWidgets(
        'rute awal "/" menampilkan KosListScreen dan tap item ke "/detail"',
        (tester) async {
      final kos = _sampleKos();
      final repository = _FakeKosRepository([kos]);

      await tester.pumpWidget(KosFinderApp(kosRepository: repository));
      await tester.pumpAndSettle();

      expect(find.byType(KosListScreen), findsOneWidget);
      expect(find.text('Kos Mawar'), findsOneWidget);

      await tester.tap(find.text('Kos Mawar'));
      await tester.pumpAndSettle();

      expect(find.byType(KosDetailScreen), findsOneWidget);
      expect(find.text('Detail Kos'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
    });

    testWidgets('rute "/about" menampilkan AboutScreen', (tester) async {
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          initialRoute: '/about',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('Gede Febri Andrian'), findsOneWidget);
      expect(find.text('2415051009'), findsOneWidget);
    });

    testWidgets('rute "/detail" tanpa argumen Kos menampilkan pesan fallback',
        (tester) async {
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          initialRoute: '/detail',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Data kos tidak ditemukan.'), findsOneWidget);
    });

    testWidgets('rute tidak dikenal menampilkan fallback screen',
        (tester) async {
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          initialRoute: '/unknown-route',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halaman Tidak Ditemukan'), findsOneWidget);
      expect(find.text('Halaman yang diminta tidak tersedia.'), findsOneWidget);
    });

    testWidgets('rute "/login" menampilkan LoginScreen', (tester) async {
      final authRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/login',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Login Pemilik'), findsOneWidget);
    });

    testWidgets('rute "/register" menampilkan RegisterScreen', (tester) async {
      final authRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/register',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Daftar Pemilik'), findsOneWidget);
    });

    testWidgets('rute "/my-kos" tanpa login diarahkan ke LoginScreen',
        (tester) async {
      final authRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsNothing);
    });

    testWidgets(
        'navigasi pushNamed ke "/my-kos" tanpa login diarahkan ke LoginScreen',
        (tester) async {
      final authRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(KosListScreen), findsOneWidget);

      final BuildContext navigatorContext =
          tester.element(find.byType(KosListScreen));
      Navigator.of(navigatorContext).pushNamed('/my-kos');
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsNothing);
    });

    testWidgets(
        'rute "/my-kos" dengan user terotentikasi menampilkan layar MyKos',
        (tester) async {
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets(
        'transisi logout saat di layar "/my-kos" mengarahkan kembali ke LoginScreen',
        (tester) async {
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());
      final authProvider = AuthProvider(repository: authRepo);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authProvider: authProvider,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);

      await authProvider.signOut();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('rute "/kos-form" tanpa login diarahkan ke LoginScreen',
        (tester) async {
      final authRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/kos-form',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(KosFormScreen), findsNothing);
    });

    testWidgets(
        'rute "/kos-form" dengan user terotentikasi menampilkan form tambah kos (mode add)',
        (tester) async {
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authRepository: authRepo,
          initialRoute: '/kos-form',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Tambah Kos'), findsOneWidget);
    });

    testWidgets(
        'transisi logout saat di layar "/kos-form" mengarahkan kembali ke LoginScreen',
        (tester) async {
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());
      final authProvider = AuthProvider(repository: authRepo);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: _FakeKosRepository(const []),
          authProvider: authProvider,
          initialRoute: '/kos-form',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Tambah Kos'), findsOneWidget);

      await authProvider.signOut();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(KosFormScreen), findsNothing);
    });

    testWidgets(
        'navigasi dari MyKosScreen: tap tombol "+" membuka KosFormScreen mode tambah',
        (tester) async {
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          authRepository: authRepo,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MyKosScreen), findsOneWidget);
      expect(find.byKey(const Key('addKosButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('addKosButton')));
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Tambah Kos'), findsOneWidget);
    });

    testWidgets(
        'navigasi dari MyKosScreen: tap item kos membuka KosFormScreen mode edit dengan data terisi',
        (tester) async {
      final kos = _sampleKos();
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());
      final repository = _FakeKosRepository([kos]);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          authRepository: authRepo,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MyKosScreen), findsOneWidget);
      expect(find.text('Kos Mawar'), findsOneWidget);

      // Tap item kos
      await tester.tap(find.text('Kos Mawar'));
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.text('Kos Mawar'), findsOneWidget);
      expect(find.text('Singaraja'), findsOneWidget);
      expect(find.text('750000'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
      expect(find.text('Dekat kampus'), findsOneWidget);
    });

    testWidgets(
        'navigasi dari MyKosScreen: tap tombol edit pada item membuka KosFormScreen mode edit',
        (tester) async {
      final kos = _sampleKos();
      final authRepo = _FakeAuthRepository(currentUser: _sampleUser());
      final repository = _FakeKosRepository([kos]);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          authRepository: authRepo,
          initialRoute: '/my-kos',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(Key('editKosButton_${kos.id}')), findsOneWidget);
      await tester.tap(find.byKey(Key('editKosButton_${kos.id}')));
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.text('Kos Mawar'), findsOneWidget);
    });
  });
}