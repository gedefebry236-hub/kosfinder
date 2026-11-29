import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository implements KosRepository {
  Future<List<Kos>> Function()? onGetAllKos;
  Future<List<Kos>> Function({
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
  })? onSearchKos;

  @override
  Future<List<Kos>> getAllKos() {
    final handler = onGetAllKos;
    if (handler == null) {
      return Future.value(const []);
    }
    return handler();
  }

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
  }) async {
    final handler = onSearchKos;
    if (handler != null) {
      return handler(
        area: area,
        maxPrice: maxPrice,
        wifi: wifi,
        ac: ac,
        kmd: kmd,
        parkir: parkir,
        kasurLemari: kasurLemari,
        fasilitasWifi: fasilitasWifi,
        fasilitasAc: fasilitasAc,
        fasilitasKmd: fasilitasKmd,
        fasilitasParkir: fasilitasParkir,
        fasilitasKasurLemari: fasilitasKasurLemari,
      );
    }

    final all = await getAllKos();
    return all.where((kos) {
      if (area != null && area.trim().isNotEmpty) {
        if (!kos.alamat.toLowerCase().contains(area.trim().toLowerCase())) {
          return false;
        }
      }
      if (maxPrice != null && kos.harga > maxPrice) {
        return false;
      }
      final needWifi = (wifi ?? fasilitasWifi) == true;
      if (needWifi && !kos.fasilitasWifi) {
        return false;
      }
      final needAc = (ac ?? fasilitasAc) == true;
      if (needAc && !kos.fasilitasAc) {
        return false;
      }
      final needKmd = (kmd ?? fasilitasKmd) == true;
      if (needKmd && !kos.fasilitasKmd) {
        return false;
      }
      final needParkir = (parkir ?? fasilitasParkir) == true;
      if (needParkir && !kos.fasilitasParkir) {
        return false;
      }
      final needKasurLemari = (kasurLemari ?? fasilitasKasurLemari) == true;
      if (needKasurLemari && !kos.fasilitasKasurLemari) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<Kos>> getMyKos(String userId) async => const [];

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

Kos _sampleKos({
  required String id,
  required String nama,
  required String alamat,
  required int harga,
  required String tipe,
  required int jumlahKamar,
  String noHp = '081234567890',
  bool fasilitasWifi = false,
  bool fasilitasAc = false,
  bool fasilitasKmd = false,
  bool fasilitasParkir = false,
  bool fasilitasKasurLemari = false,
}) {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: id,
    userId: 'user-1',
    nama: nama,
    alamat: alamat,
    harga: harga,
    tipe: tipe,
    jumlahKamar: jumlahKamar,
    noHp: noHp,
    fasilitasWifi: fasilitasWifi,
    fasilitasAc: fasilitasAc,
    fasilitasKmd: fasilitasKmd,
    fasilitasParkir: fasilitasParkir,
    fasilitasKasurLemari: fasilitasKasurLemari,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _buildTestApp(
  KosListProvider provider, {
  ValueChanged<Kos>? onKosTap,
}) {
  return ChangeNotifierProvider<KosListProvider>.value(
    value: provider,
    child: MaterialApp(
      home: KosListScreen(onKosTap: onKosTap),
    ),
  );
}

void main() {
  group('KosListScreen', () {
    testWidgets(
        'menampilkan loading lalu daftar kos sesuai AC1 dan privasi no HP',
        (tester) async {
      final completer = Completer<List<Kos>>();
      final repository = _FakeKosRepository()
        ..onGetAllKos = () => completer.future;
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete([
        _sampleKos(
          id: 'kos-2',
          nama: 'Kos Mawar',
          alamat: 'Singaraja',
          harga: 750000,
          tipe: 'Putri',
          jumlahKamar: 3,
          noHp: '081999888777',
        ),
        _sampleKos(
          id: 'kos-1',
          nama: 'Kos Melati',
          alamat: 'Banyuasri',
          harga: 1200000,
          tipe: 'Putra',
          jumlahKamar: 0,
          noHp: '081222333444',
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Kos Mawar'), findsOneWidget);
      expect(find.text('Singaraja'), findsOneWidget);
      expect(find.text('Rp 750.000 / bulan'), findsOneWidget);
      expect(find.text('Putri'), findsOneWidget);

      expect(find.text('Kos Melati'), findsOneWidget);
      expect(find.text('Banyuasri'), findsOneWidget);
      expect(find.text('Rp 1.200.000 / bulan'), findsOneWidget);
      expect(find.text('Putra'), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);

      // No HP/WA tidak boleh tampil di daftar kos (hanya di detail).
      expect(find.text('081999888777'), findsNothing);
      expect(find.text('081222333444'), findsNothing);
    });

    testWidgets('menampilkan "Belum ada kos tersedia" saat data kosong (AC2)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => const [];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada kos tersedia'), findsOneWidget);
    });

    testWidgets(
        'menampilkan pesan error dan tombol Coba Lagi lalu memuat ulang saat ditekan (AC3)',
        (tester) async {
      var shouldFail = true;
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async {
          if (shouldFail) {
            throw Exception('Koneksi terputus');
          }
          return [
            _sampleKos(
              id: 'kos-1',
              nama: 'Kos Anggrek',
              alamat: 'Penarukan',
              harga: 600000,
              tipe: 'Campur',
              jumlahKamar: 2,
            ),
          ];
        };
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(
        find.text('Gagal memuat daftar kos. Periksa koneksi internet Anda.'),
        findsOneWidget,
      );
      expect(find.text('Coba Lagi'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Kos Anggrek'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsNothing);
    });

    testWidgets('memanggil onKosTap saat item kos diketuk', (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Kenanga',
                alamat: 'Singaraja',
                harga: 500000,
                tipe: 'Putri',
                jumlahKamar: 1,
              ),
            ];
      final provider = KosListProvider(repository: repository);
      Kos? tappedKos;

      await tester.pumpWidget(
        _buildTestApp(
          provider,
          onKosTap: (kos) => tappedKos = kos,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kos Kenanga'));
      expect(tappedKos?.id, 'kos-1');
    });

    testWidgets(
        'pencarian area memfilter daftar kos secara case-insensitive (US02-AC1)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Singaraja Indah',
                alamat: 'Singaraja',
                harga: 700000,
                tipe: 'Campur',
                jumlahKamar: 2,
              ),
              _sampleKos(
                id: 'kos-2',
                nama: 'Kos Denpasar Asri',
                alamat: 'Denpasar',
                harga: 1000000,
                tipe: 'Putri',
                jumlahKamar: 1,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(find.text('Kos Singaraja Indah'), findsOneWidget);
      expect(find.text('Kos Denpasar Asri'), findsOneWidget);

      // Ketik 'singaraja' huruf kecil
      await tester.enterText(find.byKey(const Key('searchField')), 'singaraja');
      await tester.pumpAndSettle();

      expect(find.text('Kos Singaraja Indah'), findsOneWidget);
      expect(find.text('Kos Denpasar Asri'), findsNothing);

      // Hapus pencarian melalui tombol clear
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Kos Singaraja Indah'), findsOneWidget);
      expect(find.text('Kos Denpasar Asri'), findsOneWidget);
    });

    testWidgets(
        'pencarian area tidak ada hasil menampilkan "Kos tidak ditemukan" (US02-AC2)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Singaraja',
                alamat: 'Singaraja',
                harga: 700000,
                tipe: 'Campur',
                jumlahKamar: 2,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('searchField')), 'Kuta');
      await tester.pumpAndSettle();

      expect(find.text('Kos tidak ditemukan'), findsOneWidget);
      expect(find.text('Belum ada kos tersedia'), findsNothing);
    });

    testWidgets(
        'filter harga maks dan fasilitas memfilter daftar kos dengan benar (US03-AC1)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Budget WiFi',
                alamat: 'Singaraja',
                harga: 750000,
                tipe: 'Campur',
                jumlahKamar: 2,
                fasilitasWifi: true,
              ),
              _sampleKos(
                id: 'kos-2',
                nama: 'Kos Mahal WiFi',
                alamat: 'Singaraja',
                harga: 950000,
                tipe: 'Campur',
                jumlahKamar: 1,
                fasilitasWifi: true,
              ),
              _sampleKos(
                id: 'kos-3',
                nama: 'Kos Budget Tanpa WiFi',
                alamat: 'Singaraja',
                harga: 600000,
                tipe: 'Putra',
                jumlahKamar: 3,
                fasilitasWifi: false,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      // Buka bottom sheet filter
      await tester.tap(find.byKey(const Key('filterButton')));
      await tester.pumpAndSettle();

      expect(find.text('Filter Kos'), findsOneWidget);

      // Isi harga maksimal 800000 dan centang WiFi
      await tester.enterText(find.byKey(const Key('maxPriceField')), '800000');
      await tester.tap(find.text('WiFi'));
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      // Hanya kos dengan harga <= 800.000 dan memiliki WiFi yang tampil
      expect(find.text('Kos Budget WiFi'), findsOneWidget);
      expect(find.text('Kos Mahal WiFi'), findsNothing);
      expect(find.text('Kos Budget Tanpa WiFi'), findsNothing);
    });

    testWidgets(
        'filter ketat tidak ada hasil menampilkan "Kos tidak ditemukan" (US03-AC2)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Sederhana',
                alamat: 'Singaraja',
                harga: 600000,
                tipe: 'Putri',
                jumlahKamar: 1,
                fasilitasWifi: false,
                fasilitasAc: false,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filterButton')));
      await tester.pumpAndSettle();

      // Centang AC padahal tidak ada yang punya AC
      await tester.tap(find.text('AC'));
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.text('Kos tidak ditemukan'), findsOneWidget);
    });

    testWidgets(
        'kombinasi pencarian area dan filter fasilitas menggunakan logika AND (US03-AC3)',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Singaraja Lengkap',
                alamat: 'Singaraja',
                harga: 900000,
                tipe: 'Campur',
                jumlahKamar: 2,
                fasilitasWifi: true,
                fasilitasAc: true,
              ),
              _sampleKos(
                id: 'kos-2',
                nama: 'Kos Singaraja Hanya WiFi',
                alamat: 'Singaraja',
                harga: 700000,
                tipe: 'Putri',
                jumlahKamar: 1,
                fasilitasWifi: true,
                fasilitasAc: false,
              ),
              _sampleKos(
                id: 'kos-3',
                nama: 'Kos Denpasar Lengkap',
                alamat: 'Denpasar',
                harga: 1200000,
                tipe: 'Campur',
                jumlahKamar: 3,
                fasilitasWifi: true,
                fasilitasAc: true,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      // Ketik 'Singaraja'
      await tester.enterText(find.byKey(const Key('searchField')), 'Singaraja');
      await tester.pumpAndSettle();

      // Buka filter, centang WiFi dan AC
      await tester.tap(find.byKey(const Key('filterButton')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('WiFi'));
      await tester.tap(find.text('AC'));
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      // Hanya Kos Singaraja Lengkap yang memenuhi area Singaraja AND WiFi AND AC
      expect(find.text('Kos Singaraja Lengkap'), findsOneWidget);
      expect(find.text('Kos Singaraja Hanya WiFi'), findsNothing);
      expect(find.text('Kos Denpasar Lengkap'), findsNothing);
    });

    testWidgets(
        'tombol Reset pada filter menghapus filter dan memuat kembali semua data',
        (tester) async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos 1',
                alamat: 'Singaraja',
                harga: 500000,
                tipe: 'Putri',
                jumlahKamar: 1,
                fasilitasWifi: true,
              ),
              _sampleKos(
                id: 'kos-2',
                nama: 'Kos 2',
                alamat: 'Singaraja',
                harga: 1000000,
                tipe: 'Putra',
                jumlahKamar: 2,
                fasilitasWifi: false,
              ),
            ];
      final provider = KosListProvider(repository: repository);

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      // Buka filter dan set harga maks 600.000
      await tester.tap(find.byKey(const Key('filterButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('maxPriceField')), '600000');
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.text('Kos 1'), findsOneWidget);
      expect(find.text('Kos 2'), findsNothing);

      // Buka kembali filter lalu tap Reset
      await tester.tap(find.byKey(const Key('filterButton')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(find.text('Kos 1'), findsOneWidget);
      expect(find.text('Kos 2'), findsOneWidget);
    });
  });
}