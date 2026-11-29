import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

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

  Map<String, dynamic>? lastSearchParams;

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
  }) {
    lastSearchParams = {
      'area': area,
      'maxPrice': maxPrice,
      'wifi': wifi,
      'ac': ac,
      'kmd': kmd,
      'parkir': parkir,
      'kasurLemari': kasurLemari,
      'fasilitasWifi': fasilitasWifi,
      'fasilitasAc': fasilitasAc,
      'fasilitasKmd': fasilitasKmd,
      'fasilitasParkir': fasilitasParkir,
      'fasilitasKasurLemari': fasilitasKasurLemari,
    };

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
    return getAllKos();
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
  String alamat = 'Singaraja',
  int harga = 750000,
  int jumlahKamar = 2,
  bool fasilitasWifi = true,
  bool fasilitasAc = false,
}) {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: id,
    userId: 'user-1',
    nama: nama,
    alamat: alamat,
    harga: harga,
    tipe: 'Putri',
    fasilitasWifi: fasilitasWifi,
    fasilitasAc: fasilitasAc,
    jumlahKamar: jumlahKamar,
    noHp: '081234567890',
    deskripsi: 'Dekat kampus',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('KosListProvider', () {
    test('state awal kosong, tidak loading, tanpa error, dan tanpa filter', () {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      expect(provider.items, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.area, isNull);
      expect(provider.maxPrice, isNull);
      expect(provider.wifi, isNull);
      expect(provider.ac, isNull);
      expect(provider.kmd, isNull);
      expect(provider.parkir, isNull);
      expect(provider.kasurLemari, isNull);
      expect(provider.isFiltered, isFalse);
      expect(provider.hasActiveFilter, isFalse);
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
      expect(provider.isFiltered, isFalse);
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
      expect(provider.isFiltered, isFalse);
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

    test(
        'fetchKos dengan parameter pencarian area meneruskan query dan mengupdate state (US02)',
        () async {
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
          if (area == 'singaraja') {
            return [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Singaraja Indah',
                alamat: 'Jl. Singaraja No. 1',
              ),
            ];
          }
          return const [];
        };

      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(area: 'singaraja');

      expect(repository.lastSearchParams?['area'], 'singaraja');
      expect(provider.area, 'singaraja');
      expect(provider.isFiltered, isTrue);
      expect(provider.hasActiveFilter, isTrue);
      expect(provider.items, hasLength(1));
      expect(provider.items.first.nama, 'Kos Singaraja Indah');
    });

    test(
        'fetchKos dengan filter harga maks & fasilitas meneruskan parameter dan mengupdate state (US03-AC1)',
        () async {
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
          if (maxPrice == 800000 && wifi == true) {
            return [
              _sampleKos(
                id: 'kos-1',
                nama: 'Kos Hemat WiFi',
                harga: 700000,
                fasilitasWifi: true,
              ),
            ];
          }
          return const [];
        };

      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(maxPrice: 800000, wifi: true);

      expect(repository.lastSearchParams?['maxPrice'], 800000);
      expect(repository.lastSearchParams?['wifi'], isTrue);
      expect(provider.maxPrice, 800000);
      expect(provider.wifi, isTrue);
      expect(provider.fasilitasWifi, isTrue);
      expect(provider.isFiltered, isTrue);
      expect(provider.items, hasLength(1));
      expect(provider.items.first.nama, 'Kos Hemat WiFi');
    });

    test(
        'fetchKos dengan kombinasi area dan filter (logika AND) meneruskan semua parameter (US03-AC3)',
        () async {
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
          if (area == 'Singaraja' &&
              maxPrice == 1000000 &&
              wifi == true &&
              ac == true &&
              kmd == true &&
              parkir == true &&
              kasurLemari == true) {
            return [
              _sampleKos(
                id: 'kos-vip',
                nama: 'Kos VIP Singaraja',
                alamat: 'Singaraja',
                harga: 950000,
                fasilitasWifi: true,
                fasilitasAc: true,
              ),
            ];
          }
          return const [];
        };

      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(
        area: 'Singaraja',
        maxPrice: 1000000,
        wifi: true,
        ac: true,
        kmd: true,
        parkir: true,
        kasurLemari: true,
      );

      expect(repository.lastSearchParams?['area'], 'Singaraja');
      expect(repository.lastSearchParams?['maxPrice'], 1000000);
      expect(repository.lastSearchParams?['wifi'], isTrue);
      expect(repository.lastSearchParams?['ac'], isTrue);
      expect(repository.lastSearchParams?['kmd'], isTrue);
      expect(repository.lastSearchParams?['parkir'], isTrue);
      expect(repository.lastSearchParams?['kasurLemari'], isTrue);

      expect(provider.area, 'Singaraja');
      expect(provider.maxPrice, 1000000);
      expect(provider.wifi, isTrue);
      expect(provider.ac, isTrue);
      expect(provider.kmd, isTrue);
      expect(provider.parkir, isTrue);
      expect(provider.kasurLemari, isTrue);
      expect(provider.isFiltered, isTrue);

      expect(provider.items, hasLength(1));
      expect(provider.items.first.id, 'kos-vip');
    });

    test(
        'fetchKos dengan filter yang tidak menghasilkan data menghasilkan items kosong dan isFiltered true (US02-AC2, US03-AC2)',
        () async {
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
        }) async =>
            const [];

      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(area: 'AreaTidakAda');

      expect(provider.items, isEmpty);
      expect(provider.isFiltered, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('searchKos berfungsi sebagai alias dari fetchKos', () async {
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
        }) async =>
            [_sampleKos(id: 'kos-alias', nama: 'Kos Alias')];

      final provider = KosListProvider(repository: repository);

      await provider.searchKos(area: 'Banyuasri', maxPrice: 900000);

      expect(repository.lastSearchParams?['area'], 'Banyuasri');
      expect(repository.lastSearchParams?['maxPrice'], 900000);
      expect(provider.area, 'Banyuasri');
      expect(provider.maxPrice, 900000);
      expect(provider.items, hasLength(1));
    });

    test('refresh memuat ulang dengan parameter yang sama', () async {
      int callCount = 0;
      final repository = _FakeKosRepository()
        ..onSearchKos = ({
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
          callCount++;
          return [_sampleKos(id: 'kos-$callCount', nama: 'Kos #$callCount')];
        };

      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(area: 'Singaraja', wifi: true);
      expect(callCount, 1);
      expect(provider.items.first.id, 'kos-1');

      await provider.refresh();
      expect(callCount, 2);
      expect(repository.lastSearchParams?['area'], 'Singaraja');
      expect(repository.lastSearchParams?['wifi'], isTrue);
      expect(provider.items.first.id, 'kos-2');
    });

    test(
        'clearFilters menghapus filter harga & fasilitas tapi mempertahankan area',
        () async {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(
        area: 'Singaraja',
        maxPrice: 800000,
        wifi: true,
      );
      expect(provider.area, 'Singaraja');
      expect(provider.maxPrice, 800000);
      expect(provider.wifi, isTrue);

      await provider.clearFilters();
      expect(provider.area, 'Singaraja');
      expect(provider.maxPrice, isNull);
      expect(provider.wifi, isNull);
      expect(repository.lastSearchParams?['area'], 'Singaraja');
      expect(repository.lastSearchParams?['maxPrice'], isNull);
      expect(repository.lastSearchParams?['wifi'], isNull);
    });

    test(
        'clearSearch menghapus area tapi mempertahankan filter harga & fasilitas',
        () async {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(
        area: 'Singaraja',
        maxPrice: 800000,
        wifi: true,
      );
      expect(provider.area, 'Singaraja');
      expect(provider.maxPrice, 800000);
      expect(provider.wifi, isTrue);

      await provider.clearSearch();
      expect(provider.area, isNull);
      expect(provider.maxPrice, 800000);
      expect(provider.wifi, isTrue);
      expect(repository.lastSearchParams?['area'], isNull);
      expect(repository.lastSearchParams?['maxPrice'], 800000);
      expect(repository.lastSearchParams?['wifi'], isTrue);
    });

    test('reset mengembalikan semua parameter ke null dan memuat semua kos',
        () async {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(
        area: 'Singaraja',
        maxPrice: 800000,
        wifi: true,
        ac: true,
      );
      expect(provider.isFiltered, isTrue);

      await provider.reset();
      expect(provider.area, isNull);
      expect(provider.maxPrice, isNull);
      expect(provider.wifi, isNull);
      expect(provider.ac, isNull);
      expect(provider.isFiltered, isFalse);
      expect(repository.lastSearchParams?['area'], isNull);
      expect(repository.lastSearchParams?['maxPrice'], isNull);
      expect(repository.lastSearchParams?['wifi'], isNull);
    });

    test('mendukung parameter dengan prefix fasilitas*', () async {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);

      await provider.fetchKos(
        fasilitasWifi: true,
        fasilitasAc: true,
        fasilitasKmd: true,
        fasilitasParkir: true,
        fasilitasKasurLemari: true,
      );

      expect(provider.wifi, isTrue);
      expect(provider.ac, isTrue);
      expect(provider.kmd, isTrue);
      expect(provider.parkir, isTrue);
      expect(provider.kasurLemari, isTrue);
      expect(provider.fasilitasAc, isTrue);
      expect(provider.fasilitasKmd, isTrue);
      expect(provider.fasilitasParkir, isTrue);
      expect(provider.fasilitasKasurLemari, isTrue);
      expect(provider.isFiltered, isTrue);
    });
  });
}