import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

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
  int jumlahKamar = 2,
}) {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: id,
    userId: 'user-1',
    nama: nama,
    alamat: 'Singaraja',
    harga: 750000,
    tipe: 'Putri',
    fasilitasWifi: true,
    jumlahKamar: jumlahKamar,
    noHp: '081234567890',
    deskripsi: 'Dekat kampus',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('KosListProvider', () {
    test('state awal kosong, tidak loading, dan tanpa error', () {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      expect(provider.items, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('fetchKos mengubah state loading lalu data saat berhasil', () async {
      final completer = Completer<List<Kos>>();
      final repository = _FakeKosRepository()
        ..onGetAllKos = () => completer.future;
      final provider = KosListProvider(repository: repository);

      final loadingStates = <bool>[];
      provider.addListener(() {
        loadingStates.add(provider.isLoading);
      });

      final future = provider.fetchKos();

      expect(provider.isLoading, isTrue);
      expect(provider.errorMessage, isNull);

      final expectedItems = [
        _sampleKos(id: 'kos-2', nama: 'Kos Terbaru'),
        _sampleKos(id: 'kos-1', nama: 'Kos Lama', jumlahKamar: 0),
      ];
      completer.complete(expectedItems);
      await future;

      expect(loadingStates, [true, false]);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.items, hasLength(2));
      expect(provider.items[0].id, 'kos-2');
      expect(provider.items[1].id, 'kos-1');
    });

    test('fetchKos menghasilkan list kosong saat repository mengembalikan []',
        () async {
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async => const [];
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.items, isEmpty);
    });

    test('fetchKos mengubah state loading lalu error saat gagal', () async {
      final completer = Completer<List<Kos>>();
      final repository = _FakeKosRepository()
        ..onGetAllKos = () => completer.future;
      final provider = KosListProvider(repository: repository);

      final loadingStates = <bool>[];
      provider.addListener(() {
        loadingStates.add(provider.isLoading);
      });

      final future = provider.fetchKos();
      expect(provider.isLoading, isTrue);

      completer.completeError(Exception('Koneksi terputus'));
      await future;

      expect(loadingStates, [true, false]);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.items, isEmpty);
    });

    test('fetchKos ulang setelah error menghapus errorMessage dan memuat data',
        () async {
      var shouldFail = true;
      final repository = _FakeKosRepository()
        ..onGetAllKos = () async {
          if (shouldFail) {
            throw Exception('Timeout');
          }
          return [_sampleKos(id: 'kos-1', nama: 'Kos Melati')];
        };
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos();
      expect(provider.errorMessage, isNotNull);
      expect(provider.items, isEmpty);

      shouldFail = false;
      await provider.fetchKos();
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.items, hasLength(1));
      expect(provider.items.first.nama, 'Kos Melati');
    });
  });
}
