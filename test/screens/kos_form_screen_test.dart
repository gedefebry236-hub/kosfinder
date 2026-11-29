import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/my_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_form_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.currentUser});

  @override
  User? currentUser;

  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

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
    currentUser = null;
  }
}

class _FakeKosRepository implements KosRepository {
  Future<Kos> Function({
    required String userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi,
    bool fasilitasAc,
    bool fasilitasKmd,
    bool fasilitasParkir,
    bool fasilitasKasurLemari,
  })? onInsertKos;

  Future<Kos> Function({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi,
    bool fasilitasAc,
    bool fasilitasKmd,
    bool fasilitasParkir,
    bool fasilitasKasurLemari,
  })? onUpdateKos;

  bool insertKosCalled = false;
  bool updateKosCalled = false;

  Map<String, dynamic>? lastInsertParams;
  Map<String, dynamic>? lastUpdateParams;

  @override
  Future<List<Kos>> getAllKos() => throw UnimplementedError();

  @override
  Future<List<Kos>> getMyKos(String userId) => Future.value(const []);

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
  }) async {
    insertKosCalled = true;
    lastInsertParams = {
      'userId': userId,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'tipe': tipe,
      'jumlahKamar': jumlahKamar,
      'noHp': noHp,
      'deskripsi': deskripsi,
      'fasilitasWifi': fasilitasWifi,
      'fasilitasAc': fasilitasAc,
      'fasilitasKmd': fasilitasKmd,
      'fasilitasParkir': fasilitasParkir,
      'fasilitasKasurLemari': fasilitasKasurLemari,
    };
    final handler = onInsertKos;
    if (handler != null) {
      return handler(
        userId: userId,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
        fasilitasWifi: fasilitasWifi,
        fasilitasAc: fasilitasAc,
        fasilitasKmd: fasilitasKmd,
        fasilitasParkir: fasilitasParkir,
        fasilitasKasurLemari: fasilitasKasurLemari,
      );
    }
    final now = DateTime.utc(2026, 11, 28);
    return Kos(
      id: 'kos-new',
      userId: userId,
      nama: nama,
      alamat: alamat,
      harga: harga,
      tipe: tipe,
      jumlahKamar: jumlahKamar,
      noHp: noHp,
      deskripsi: deskripsi,
      fasilitasWifi: fasilitasWifi,
      fasilitasAc: fasilitasAc,
      fasilitasKmd: fasilitasKmd,
      fasilitasParkir: fasilitasParkir,
      fasilitasKasurLemari: fasilitasKasurLemari,
      createdAt: now,
      updatedAt: now,
    );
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
    updateKosCalled = true;
    lastUpdateParams = {
      'id': id,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'tipe': tipe,
      'jumlahKamar': jumlahKamar,
      'noHp': noHp,
      'deskripsi': deskripsi,
      'fasilitasWifi': fasilitasWifi,
      'fasilitasAc': fasilitasAc,
      'fasilitasKmd': fasilitasKmd,
      'fasilitasParkir': fasilitasParkir,
      'fasilitasKasurLemari': fasilitasKasurLemari,
    };
    final handler = onUpdateKos;
    if (handler != null) {
      return handler(
        id: id,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
        fasilitasWifi: fasilitasWifi,
        fasilitasAc: fasilitasAc,
        fasilitasKmd: fasilitasKmd,
        fasilitasParkir: fasilitasParkir,
        fasilitasKasurLemari: fasilitasKasurLemari,
      );
    }
    final now = DateTime.utc(2026, 11, 28);
    return Kos(
      id: id,
      userId: 'user-owner-1',
      nama: nama,
      alamat: alamat,
      harga: harga,
      tipe: tipe,
      jumlahKamar: jumlahKamar,
      noHp: noHp,
      deskripsi: deskripsi,
      fasilitasWifi: fasilitasWifi,
      fasilitasAc: fasilitasAc,
      fasilitasKmd: fasilitasKmd,
      fasilitasParkir: fasilitasParkir,
      fasilitasKasurLemari: fasilitasKasurLemari,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<void> deleteKos(String id) => throw UnimplementedError();

  @override
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) =>
      throw UnimplementedError();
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
  bool fasilitasWifi = true,
  bool fasilitasAc = false,
  bool fasilitasKmd = true,
  bool fasilitasParkir = true,
  bool fasilitasKasurLemari = false,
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
    fasilitasWifi: fasilitasWifi,
    fasilitasAc: fasilitasAc,
    fasilitasKmd: fasilitasKmd,
    fasilitasParkir: fasilitasParkir,
    fasilitasKasurLemari: fasilitasKasurLemari,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _buildTestApp({
  required AuthProvider authProvider,
  required MyKosProvider myKosProvider,
  Kos? kos,
  String? userId,
  ValueChanged<Kos>? onSuccess,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<MyKosProvider>.value(value: myKosProvider),
    ],
    child: MaterialApp(
      home: KosFormScreen(
        kos: kos,
        userId: userId,
        onSuccess: onSuccess,
      ),
    ),
  );
}

void main() {
  group('KosFormScreen Widget Tests (T23 / US07 & US08)', () {
    late _FakeAuthRepository fakeAuthRepository;
    late _FakeKosRepository fakeKosRepository;
    late AuthProvider authProvider;
    late MyKosProvider myKosProvider;

    setUp(() {
      fakeAuthRepository = _FakeAuthRepository(currentUser: _createTestUser());
      fakeKosRepository = _FakeKosRepository();
      authProvider = AuthProvider(repository: fakeAuthRepository);
      myKosProvider = MyKosProvider(
        repository: fakeKosRepository,
        userId: 'user-owner-1',
      );
    });

    tearDown(() {
      fakeAuthRepository.dispose();
      authProvider.dispose();
      myKosProvider.dispose();
    });

    testWidgets('menampilkan semua field form dan tombol simpan dalam mode tambah',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tambah Kos'), findsOneWidget);
      expect(find.byKey(const Key('namaField')), findsOneWidget);
      expect(find.byKey(const Key('alamatField')), findsOneWidget);
      expect(find.byKey(const Key('hargaField')), findsOneWidget);
      expect(find.byKey(const Key('tipeField')), findsOneWidget);
      expect(find.byKey(const Key('jumlahKamarField')), findsOneWidget);
      expect(find.byKey(const Key('noHpField')), findsOneWidget);
      expect(find.byKey(const Key('deskripsiField')), findsOneWidget);
      expect(find.byKey(const Key('wifiCheckbox')), findsOneWidget);
      expect(find.byKey(const Key('acCheckbox')), findsOneWidget);
      expect(find.byKey(const Key('kmdCheckbox')), findsOneWidget);
      expect(find.byKey(const Key('parkirCheckbox')), findsOneWidget);
      expect(find.byKey(const Key('kasurLemariCheckbox')), findsOneWidget);
      expect(find.byKey(const Key('saveKosButton')), findsOneWidget);
      expect(find.text('Simpan Kos'), findsOneWidget);
    });

    testWidgets(
        'US07-AC2: submit form kosong menampilkan validasi inline di semua field wajib',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      final saveButton = find.byKey(const Key('saveKosButton'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Nama kos wajib diisi'), findsOneWidget);
      expect(find.text('Alamat wajib diisi'), findsOneWidget);
      expect(find.text('Harga wajib diisi'), findsOneWidget);
      expect(find.text('Tipe penghuni wajib dipilih'), findsOneWidget);
      expect(find.text('Jumlah kamar wajib diisi'), findsOneWidget);
      expect(find.text('Nomor HP wajib diisi'), findsOneWidget);

      expect(fakeKosRepository.insertKosCalled, isFalse);
    });

    testWidgets(
        'US07-AC3: deskripsi > 300 karakter menampilkan error batas 300 karakter dan mencegah submit',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Isi semua field wajib dengan data valid
      await tester.enterText(
          find.byKey(const Key('namaField')), 'Kos Krisna Singaraja');
      await tester.enterText(
          find.byKey(const Key('alamatField')), 'Jl. Ahmad Yani Singaraja');
      await tester.enterText(find.byKey(const Key('hargaField')), '850000');

      // Pilih tipe
      await tester.tap(find.byKey(const Key('tipeField')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Putra').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('jumlahKamarField')), '4');
      await tester.enterText(find.byKey(const Key('noHpField')), '081234567890');

      // Isi deskripsi dengan 301 karakter (> 300)
      final longDescription = 'A' * 301;
      await tester.enterText(
          find.byKey(const Key('deskripsiField')), longDescription);

      final saveButton = find.byKey(const Key('saveKosButton'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Deskripsi maksimal 300 karakter'), findsOneWidget);
      expect(fakeKosRepository.insertKosCalled, isFalse);
    });

    testWidgets(
        'US07-AC1: submit valid menambah kos baru dan memanggil insertKos',
        (tester) async {
      Kos? savedResult;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
          onSuccess: (kos) => savedResult = kos,
        ),
      );
      await tester.pumpAndSettle();

      // Isi field
      await tester.enterText(
          find.byKey(const Key('namaField')), 'Kos Mahadewa Indah');
      await tester.enterText(
          find.byKey(const Key('alamatField')), 'Jl. Sahadewa No. 5, Singaraja');
      await tester.enterText(find.byKey(const Key('hargaField')), '750000');

      // Pilih tipe
      await tester.tap(find.byKey(const Key('tipeField')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Campur').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('jumlahKamarField')), '6');
      await tester.enterText(
          find.byKey(const Key('noHpField')), '085792000111');
      await tester.enterText(find.byKey(const Key('deskripsiField')),
          'Dekat dengan kampus bawah Undiksha.');

      // Toggle fasilitas wifi dan ac
      final wifiCheckbox = find.byKey(const Key('wifiCheckbox'));
      await tester.ensureVisible(wifiCheckbox);
      await tester.tap(wifiCheckbox);
      await tester.pumpAndSettle();

      final acCheckbox = find.byKey(const Key('acCheckbox'));
      await tester.ensureVisible(acCheckbox);
      await tester.tap(acCheckbox);
      await tester.pumpAndSettle();

      final saveButton = find.byKey(const Key('saveKosButton'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(fakeKosRepository.insertKosCalled, isTrue);
      expect(fakeKosRepository.lastInsertParams?['nama'], 'Kos Mahadewa Indah');
      expect(fakeKosRepository.lastInsertParams?['alamat'],
          'Jl. Sahadewa No. 5, Singaraja');
      expect(fakeKosRepository.lastInsertParams?['harga'], 750000);
      expect(fakeKosRepository.lastInsertParams?['tipe'], 'Campur');
      expect(fakeKosRepository.lastInsertParams?['jumlahKamar'], 6);
      expect(fakeKosRepository.lastInsertParams?['noHp'], '085792000111');
      expect(fakeKosRepository.lastInsertParams?['deskripsi'],
          'Dekat dengan kampus bawah Undiksha.');
      expect(fakeKosRepository.lastInsertParams?['fasilitasWifi'], isTrue);
      expect(fakeKosRepository.lastInsertParams?['fasilitasAc'], isTrue);
      expect(fakeKosRepository.lastInsertParams?['fasilitasKmd'], isFalse);

      expect(savedResult, isNotNull);
      expect(find.text('Kos baru berhasil disimpan'), findsOneWidget);
    });

    testWidgets(
        'US08-AC1: mode ubah (edit) mengisi field dengan data awal dan memanggil updateKos saat submit',
        (tester) async {
      final existingKos = _createTestKos(
        id: 'kos-edit-1',
        nama: 'Kos Anggrek Putri',
        alamat: 'Jl. Ahmad Yani No. 2, Singaraja',
        harga: 600000,
        tipe: 'Putri',
        jumlahKamar: 2,
        noHp: '081999888777',
        deskripsi: 'Khusus mahasiswi.',
        fasilitasWifi: true,
        fasilitasAc: false,
        fasilitasKmd: true,
        fasilitasParkir: true,
        fasilitasKasurLemari: false,
      );

      Kos? updatedResult;

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
          kos: existingKos,
          onSuccess: (kos) => updatedResult = kos,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsOneWidget);
      expect(find.text('Kos Anggrek Putri'), findsOneWidget);
      expect(find.text('Jl. Ahmad Yani No. 2, Singaraja'), findsOneWidget);
      expect(find.text('600000'), findsOneWidget);
      expect(find.text('Putri'), findsWidgets);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('081999888777'), findsOneWidget);
      expect(find.text('Khusus mahasiswi.'), findsOneWidget);

      // Ubah harga menjadi 700000
      final hargaField = find.byKey(const Key('hargaField'));
      await tester.enterText(hargaField, '700000');

      final saveButton = find.byKey(const Key('saveKosButton'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(fakeKosRepository.updateKosCalled, isTrue);
      expect(fakeKosRepository.lastUpdateParams?['id'], 'kos-edit-1');
      expect(fakeKosRepository.lastUpdateParams?['harga'], 700000);
      expect(fakeKosRepository.lastUpdateParams?['nama'], 'Kos Anggrek Putri');
      expect(updatedResult, isNotNull);
      expect(find.text('Data kos berhasil diperbarui'), findsOneWidget);
    });

    testWidgets(
        'menampilkan pesan error jika operasi insertKos dari provider gagal',
        (tester) async {
      fakeKosRepository.onInsertKos = ({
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
        throw Exception('Koneksi database terputus');
      };

      await tester.pumpWidget(
        _buildTestApp(
          authProvider: authProvider,
          myKosProvider: myKosProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Isi semua field wajib
      await tester.enterText(find.byKey(const Key('namaField')), 'Kos Mawar');
      await tester.enterText(find.byKey(const Key('alamatField')), 'Singaraja');
      await tester.enterText(find.byKey(const Key('hargaField')), '500000');

      await tester.tap(find.byKey(const Key('tipeField')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Putra').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('jumlahKamarField')), '1');
      await tester.enterText(find.byKey(const Key('noHpField')), '081234567890');

      final saveButton = find.byKey(const Key('saveKosButton'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(fakeKosRepository.insertKosCalled, isTrue);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Gagal'), findsOneWidget);
    });

    testWidgets('menginisialisasi data edit dari ModalRoute arguments jika kos null',
        (tester) async {
      final existingKos = _createTestKos(
        id: 'kos-route-arg',
        nama: 'Kos Route Singaraja',
        alamat: 'Jl. Ngurah Rai No. 10',
        harga: 900000,
        tipe: 'Campur',
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ChangeNotifierProvider<MyKosProvider>.value(value: myKosProvider),
          ],
          child: MaterialApp(
            initialRoute: '/',
            routes: {
              '/': (context) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/kos-form',
                              arguments: existingKos);
                        },
                        child: const Text('Ke Form Edit'),
                      ),
                    ),
                  ),
              '/kos-form': (context) => const KosFormScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ke Form Edit'));
      await tester.pumpAndSettle();

      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.text('Kos Route Singaraja'), findsOneWidget);
      expect(find.text('Jl. Ngurah Rai No. 10'), findsOneWidget);
      expect(find.text('900000'), findsOneWidget);
    });
  });
}
