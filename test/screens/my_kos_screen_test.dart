// ignore_for_file: unnecessary_cast
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/my_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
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

class _FakeKosRepository implements KosRepository {
  Future<List<Kos>> Function(String userId)? onGetMyKos;
  Future<void> Function(String id)? onDeleteKos;
  bool deleteKosCalled = false;
  String? lastDeletedId;
  int deleteCallCount = 0;

  @override
  Future<List<Kos>> getMyKos(String userId) {
    final handler = onGetMyKos;
    if (handler != null) return handler(userId);
    return Future.value(const []);
  }

  @override
  Future<void> deleteKos(String id) async {
    deleteKosCalled = true;
    lastDeletedId = id;
    deleteCallCount++;
    final handler = onDeleteKos;
    if (handler != null) {
      await handler(id);
    }
  }

  @override
  Future<List<Kos>> getAllKos() => throw UnimplementedError();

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
      throw UnimplementedError();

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
  }) =>
      throw UnimplementedError();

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
  }) =>
      throw UnimplementedError();

  Future<Kos> Function(String id, int jumlahKamar)? onUpdateJumlahKamar;
  bool updateJumlahKamarCalled = false;
  String? lastUpdatedKamarId;
  int? lastUpdatedJumlahKamar;

  @override
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) {
    updateJumlahKamarCalled = true;
    lastUpdatedKamarId = id;
    lastUpdatedJumlahKamar = jumlahKamar;
    final handler = onUpdateJumlahKamar;
    if (handler != null) return handler(id, jumlahKamar);
    throw UnimplementedError();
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

Kos _createTestKos({
  String id = 'kos-1',
  String userId = 'user-owner-1',
  String nama = 'Kos Melati Singaraja',
  String alamat = 'Jl. Udayana No. 11, Singaraja',
  int harga = 800000,
  String tipe = 'Putri',
  int jumlahKamar = 3,
  String noHp = '081234567890',
  String? deskripsi = 'Kos nyaman dekat kampus Undiksha.',
}) {
  final now = DateTime.utc(2026, 11, 28);
  return Kos(
    id: id,
    userId: userId,
    nama: nama,
    alamat: alamat,
    harga: harga,
    tipe: tipe,
    jumlahKamar: jumlahKamar,
    noHp: noHp,
    deskripsi: deskripsi,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _buildTestApp({
  required AuthProvider authProvider,
  MyKosProvider? myKosProvider,
  VoidCallback? onLogoutSuccess,
  VoidCallback? onAboutTap,
  VoidCallback? onAddTap,
  ValueChanged<Kos>? onEditTap,
  Map<String, WidgetBuilder>? routes,
  bool useInjectedProvider = false,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      if (myKosProvider != null)
        ChangeNotifierProvider<MyKosProvider>.value(value: myKosProvider),
    ],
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
            '/kos-form': (ctx) {
              final args = ModalRoute.of(ctx)?.settings.arguments;
              final isEdit = args is Kos;
              return Scaffold(
                body: Text(
                  isEdit
                      ? 'Halaman Form Edit (${(args as Kos).nama})'
                      : 'Halaman Form Tambah Kos',
                ),
              );
            },
            '/my-kos': (_) => MyKosScreen(
                  authProvider: useInjectedProvider ? authProvider : null,
                  myKosProvider: useInjectedProvider ? myKosProvider : null,
                  onLogoutSuccess: onLogoutSuccess,
                  onAboutTap: onAboutTap,
                  onAddTap: onAddTap,
                  onEditTap: onEditTap,
                ),
          },
    ),
  );
}

void main() {
  group('MyKosScreen - Auth & Navigasi (US10-AC1, T19)', () {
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
        'menampilkan komponen dasar MyKosScreen: judul, placeholder/empty state, dan tombol logout',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(find.byKey(const Key('logoutButton')), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
      expect(find.byKey(const Key('aboutButton')), findsOneWidget);
      expect(find.byKey(const Key('addKosButton')), findsOneWidget);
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

    testWidgets(
        'menampilkan SnackBar error dan tidak navigasi saat logout gagal',
        (tester) async {
      fakeRepo.signOutError = const AuthException('Gagal menghubungi server');

      await tester.pumpWidget(_buildTestApp(authProvider: authProvider));

      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pumpAndSettle();

      expect(fakeRepo.signOutCalled, isTrue);
      expect(find.text('Gagal menghubungi server'), findsOneWidget);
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

  group('MyKosScreen - Tampilkan, Tambah & Hapus Kos (US09-AC1, T22)', () {
    late _FakeAuthRepository fakeAuthRepo;
    late AuthProvider authProvider;
    late _FakeKosRepository fakeKosRepo;
    late MyKosProvider myKosProvider;

    setUp(() {
      fakeAuthRepo = _FakeAuthRepository(currentUser: _createTestUser());
      authProvider = AuthProvider(repository: fakeAuthRepo);
      fakeKosRepo = _FakeKosRepository();
      myKosProvider = MyKosProvider(
        repository: fakeKosRepo,
        userId: 'user-owner-1',
      );
    });

    tearDown(() {
      fakeAuthRepo.dispose();
      authProvider.dispose();
      myKosProvider.dispose();
    });

    testWidgets(
        'menampilkan daftar kos milik pemilik saat ada data (nama, alamat, harga, tipe, kamar)',
        (tester) async {
      final kos1 = _createTestKos(
        id: 'kos-1',
        nama: 'Kos Melati Singaraja',
        alamat: 'Jl. Udayana No. 11',
        harga: 850000,
        tipe: 'Putri',
        jumlahKamar: 4,
      );
      final kos2 = _createTestKos(
        id: 'kos-2',
        nama: 'Kos Bintang Timur',
        alamat: 'Jl. Sudirman No. 5',
        harga: 1200000,
        tipe: 'Campur',
        jumlahKamar: 0,
      );
      myKosProvider.setItems([kos1, kos2]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Memverifikasi kos 1 tampil dengan detailnya
      expect(find.text('Kos Melati Singaraja'), findsOneWidget);
      expect(find.text('Jl. Udayana No. 11'), findsOneWidget);
      expect(find.text('Rp 850.000 / bulan'), findsOneWidget);
      expect(find.text('Putri'), findsOneWidget);
      expect(find.text('4 kamar'), findsOneWidget);
      expect(find.byKey(const Key('deleteKosButton_kos-1')), findsOneWidget);

      // Memverifikasi kos 2 tampil dengan badge Penuh
      expect(find.text('Kos Bintang Timur'), findsOneWidget);
      expect(find.text('Jl. Sudirman No. 5'), findsOneWidget);
      expect(find.text('Rp 1.200.000 / bulan'), findsOneWidget);
      expect(find.text('Campur'), findsOneWidget);
      expect(find.text('0 kamar'), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
      expect(find.byKey(const Key('deleteKosButton_kos-2')), findsOneWidget);

      // Memverifikasi tombol tambah kos (+) tampil
      expect(find.byKey(const Key('addKosButton')), findsOneWidget);
    });

    testWidgets('tap tombol tambah (+) navigasi ke "/kos-form"', (tester) async {
      myKosProvider.setItems([_createTestKos()]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('addKosButton')));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Form Tambah Kos'), findsOneWidget);
    });

    testWidgets('tap tombol tambah (+) memanggil callback onAddTap jika disediakan',
        (tester) async {
      var addCalled = false;
      myKosProvider.setItems([_createTestKos()]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
          onAddTap: () {
            addCalled = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('addKosButton')));
      await tester.pumpAndSettle();

      expect(addCalled, isTrue);
      expect(find.text('Halaman Form Tambah Kos'), findsNothing);
    });

    testWidgets(
        'tap item kos navigasi ke "/kos-form" dengan argumen data kos (mode edit)',
        (tester) async {
      final testKos = _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      myKosProvider.setItems([testKos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap kartu kos
      await tester.tap(find.byKey(const Key('kosCard_kos-1')));
      await tester.pumpAndSettle();

      expect(
        find.text('Halaman Form Edit (Kos Melati Singaraja)'),
        findsOneWidget,
      );
    });

    testWidgets('tap item kos memanggil callback onEditTap jika disediakan',
        (tester) async {
      Kos? editedKos;
      final testKos = _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      myKosProvider.setItems([testKos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
          onEditTap: (kos) {
            editedKos = kos;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('kosCard_kos-1')));
      await tester.pumpAndSettle();

      expect(editedKos, isNotNull);
      expect(editedKos?.id, equals('kos-1'));
      expect(editedKos?.nama, equals('Kos Melati Singaraja'));
    });

    testWidgets(
        'tap tombol hapus memunculkan dialog konfirmasi (judul, pesan, tombol Batal dan Hapus)',
        (tester) async {
      final testKos = _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      myKosProvider.setItems([testKos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap tombol hapus
      await tester.tap(find.byKey(const Key('deleteKosButton_kos-1')));
      await tester.pumpAndSettle();

      // Memverifikasi dialog konfirmasi muncul
      expect(find.text('Hapus Kos'), findsOneWidget);
      expect(
        find.text('Apakah Anda yakin ingin menghapus "Kos Melati Singaraja"?'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('cancelDeleteButton')), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.byKey(const Key('confirmDeleteButton')), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
    });

    testWidgets(
        'tap Batal pada dialog konfirmasi menutup dialog dan tidak menghapus kos',
        (tester) async {
      final testKos = _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      myKosProvider.setItems([testKos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap tombol hapus untuk memunculkan dialog
      await tester.tap(find.byKey(const Key('deleteKosButton_kos-1')));
      await tester.pumpAndSettle();

      // Tap tombol Batal
      await tester.tap(find.byKey(const Key('cancelDeleteButton')));
      await tester.pumpAndSettle();

      // Dialog tertutup, repository tidak dipanggil, item tetap tampil
      expect(find.text('Hapus Kos'), findsNothing);
      expect(fakeKosRepo.deleteKosCalled, isFalse);
      expect(find.text('Kos Melati Singaraja'), findsOneWidget);
    });

    testWidgets(
        'tap Hapus pada dialog konfirmasi menghapus kos: repository dipanggil, item hilang dari list, dan SnackBar sukses tampil',
        (tester) async {
      final testKos1 =
          _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      final testKos2 =
          _createTestKos(id: 'kos-2', nama: 'Kos Mawar Singaraja');
      myKosProvider.setItems([testKos1, testKos2]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kos Melati Singaraja'), findsOneWidget);
      expect(find.text('Kos Mawar Singaraja'), findsOneWidget);

      // Tap tombol hapus pada Kos Melati
      await tester.tap(find.byKey(const Key('deleteKosButton_kos-1')));
      await tester.pumpAndSettle();

      // Tap tombol konfirmasi Hapus
      await tester.tap(find.byKey(const Key('confirmDeleteButton')));
      await tester.pumpAndSettle();

      // Memverifikasi repository deleteKos dipanggil dengan ID yang sesuai
      expect(fakeKosRepo.deleteKosCalled, isTrue);
      expect(fakeKosRepo.lastDeletedId, equals('kos-1'));

      // Memverifikasi Kos Melati sudah hilang dari tampilan
      expect(find.text('Kos Melati Singaraja'), findsNothing);
      // Kos Mawar masih tetap ada
      expect(find.text('Kos Mawar Singaraja'), findsOneWidget);

      // Memverifikasi SnackBar sukses tampil
      expect(
        find.text('Kos "Kos Melati Singaraja" berhasil dihapus'),
        findsOneWidget,
      );
    });

    testWidgets(
        'menampilkan SnackBar error dan kos tidak terhapus jika deleteKos pada repository gagal',
        (tester) async {
      final testKos = _createTestKos(id: 'kos-1', nama: 'Kos Melati Singaraja');
      myKosProvider.setItems([testKos]);

      fakeKosRepo.onDeleteKos = (id) async {
        throw const PostgrestException(message: 'Akses ditolak atau koneksi gagal');
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap tombol hapus
      await tester.tap(find.byKey(const Key('deleteKosButton_kos-1')));
      await tester.pumpAndSettle();

      // Konfirmasi hapus
      await tester.tap(find.byKey(const Key('confirmDeleteButton')));
      await tester.pumpAndSettle();

      // Memverifikasi pesan error dari SnackBar muncul
      expect(
        find.text('Akses ditolak atau koneksi gagal'),
        findsOneWidget,
      );
      // Item tetap ada di layar
      expect(find.text('Kos Melati Singaraja'), findsOneWidget);
    });

    testWidgets(
        'menampilkan pesan kosong dan petunjuk tambah kos saat daftar kos kosong',
        (tester) async {
      myKosProvider.setItems([]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daftar Kos Pemilik'), findsOneWidget);
      expect(
        find.text(
            'Belum ada kos yang terdaftar. Tekan tombol + di bawah untuk menambahkan kos baru.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('addKosButton')), findsOneWidget);
    });

    testWidgets(
        'menampilkan pesan error dan tombol Coba Lagi saat fetch kos gagal, dan Coba Lagi memicu fetch ulang',
        (tester) async {
      var fetchAttempt = 0;
      fakeKosRepo.onGetMyKos = (userId) async {
        fetchAttempt++;
        if (fetchAttempt == 1) {
          throw const PostgrestException(message: 'Gagal memuat daftar kos dari server');
        }
        return [
          _createTestKos(id: 'kos-success', nama: 'Kos Berhasil Dimuat'),
        ];
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      // Biarkan initial fetch berjalan
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat daftar kos dari server'), findsOneWidget);
      expect(find.byKey(const Key('retryButton')), findsOneWidget);

      // Tap tombol Coba Lagi
      await tester.tap(find.byKey(const Key('retryButton')));
      await tester.pumpAndSettle();

      expect(fetchAttempt, equals(2));
      expect(find.text('Kos Berhasil Dimuat'), findsOneWidget);
    });
  });

  group('MyKosScreen - Update Cepat Ketersediaan Kamar [T27, PRD §3 bonus]', () {
    late _FakeAuthRepository fakeAuthRepo;
    late AuthProvider authProvider;
    late _FakeKosRepository fakeKosRepo;
    late MyKosProvider myKosProvider;

    setUp(() {
      fakeAuthRepo = _FakeAuthRepository(currentUser: _createTestUser());
      authProvider = AuthProvider(repository: fakeAuthRepo);
      fakeKosRepo = _FakeKosRepository();
      myKosProvider = MyKosProvider(
        repository: fakeKosRepo,
        userId: 'user-owner-1',
      );
    });

    tearDown(() {
      fakeAuthRepo.dispose();
      authProvider.dispose();
      myKosProvider.dispose();
    });

    testWidgets(
        'menampilkan kontrol update cepat jumlah kamar (tombol +, -, dan angka)',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 3);
      myKosProvider.setItems([kos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('decrementKamarButton_kos-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('incrementKamarButton_kos-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('kamarCountText_kos-1')),
        findsOneWidget,
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('3 kamar'), findsOneWidget);
    });

    testWidgets(
        'tap tombol + menambah jumlah kamar dan memperbarui state serta tampilan',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 3);
      myKosProvider.setItems([kos]);

      fakeKosRepo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createTestKos(
          id: id,
          nama: kos.nama,
          alamat: kos.alamat,
          harga: kos.harga,
          tipe: kos.tipe,
          jumlahKamar: jumlahKamar,
          noHp: kos.noHp,
        );
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('incrementKamarButton_kos-1')));
      await tester.pumpAndSettle();

      expect(fakeKosRepo.updateJumlahKamarCalled, isTrue);
      expect(fakeKosRepo.lastUpdatedKamarId, 'kos-1');
      expect(fakeKosRepo.lastUpdatedJumlahKamar, 4);

      expect(find.text('4'), findsOneWidget);
      expect(find.text('4 kamar'), findsOneWidget);
    });

    testWidgets(
        'tap tombol - mengurangi jumlah kamar dan jika 0 memunculkan label Penuh',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 1);
      myKosProvider.setItems([kos]);

      fakeKosRepo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createTestKos(
          id: id,
          nama: kos.nama,
          alamat: kos.alamat,
          harga: kos.harga,
          tipe: kos.tipe,
          jumlahKamar: jumlahKamar,
          noHp: kos.noHp,
        );
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Penuh'), findsNothing);

      await tester.tap(find.byKey(const Key('decrementKamarButton_kos-1')));
      await tester.pumpAndSettle();

      expect(fakeKosRepo.updateJumlahKamarCalled, isTrue);
      expect(fakeKosRepo.lastUpdatedJumlahKamar, 0);

      expect(find.text('0'), findsOneWidget);
      expect(find.text('0 kamar'), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
    });

    testWidgets('tombol - nonaktif saat jumlah kamar bernilai 0',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 0);
      myKosProvider.setItems([kos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      final decButton = tester.widget<IconButton>(
        find.byKey(const Key('decrementKamarButton_kos-1')),
      );
      expect(decButton.onPressed, isNull);
    });

    testWidgets(
        'buka dialog ubah kamar, masukkan angka valid, dan simpan berhasil',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 2);
      myKosProvider.setItems([kos]);

      fakeKosRepo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createTestKos(
          id: id,
          nama: kos.nama,
          alamat: kos.alamat,
          harga: kos.harga,
          tipe: kos.tipe,
          jumlahKamar: jumlahKamar,
          noHp: kos.noHp,
        );
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('kamarCountButton_kos-1')));
      await tester.pumpAndSettle();

      expect(find.text('Ubah Jumlah Kamar'), findsOneWidget);
      expect(find.byKey(const Key('kamarCountField')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('kamarCountField')), '7');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('saveKamarDialogButton')));
      await tester.pumpAndSettle();

      expect(fakeKosRepo.updateJumlahKamarCalled, isTrue);
      expect(fakeKosRepo.lastUpdatedJumlahKamar, 7);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('7 kamar'), findsOneWidget);
    });

    testWidgets(
        'buka dialog ubah kamar lalu tekan batal tidak memanggil update',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 2);
      myKosProvider.setItems([kos]);

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('kamarCountButton_kos-1')));
      await tester.pumpAndSettle();

      expect(find.text('Ubah Jumlah Kamar'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cancelKamarDialogButton')));
      await tester.pumpAndSettle();

      expect(fakeKosRepo.updateJumlahKamarCalled, isFalse);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets(
        'menampilkan SnackBar error jika update jumlah kamar gagal',
        (tester) async {
      final kos = _createTestKos(id: 'kos-1', jumlahKamar: 2);
      myKosProvider.setItems([kos]);

      fakeKosRepo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        throw const PostgrestException(message: 'Akses ditolak ke server');
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('incrementKamarButton_kos-1')));
      await tester.pumpAndSettle();

      expect(find.text('Akses ditolak ke server'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });
}