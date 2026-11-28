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
  }) =>
      getAllKos();
}

Kos _sampleKos({
  required String id,
  required String nama,
  required String alamat,
  required int harga,
  required String tipe,
  required int jumlahKamar,
  String noHp = '081234567890',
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
    testWidgets('menampilkan loading lalu daftar kos sesuai AC1 dan privasi no HP',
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
  });
}
